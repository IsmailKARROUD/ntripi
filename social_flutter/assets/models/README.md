# NSFW pre-check model

The client-side NSFW pre-check runs one model on every platform:
[Marqo/nsfw-image-detection-384](https://huggingface.co/Marqo/nsfw-image-detection-384).
The phones load `nsfw_vit_tiny_384.tflite` from this folder (LiteRT on its
XNNPACK delegate, through `flutter_litert`, in an isolate of the pre-check's
own: `lib/core/moderation/nsfw_worker_io.dart`); the web loads the same network as
`web/nsfw/model/nsfw_vit_tiny_384.onnx` (ONNX Runtime Web — see
`web/nsfw/README.md`). One script converts both from one pinned revision, and
the manifest beside them, `nsfw_vit_tiny_384.json`, tells the app the input size
and the order of the labels.

If the model fails to load, the pre-check is a no-op: every picture goes on to
the backend image scan, which is the authority (the never-block contract in
`lib/core/moderation/nsfw_precheck.dart`).

## Source

- **Model:** https://huggingface.co/Marqo/nsfw-image-detection-384, by Marqo.
- **Licence:** Apache-2.0. Its text, with what Ntripi changed, is in
  `assets/licenses/marqo-nsfw-image-detection-384.txt` and on the app's licence
  page (`lib/core/licenses/bundled_licenses.dart`).
- **Revision:** `0c26ec22111b83f106d72a55f611ec35962bcb65` (2024-11-27), pinned
  in the script.
- **Architecture:** ViT-tiny/16 at 384×384 (timm `vit_tiny_patch16_384`, about
  5.6 million parameters), fine-tuned by Marqo from
  `timm/vit_tiny_patch16_384.augreg_in21k_ft_in1k`. Two labels: `NSFW`, `SFW`.
- **Source weights:** `model.safetensors`, SHA-256 `6bf2e0f64a1d20169736c2836e3a787b12379fdc08ba87f7d94a7a3d58eeefce`.

## Files

| File | Runs on | Bytes | SHA-256 |
|---|---|---|---|
| `assets/models/nsfw_vit_tiny_384.tflite` | iOS and Android: LiteRT, float16 weights | 11,714,528 | `944b25a98507b1ab9e9d68354f4c513e39aca1ac95cbe22daf5bc2cf00c6f558` |
| `web/nsfw/model/nsfw_vit_tiny_384.onnx` | web: ONNX Runtime Web, float16 weights computed in float32 | 11,959,333 | `62e8bf9c71927c180c51d079657e01b5a84c7f368ae058da96eb4e2a18797052` |

The manifest records the same sizes and hashes, with each file's largest
difference from PyTorch. `test/core/moderation/nsfw_model_assets_test.dart`
fails when this table, the manifest or `pubspec.yaml` disagree with the files.

## Contract

Both files, the same on every platform:

- **Input:** `[1, 384, 384, 3]` float32, RGB, `0..1` (`/255`), channels last.
  The app squashes the whole picture to 384×384 with no crop: a centre crop, as
  in timm's own evaluation, would hide the edges of the picture.
- **Inside the file:** the permute to channels first, `(x − 0.5) / 0.5` (the
  mean and std the script read from the model's `pretrained_cfg`), the network,
  and a softmax.
- **Output:** `[1, 2]` probabilities in the manifest's `labels` order —
  `["NSFW", "SFW"]` at this revision. The app finds the NSFW probability by its
  label (`lib/core/moderation/nsfw_model_spec.dart`), never at an index written
  in code, and refuses the picture when it is above `kNsfwThreshold`
  (`lib/core/moderation/nsfw_precheck.dart`).

Marqo trained the model with label smoothing 0.1, so its confident answers sit
near 0.95, not 1.0: a threshold near certainty would almost never refuse.

## How the files are made

`tool/nsfw_model/convert_nsfw_model.py`, with every package pinned in
`tool/nsfw_model/requirements.txt`:

1. loads the pinned revision with timm, with plain (unfused) attention, so both
   converters see a matmul and a softmax;
2. wraps it in the contract above;
3. converts it to TFLite with litert-torch 0.11.1, with float16 weights, and
   exports ONNX (opset 18), whose float32 weights it then stores as float16
   behind `Cast` nodes that ONNX Runtime folds when it loads the file;
4. runs PyTorch, the TFLite file (LiteRT's interpreter) and the ONNX file
   (onnxruntime) on the same pictures, and writes nothing if any probability
   differs from PyTorch's by more than 0.01;
5. writes the two files and the manifest, and prints the comparison, the sizes
   and the SHA-256s.

torch and LiteRT publish no macOS x86_64 wheels, so the script runs on Linux. On
the Mac, from the repository's root, with Docker:

```sh
docker run --rm --platform linux/amd64 -v "$PWD/social_flutter:/work" -v nsfw-pip-cache:/root/.cache/pip -w /work python:3.12-slim sh -c 'pip install -r tool/nsfw_model/requirements.txt && python tool/nsfw_model/convert_nsfw_model.py'
```

The first run downloads about 0.5 GB of Python packages, which the
`nsfw-pip-cache` volume keeps for the next, and takes about three minutes. With
the same pins and revision, a re-run writes the same bytes: the files above were
built twice on 2026-12-21, in Python 3.12.16, and came out identical. After a
change of pin or revision, copy the sizes and SHA-256s it prints into the table
above.

## Tuning the threshold

`kNsfwThreshold` is 0.75, set from one real photo: at 0.6, a beach photo of a
woman in a two-piece swimsuit scored about 0.73 and was refused at the pick, so
on 2026-12-21 the line moved above it. A picture under the line still meets the
backend scan, which decides. The line has not been tuned on a set of photos:
the repository holds none. To see what the model answers for your own pictures —
the everyday travel photos the pre-check must let through, such as a beach, a
pool, a statue or a crowd — put them in `~/nsfw-samples`, outside the
repository, and run from the repository's root:

```sh
docker run --rm --platform linux/amd64 -v "$PWD/social_flutter:/work" -v nsfw-pip-cache:/root/.cache/pip -v "$HOME/nsfw-samples:/samples:ro" -w /work python:3.12-slim sh -c 'pip install -r tool/nsfw_model/requirements.txt && python tool/nsfw_model/convert_nsfw_model.py --samples /samples --dry-run'
```

Each photo gets a row; its `NSFW torch` column is the score the app compares
with the threshold. `--dry-run` writes nothing, so the committed files and this
table stay as they are.

## Replacing the model

The model files move together: the `.tflite`, the `.onnx`, the manifest and
this table. A new model or revision means changing `REPO_ID` and `REVISION` in
the script, running it, updating this README and `assets/licenses/`, and running
`integration_test/nsfw_precheck_device_test.dart` on an Android phone and an
iPhone, as a profile build: the pre-check fails open, so only that test shows a
model that does not answer. The script refuses a model whose input is not a
square RGB picture or that has no single `NSFW` label.
