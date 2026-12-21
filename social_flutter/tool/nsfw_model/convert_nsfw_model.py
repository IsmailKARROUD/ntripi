"""Builds the NSFW pre-check's model files from Marqo/nsfw-image-detection-384.

Writes, under social_flutter/:
  assets/models/nsfw_vit_tiny_384.tflite   phones: LiteRT, fp16 weights
  web/nsfw/model/nsfw_vit_tiny_384.onnx    web: ONNX Runtime Web, fp16-stored weights
  assets/models/nsfw_vit_tiny_384.json     manifest both platforms read (labels, input)

Both files take what the app has always fed its model — [1, H, W, 3] float32 RGB
in 0..1 — and answer softmax probabilities in the manifest's label order: the
permute and the mean/std normalisation run inside the model.

Linux only: torch and LiteRT publish no macOS x86_64 wheels. The Docker command
is in assets/models/README.md. Exits non-zero, writing nothing over the committed
files, if a converted model disagrees with PyTorch by more than TOLERANCE.

  --samples DIR   score the photos in DIR too (never committed): how the threshold is tuned
  --dry-run       convert and compare, but write nothing
"""

from __future__ import annotations

import argparse
import hashlib
import json
import shutil
import sys
import tempfile
from pathlib import Path

import numpy as np
import onnx
import onnxruntime
import timm
import torch
from ai_edge_litert.interpreter import Interpreter
from huggingface_hub import hf_hub_download
from onnx import TensorProto, helper, numpy_helper
from PIL import Image

REPO_ID = "Marqo/nsfw-image-detection-384"
# Pinned: a re-run must rebuild the same network, not whatever main is today.
REVISION = "0c26ec22111b83f106d72a55f611ec35962bcb65"
NAME = "nsfw_vit_tiny_384"
TOLERANCE = 0.01

ROOT = Path(__file__).resolve().parents[2]  # social_flutter/
TFLITE_OUT = Path("assets/models") / f"{NAME}.tflite"
ONNX_OUT = Path("web/nsfw/model") / f"{NAME}.onnx"
MANIFEST_OUT = Path("assets/models") / f"{NAME}.json"


class PrecheckModel(torch.nn.Module):
    """The app's contract around the timm network: NHWC 0..1 in, softmax out."""

    def __init__(self, model: torch.nn.Module, mean, std):
        super().__init__()
        self.model = model
        self.register_buffer("mean", torch.tensor(mean, dtype=torch.float32).view(1, 3, 1, 1))
        self.register_buffer("std", torch.tensor(std, dtype=torch.float32).view(1, 3, 1, 1))

    def forward(self, image: torch.Tensor) -> torch.Tensor:
        x = image.permute(0, 3, 1, 2)
        x = (x - self.mean) / self.std
        return torch.softmax(self.model(x), dim=-1)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            digest.update(chunk)
    return digest.hexdigest()


def load_model():
    # Plain matmul + softmax attention: both converters lower it the same way.
    timm.layers.set_fused_attn(False)
    model = timm.create_model(f"hf_hub:{REPO_ID}@{REVISION}", pretrained=True).eval()
    config = json.loads(Path(hf_hub_download(REPO_ID, "config.json", revision=REVISION)).read_text())
    weights = Path(hf_hub_download(REPO_ID, "model.safetensors", revision=REVISION))
    cfg = model.pretrained_cfg
    channels, height, width = cfg["input_size"]
    if channels != 3 or height != width:
        sys.exit(f"unexpected input size {cfg['input_size']}: the app feeds square RGB pictures")
    labels = list(config["label_names"])
    if labels.count("NSFW") != 1 or len(labels) != config["num_classes"]:
        sys.exit(f"unexpected labels {labels}: the app reads the one NSFW entry")
    wrapped = PrecheckModel(model, cfg["mean"], cfg["std"]).eval()
    return wrapped, config, labels, height, sha256(weights)


def to_tflite(wrapped: torch.nn.Module, sample: torch.Tensor, out: Path) -> None:
    import litert_torch  # imported here: it is slow and only this step needs it
    from litert_torch.generative.quantize import quant_recipes

    # fp16 weights behind explicit dequantize ops: half the file, fp32 compute.
    fp16 = quant_recipes.full_fp16_recipe()
    litert_torch.convert(wrapped, (sample,), quant_config=fp16).export(str(out))


def to_onnx(wrapped: torch.nn.Module, sample: torch.Tensor, out: Path) -> int:
    fp32 = out.with_suffix(".fp32.onnx")
    torch.onnx.export(
        wrapped,
        (sample,),
        str(fp32),
        input_names=["image"],
        output_names=["probabilities"],
        opset_version=18,
        dynamo=True,
        external_data=False,
    )
    model = onnx.load(str(fp32))
    fp32.unlink()
    converted = store_weights_as_fp16(model)
    onnx.checker.check_model(model)
    onnx.save(model, str(out))
    return converted


def store_weights_as_fp16(model: onnx.ModelProto) -> int:
    """Every float32 weight is stored as float16 behind a Cast back to float32.

    ONNX Runtime folds the casts when it loads the model, so it still computes in
    fp32, from a file half the size. Answers how many weights it converted.
    """
    graph = model.graph
    inputs = {i.name for i in graph.input}  # a Cast cannot produce a name the graph takes as input
    initializers, casts = [], []
    for init in graph.initializer:
        if init.data_type != TensorProto.FLOAT or np.prod(init.dims) < 16 or init.name in inputs:
            initializers.append(init)
            continue
        half = numpy_helper.from_array(numpy_helper.to_array(init).astype(np.float16), f"{init.name}__fp16")
        initializers.append(half)
        casts.append(helper.make_node("Cast", [half.name], [init.name], to=TensorProto.FLOAT))
    del graph.initializer[:]
    graph.initializer.extend(initializers)
    nodes = list(graph.node)
    del graph.node[:]
    graph.node.extend(casts + nodes)
    return len(casts)


def float16_weight_count(tflite: Path) -> tuple[int, int]:
    interpreter = Interpreter(model_path=str(tflite))
    details = interpreter.get_tensor_details()
    return sum(1 for t in details if t["dtype"] == np.float16), len(details)


def drawn_samples(size: int) -> dict[str, Image.Image]:
    """Pictures with no subject at all: the check compares runtimes, not verdicts."""
    rng = np.random.default_rng(384)
    y, x = np.mgrid[0:size, 0:size] / (size - 1)
    gradient = np.stack([x, y, 1 - x], axis=-1)
    checker = ((np.floor(x * 8) + np.floor(y * 8)) % 2)[..., None].repeat(3, axis=-1)
    skin = np.ones((size, size, 3)) * np.array([224, 172, 140]) / 255
    smooth = np.kron(rng.random((12, 12, 3)), np.ones((size // 12 + 1, size // 12 + 1, 1)))[:size, :size]
    arrays = {
        "gradient": gradient,
        "checkerboard": checker,
        "noise": rng.random((size, size, 3)),
        "skin tone": skin,
        "blocks": smooth,
        "grey": np.full((size, size, 3), 0.5),
    }
    return {name: Image.fromarray((a * 255).round().astype(np.uint8)) for name, a in arrays.items()}


def photo_samples(folder: Path | None) -> dict[str, Image.Image]:
    if folder is None:
        return {}
    pictures = {}
    for path in sorted(folder.iterdir()):
        if path.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp", ".bmp", ".gif"}:
            pictures[path.name] = Image.open(path).convert("RGB")
    return pictures


def as_input(picture: Image.Image, size: int) -> np.ndarray:
    # The whole picture squashed to size×size, as the app does: no centre crop.
    resized = picture.convert("RGB").resize((size, size), Image.BICUBIC)
    return (np.asarray(resized, dtype=np.float32) / 255.0)[None, ...]


def compare(wrapped, tflite: Path, onnx_path: Path, samples: dict[str, Image.Image], size: int):
    interpreter = Interpreter(model_path=str(tflite))
    interpreter.allocate_tensors()
    tfl_in = interpreter.get_input_details()[0]["index"]
    tfl_out = interpreter.get_output_details()[0]["index"]
    session = onnxruntime.InferenceSession(str(onnx_path), providers=["CPUExecutionProvider"])
    onnx_in = session.get_inputs()[0].name
    rows = []
    for name, picture in samples.items():
        x = as_input(picture, size)
        with torch.no_grad():
            reference = wrapped(torch.from_numpy(x)).numpy()[0]
        interpreter.set_tensor(tfl_in, x)
        interpreter.invoke()
        on_phone = interpreter.get_tensor(tfl_out)[0]
        on_web = session.run(None, {onnx_in: x})[0][0]
        rows.append((name, reference, on_phone, on_web))
    return rows


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--samples", type=Path, help="a folder of photos to score too (never committed)")
    parser.add_argument("--dry-run", action="store_true", help="convert and compare, but write nothing")
    args = parser.parse_args()

    wrapped, config, labels, size, weights_sha256 = load_model()
    nsfw = labels.index("NSFW")
    torch.manual_seed(384)  # the tracing input: fixed, so a re-run rebuilds the same files
    sample = torch.rand(1, size, size, 3)

    with tempfile.TemporaryDirectory() as tmp:
        tflite, onnx_path = Path(tmp) / TFLITE_OUT.name, Path(tmp) / ONNX_OUT.name
        to_tflite(wrapped, sample, tflite)
        onnx_half = to_onnx(wrapped, sample, onnx_path)

        half, total = float16_weight_count(tflite)
        print(f"TFLite: {half} of {total} tensors are float16")
        print(f"ONNX: {onnx_half} weights stored as float16")
        if half == 0 or onnx_half == 0:
            print("FAIL: the weights are not stored as float16", file=sys.stderr)
            return 1

        drawn = drawn_samples(size)
        photos = photo_samples(args.samples)
        rows = compare(wrapped, tflite, onnx_path, {**drawn, **photos}, size)

        print(f"\n{'sample':<28} {'NSFW torch':>11} {'tflite':>9} {'onnx':>9} {'max |Δ|':>9}")
        worst = {"tflite": 0.0, "onnx": 0.0}
        failed = False
        for name, reference, on_phone, on_web in rows:
            d_phone = float(np.abs(on_phone - reference).max())
            d_web = float(np.abs(on_web - reference).max())
            if name in drawn:  # the manifest records the deterministic samples only
                worst["tflite"] = max(worst["tflite"], d_phone)
                worst["onnx"] = max(worst["onnx"], d_web)
            failed |= max(d_phone, d_web) > TOLERANCE
            print(f"{name[:28]:<28} {reference[nsfw]:>11.4f} {on_phone[nsfw]:>9.4f} {on_web[nsfw]:>9.4f} "
                  f"{max(d_phone, d_web):>9.5f}")
        if failed:
            print(f"\nFAIL: a converted model differs from PyTorch by more than {TOLERANCE}", file=sys.stderr)
            return 1
        if args.dry_run:
            print(f"\ndry run: nothing written (TFLite {tflite.stat().st_size:,} bytes, ONNX {onnx_path.stat().st_size:,})")
            return 0

        (ROOT / TFLITE_OUT).parent.mkdir(parents=True, exist_ok=True)
        (ROOT / ONNX_OUT).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(tflite, ROOT / TFLITE_OUT)
        shutil.copyfile(onnx_path, ROOT / ONNX_OUT)

    files = {}
    for path, key in ((TFLITE_OUT, "tflite"), (ONNX_OUT, "onnx")):
        full = ROOT / path
        files[path.as_posix()] = {
            "bytes": full.stat().st_size,
            "sha256": sha256(full),
            "max_abs_diff_from_pytorch": round(worst[key], 6),
        }
    manifest = {
        "source": f"https://huggingface.co/{REPO_ID}",
        "revision": REVISION,
        "license": "Apache-2.0",
        "architecture": config["architecture"],
        "source_weights_sha256": weights_sha256,
        "input": {"shape": [1, size, size, 3], "layout": "NHWC", "dtype": "float32", "color": "RGB", "range": [0, 1]},
        "output": {"shape": [1, len(labels)], "activation": "softmax"},
        "labels": labels,
        "files": files,
    }
    (ROOT / MANIFEST_OUT).write_text(json.dumps(manifest, indent=2) + "\n")

    print(f"\nwrote {MANIFEST_OUT}")
    for path, entry in files.items():
        print(f"wrote {path}: {entry['bytes']:,} bytes, sha256 {entry['sha256']}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
