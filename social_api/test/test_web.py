"""
test/test_web.py — Tests for the marketing homepage and Flutter web mount.

Coverage:
  - All public GET pages return 200 with expected HTML content
  - Open Graph meta tags present on homepage
  - /login and /register redirect to /app/ (auth lives in the Flutter app)
  - Flutter web static mount behaviour (build present vs. missing)
  - GOOGLE_WEB_CLIENT_ID injection into the served index.html
"""

from pathlib import Path

from fastapi import FastAPI
from fastapi.testclient import TestClient

from app.config import get_settings
from app.main import _SPAStaticFiles
from app.services.app_links import APP_STORE_META, PLAY_STORE_META


class TestPublicPages:
    def test_homepage_returns_html(self, client: TestClient):
        response = client.get("/")
        assert response.status_code == 200
        assert "text/html" in response.headers["content-type"]
        assert "Ntripi" in response.text
        assert "Continue on web" in response.text

    def test_homepage_has_open_graph_tags(self, client: TestClient):
        response = client.get("/")
        assert response.status_code == 200
        assert 'property="og:title"' in response.text
        assert 'property="og:description"' in response.text
        assert 'property="og:url"' in response.text
        assert 'property="og:image"' in response.text

    # Auth lives in the Flutter app — old links/bookmarks must land on /app/.
    def test_login_redirects_to_app(self, client: TestClient):
        response = client.get("/login", follow_redirects=False)
        assert response.status_code == 302
        assert response.headers["location"] == "/app/"

    def test_register_redirects_to_app(self, client: TestClient):
        response = client.get("/register", follow_redirects=False)
        assert response.status_code == 302
        assert response.headers["location"] == "/app/"

    def test_web_login_post_endpoint_removed(self, client: TestClient):
        response = client.post(
            "/web/login",
            data={"identifier": "a@example.com", "password": "password123"},
        )
        assert response.status_code == 404

    def test_web_register_post_endpoint_removed(self, client: TestClient):
        response = client.post("/web/register", data={})
        assert response.status_code == 404

    def test_privacy_page_renders(self, client: TestClient):
        response = client.get("/privacy")
        assert response.status_code == 200
        assert "Privacy" in response.text

    def test_terms_page_renders(self, client: TestClient):
        response = client.get("/terms")
        assert response.status_code == 200
        assert "Terms" in response.text

    def test_guidelines_page_renders(self, client: TestClient):
        response = client.get("/guidelines")
        assert response.status_code == 200
        assert "Community Guidelines" in response.text
        # The zero-tolerance statement is what the app stores actually check for.
        assert "no tolerance" in response.text.lower()

    def test_legal_pages_link_each_other_in_the_footer(self, client: TestClient):
        """/auth/tos publishes the guidelines URL, so the page must be linked
        from the site chrome too — an unreachable policy is a review finding."""
        response = client.get("/terms")
        assert 'href="/guidelines"' in response.text
        assert 'href="/privacy"' in response.text


class TestFlutterWebMount:
    def test_app_path_returns_html_when_build_exists(self, tmp_path):
        """_SPAStaticFiles serves index.html at the mount root."""
        (tmp_path / "index.html").write_text(
            "<!DOCTYPE html><html><head></head><body>Flutter</body></html>"
        )
        test_app = FastAPI()
        test_app.mount("/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw")
        with TestClient(test_app) as c:
            resp = c.get("/app/")
        assert resp.status_code == 200
        assert "<html" in resp.text

    def test_app_subpath_falls_back_to_index(self, tmp_path):
        """Unmatched sub-paths return index.html so Flutter's client-side router handles them."""
        content = "<!DOCTYPE html><html><head></head><body>Flutter SPA</body></html>"
        (tmp_path / "index.html").write_text(content)
        test_app = FastAPI()
        test_app.mount("/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw")
        with TestClient(test_app) as c:
            resp = c.get("/app/itineraries/abc123")
        assert resp.status_code == 200
        assert "Flutter SPA" in resp.text

    def test_a_page_load_under_app_opens_that_route(self, tmp_path):
        """The web app reads only the part after '#': a browser loading
        /app/share/u/name is sent to /app/#/share/u/name instead of home."""
        (tmp_path / "index.html").write_text("<!DOCTYPE html><html><body>SPA</body></html>")
        test_app = FastAPI()
        test_app.mount("/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw")
        with TestClient(test_app) as c:
            page = {"accept": "text/html,application/xhtml+xml,*/*;q=0.8"}
            resp = c.get("/app/share/u/IsZi", headers=page, follow_redirects=False)
            assert resp.status_code == 302
            assert resp.headers["location"] == "/app/#/share/u/IsZi"
            resp = c.get("/app/itineraries/abc?x=1", headers=page, follow_redirects=False)
            assert resp.headers["location"] == "/app/#/itineraries/abc?x=1"
            # The fragment keeps even a // path on this site.
            resp = c.get("/app//evil.example", headers=page, follow_redirects=False)
            assert resp.headers["location"].startswith("/app/#/")
            # The app's own root is the app, not a redirect.
            assert c.get("/app/", headers=page, follow_redirects=False).status_code == 200

    def test_a_missing_asset_still_gets_the_index_fallback(self, tmp_path):
        """Only a page load is redirected; the app's own fetches are not."""
        (tmp_path / "index.html").write_text("<!DOCTYPE html><html><body>SPA</body></html>")
        test_app = FastAPI()
        test_app.mount("/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw")
        with TestClient(test_app) as c:
            resp = c.get("/app/assets/missing.json", headers={"accept": "*/*"},
                         follow_redirects=False)
        assert resp.status_code == 200
        assert "SPA" in resp.text

    def test_app_returns_404_when_build_missing(self, client: TestClient):
        """/app/ returns 404 in dev when the Flutter build directory is absent."""
        assert not Path("/app/web_build").exists(), (
            "/app/web_build should not exist in the test environment"
        )
        resp = client.get("/app/")
        assert resp.status_code == 404


_GSI_INDEX_HTML = (
    "<!DOCTYPE html><html><head>"
    '<meta name="google-signin-client_id" '
    'content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">'
    "</head><body>Flutter</body></html>"
)


class TestGoogleClientIdInjection:
    """index.html is served with GOOGLE_WEB_CLIENT_ID injected into the
    google-signin-client_id meta tag — the value google_sign_in_web reads."""

    def _mounted_client(self, tmp_path) -> TestClient:
        (tmp_path / "index.html").write_text(_GSI_INDEX_HTML)
        test_app = FastAPI()
        test_app.mount(
            "/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw"
        )
        return TestClient(test_app)

    def test_meta_tag_gets_configured_client_id(self, tmp_path, monkeypatch):
        monkeypatch.setattr(
            get_settings(), "GOOGLE_WEB_CLIENT_ID", "test-id.apps.googleusercontent.com"
        )
        with self._mounted_client(tmp_path) as c:
            resp = c.get("/app/")
        assert resp.status_code == 200
        assert 'content="test-id.apps.googleusercontent.com"' in resp.text
        assert "YOUR_WEB_CLIENT_ID" not in resp.text
        # index.html must always revalidate — it carries the injected id and
        # references content-hashed assets that change on every deploy.
        assert resp.headers["cache-control"] == "no-cache"

    def test_spa_fallback_serves_injected_copy(self, tmp_path, monkeypatch):
        monkeypatch.setattr(
            get_settings(), "GOOGLE_WEB_CLIENT_ID", "test-id.apps.googleusercontent.com"
        )
        with self._mounted_client(tmp_path) as c:
            resp = c.get("/app/itineraries/deep-link")
        assert resp.status_code == 200
        assert 'content="test-id.apps.googleusercontent.com"' in resp.text

    def test_meta_tag_left_unchanged_when_client_id_unset(self, tmp_path, monkeypatch):
        monkeypatch.setattr(get_settings(), "GOOGLE_WEB_CLIENT_ID", "")
        with self._mounted_client(tmp_path) as c:
            resp = c.get("/app/")
        assert resp.status_code == 200
        assert "YOUR_WEB_CLIENT_ID.apps.googleusercontent.com" in resp.text


_STORE_INDEX_HTML = (
    "<!DOCTYPE html><html><head>"
    '<meta name="google-signin-client_id" '
    'content="YOUR_WEB_CLIENT_ID.apps.googleusercontent.com">'
    '<meta name="ntripi-play-store-url" content="">'
    '<meta name="ntripi-app-store-url" content="">'
    "</head><body>Flutter</body></html>"
)

_PLAY_URL = "https://play.google.com/store/apps/details?id=com.ismailkarroud.ntripi"

# The web build's index.html, whose tags the server fills — a contract with
# social_flutter, read the way test_radius_scale.py reads the app's Dart.
_FLUTTER_INDEX_HTML = (
    Path(__file__).resolve().parents[2] / "social_flutter" / "web" / "index.html"
)


class TestStoreLinksInjection:
    """index.html is served with PLAY_STORE_URL / APP_STORE_URL written into
    the two tags the web app's Download reads, so it follows the same store
    links as every other download button on the web, with no rebuild."""

    def _mounted_client(self, tmp_path) -> TestClient:
        (tmp_path / "index.html").write_text(_STORE_INDEX_HTML)
        test_app = FastAPI()
        test_app.mount(
            "/app", _SPAStaticFiles(directory=str(tmp_path), html=True), name="fw"
        )
        return TestClient(test_app)

    def _serve(self, tmp_path, monkeypatch, *, play="", app_store="", client_id=""):
        s = get_settings()
        monkeypatch.setattr(s, "PLAY_STORE_URL", play)
        monkeypatch.setattr(s, "APP_STORE_URL", app_store)
        monkeypatch.setattr(s, "GOOGLE_WEB_CLIENT_ID", client_id)
        with self._mounted_client(tmp_path) as c:
            resp = c.get("/app/")
        assert resp.status_code == 200
        return resp.text

    def test_the_store_urls_are_written_into_their_tags(self, tmp_path, monkeypatch):
        text = self._serve(
            tmp_path, monkeypatch,
            play=_PLAY_URL, app_store="https://apps.apple.com/app/id1234567890",
        )
        assert f'<meta name="ntripi-play-store-url" content="{_PLAY_URL}">' in text
        assert (
            '<meta name="ntripi-app-store-url" '
            'content="https://apps.apple.com/app/id1234567890">'
        ) in text

    def test_an_unset_store_stays_empty(self, tmp_path, monkeypatch):
        text = self._serve(tmp_path, monkeypatch, play=_PLAY_URL)
        assert '<meta name="ntripi-app-store-url" content="">' in text

    def test_a_url_cannot_break_out_of_the_attribute(self, tmp_path, monkeypatch):
        text = self._serve(
            tmp_path, monkeypatch,
            play='https://play.google.com/store/apps/details?id=a&b="><script>',
        )
        assert (
            '<meta name="ntripi-play-store-url" content="https://play.google.com/'
            'store/apps/details?id=a&amp;b=&quot;&gt;&lt;script&gt;">'
        ) in text
        assert "<script>" not in text

    def test_the_google_client_id_is_still_injected(self, tmp_path, monkeypatch):
        text = self._serve(
            tmp_path, monkeypatch,
            play=_PLAY_URL, client_id="test-id.apps.googleusercontent.com",
        )
        assert 'content="test-id.apps.googleusercontent.com"' in text
        assert "YOUR_WEB_CLIENT_ID" not in text

    def test_the_web_build_declares_both_tags(self):
        # Without them the server has nowhere to write the URLs, and the web
        # app's Download silently stays on the homepage once a store is live.
        index = _FLUTTER_INDEX_HTML.read_text(encoding="utf-8")
        for name in (PLAY_STORE_META, APP_STORE_META):
            assert f'<meta name="{name}" content="">' in index, name
