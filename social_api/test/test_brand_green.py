"""
test_brand_green.py — the website and the emails use the app's green.

The brand green has one source: NtripiBrand.forest in social_flutter's
lib/core/ui/app_theme.dart. The server keeps one copy, app/constants/brand.py
FOREST. Every template reads it as the Jinja global `brand_forest`, and the
email builder imports it. On 2026-07-20 a refactor moved the app's green by one
digit. The homepage, the other web pages, the favicons and the emails kept the
old green for five months; the share pages and the help diagrams, written later,
took the new one. The app's copies outside Dart (launch screens, web manifest,
favicon) are held by social_flutter/test/brand_green_copies_test.dart.

Coverage:
  TestOneSource    — FOREST is the app's brand green
  TestNoTypedCopy  — no template, module or static file types it, nor the green
                     the website used before; every brand_* global a template
                     names exists
  TestRendered     — the pages and the email carry it
"""

import re
import uuid
from pathlib import Path

from app.constants.brand import FOREST
from app.services.email_service import branded_email_html
from app.templating import templates

API = Path(__file__).resolve().parents[1]
APP = API / "app"
TEMPLATES = APP / "templates"
BRAND = APP / "constants" / "brand.py"
APP_THEME = (
    API.parent / "social_flutter" / "lib" / "core" / "ui" / "app_theme.dart"
)

# The green the website used until 2026-12-08: a snippet copied from an old
# page or email must not bring it back.
FORMER = ("#1F5E3A",)


def _app_forest() -> str:
    assert APP_THEME.exists(), (
        f"{APP_THEME} is missing — this test holds the server's green to the "
        "app's, so it runs with the whole monorepo checked out"
    )
    source = APP_THEME.read_text(encoding="utf-8")
    # NtripiBrand.forest names a primitive, and the primitive holds the value.
    alias = re.search(
        r"class NtripiBrand\b.*?static const forest = (_\w+);", source, re.S
    )
    assert alias, "NtripiBrand.forest no longer names a primitive — update this test"
    value = re.search(
        rf"const {alias[1]}\s*=\s*Color\(0x([0-9A-Fa-f]{{8}})\);", source
    )
    assert value, f"no value found for {alias[1]} in {APP_THEME}"
    argb = value[1].upper()
    assert argb[:2] == "FF", "the brand green must be opaque, as its copies are"
    return f"#{argb[2:]}"


def _typed(hex_color: str) -> re.Pattern:
    # As CSS or an email style writes it (#…), and as a data-URI favicon does (%23…).
    return re.compile(rf"(?:#|%23){hex_color[1:]}", re.I)


def _source_files():
    yield from TEMPLATES.rglob("*.html")
    yield from (p for p in APP.rglob("*.py") if p != BRAND)
    for pattern in ("*.css", "*.js", "*.svg"):
        yield from (APP / "static").rglob(pattern)


class TestOneSource:
    def test_forest_is_the_apps_brand_green(self):
        assert FOREST == _app_forest(), (
            "app/constants/brand.py FOREST must be NtripiBrand.forest — change "
            "both in one commit"
        )

    def test_every_template_reaches_it_as_a_global(self):
        assert templates.env.globals["brand_forest"] == FOREST


class TestNoTypedCopy:
    def test_no_file_types_the_brand_green(self):
        typed = _typed(FOREST)
        found = [
            str(p.relative_to(API)) for p in _source_files()
            if typed.search(p.read_text(encoding="utf-8"))
        ]
        assert not found, (
            "read the brand green from app/constants/brand.py — "
            "{{ brand_forest }} in a template, FOREST in Python — instead of "
            f"typing it: {found}"
        )

    def test_no_file_types_a_former_brand_green(self):
        found = [
            (str(p.relative_to(API)), former)
            for p in _source_files()
            for former in FORMER
            if _typed(former).search(p.read_text(encoding="utf-8"))
        ]
        assert not found, f"a former brand green came back: {found}"

    def test_every_brand_global_a_template_names_exists(self):
        # Jinja renders an unknown name as an empty string, so a misspelt
        # global would leave a page without its green and raise nothing.
        named = {
            name
            for p in TEMPLATES.rglob("*.html")
            for name in re.findall(
                r"\{\{-?\s*(brand_\w+)", p.read_text(encoding="utf-8")
            )
        }
        assert named, "no template reads the brand green any more"
        assert named <= set(templates.env.globals), (
            f"unknown globals: {named - set(templates.env.globals)}"
        )


class TestRendered:
    def test_homepage(self, client):
        page = client.get("/").text
        assert re.search(rf"--nt-forest:\s*{FOREST};", page)
        assert f"fill='%23{FOREST[1:]}'" in page  # the favicon

    def test_a_web_page(self, client):
        assert f"fill='%23{FOREST[1:]}'" in client.get("/terms").text

    def test_a_share_page(self, client):
        page = client.get(f"/share/i/{uuid.uuid4()}").text
        assert re.search(rf"--forest:\s*{FOREST};", page)
        assert f"fill='%23{FOREST[1:]}'" in page
        assert f'fill="{FOREST}"' in page  # the logo in the top bar

    def test_the_help_diagrams(self, client):
        assert f'fill="{FOREST}"' in client.get("/help/app-map").text

    def test_the_email(self):
        html = branded_email_html("Heading", "Body.", "Go", "https://ntripi.app/x")
        assert f"color:{FOREST};" in html
        assert f"background:{FOREST};" in html
