"""
test_docker_build_address.py — the web app in the image talks to its own server.

The image holds the Flutter web build, and the server address that build calls
is fixed when the image is built. Until 2026-12-11 the Dockerfile typed
production's address, so a staging deploy would have served a web app that read
and wrote production. The address is now the build argument SHARE_BASE_URL,
which Railway fills from each environment's own variable.

Coverage:
  TestWebBuildAddress — both addresses come from SHARE_BASE_URL; without it the
                        build stops; nothing in the Dockerfile gives it a value
"""

import re
import subprocess
from pathlib import Path

import pytest

DOCKERFILE = Path(__file__).resolve().parents[2] / "Dockerfile"
ADDRESS = "https://staging.example.org"


def _flutter_stage() -> str:
    """The web build's stage: one instruction per line, comments dropped."""
    assert DOCKERFILE.exists(), (
        f"{DOCKERFILE} is missing — this test reads it, so it runs with the "
        "whole monorepo checked out"
    )
    lines = DOCKERFILE.read_text(encoding="utf-8").splitlines()
    source = "\n".join(line for line in lines if not line.lstrip().startswith("#"))
    stages = re.split(r"^(?=FROM )", re.sub(r"\\\n\s*", "", source), flags=re.M)
    return next(s for s in stages if "flutter build web" in s)


def _run_web_build(env: dict) -> subprocess.CompletedProcess:
    """The Dockerfile's own command, run with a flutter that prints its arguments."""
    command = next(
        line.removeprefix("RUN ")
        for line in _flutter_stage().splitlines()
        if "flutter build web" in line
    )
    return subprocess.run(
        ["/bin/sh", "-c", 'flutter() { printf "%s\\n" "$@"; }\n' + command],
        env=env, capture_output=True, text=True,
    )


class TestWebBuildAddress:
    def test_both_addresses_are_the_build_argument(self):
        built = _run_web_build({"SHARE_BASE_URL": ADDRESS})
        defines = dict(re.findall(r"^--dart-define=(\w+)=(.*)$", built.stdout, re.M))
        assert built.returncode == 0, built.stderr
        assert defines["API_BASE_URL"] == ADDRESS
        assert defines["SHARE_BASE_URL"] == ADDRESS

    @pytest.mark.parametrize("env", [{}, {"SHARE_BASE_URL": ""}], ids=["missing", "empty"])
    def test_the_build_stops_without_an_address(self, env):
        built = _run_web_build(env)
        assert built.returncode != 0
        assert "SHARE_BASE_URL" in built.stderr
        assert "--dart-define" not in built.stdout, "flutter was started anyway"

    def test_nothing_in_the_dockerfile_gives_it_a_value(self):
        """A default would make an environment whose variable is missing build a
        web app for somebody else's server, and look healthy."""
        stage = _flutter_stage()
        assert "ARG SHARE_BASE_URL" in stage.splitlines()
        assert "ntripi.app" not in stage
