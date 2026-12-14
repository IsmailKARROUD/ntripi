"""
Tests for the three legal documents and their localisation.

Two things are being pinned here. First, that no language can silently ship an
empty legal page — the accessors fall back to English rather than returning "".
Second, that every non-English rendering carries the prevailing-language
notice, which is the whole basis on which machine translations of a binding
agreement are defensible.
"""

import json
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from app.config import IMAGE_MODERATION_PROVIDERS
from app.constants.guidelines import GUIDELINES_VERSION, get_guidelines
from app.constants.privacy import PRIVACY_VERSION, get_privacy
from app.constants.tos import TOS_VERSION, get_tos
from app.i18n import SUPPORTED, TRANSLATIONS

FLUTTER_L10N = Path(__file__).resolve().parents[2] / "social_flutter" / "lib" / "l10n"

ACCESSORS = {"tos": get_tos, "privacy": get_privacy, "guidelines": get_guidelines}
NON_ENGLISH = [c for c in SUPPORTED if c != "en"]

# How Privacy §5 names the processor behind each MODERATION_PROVIDER value.
IMAGE_MODERATION_PROCESSORS = {
    "rekognition": "Amazon Web Services",
    "google_vision": "Google (Cloud Vision)",
}


class TestDocumentBodies:
    @pytest.mark.parametrize("lang", SUPPORTED)
    @pytest.mark.parametrize("name", sorted(ACCESSORS))
    def test_every_document_exists_in_every_language(self, lang, name):
        body = ACCESSORS[name](lang)
        # 1000 chars, not >0: a stub that fell back to a heading would pass a
        # truthiness check while shipping no actual terms.
        assert len(body) > 1000

    @pytest.mark.parametrize("name", sorted(ACCESSORS))
    def test_unknown_language_falls_back_to_english(self, name):
        assert ACCESSORS[name]("xx") == ACCESSORS[name]("en")

    @pytest.mark.parametrize("lang", NON_ENGLISH)
    @pytest.mark.parametrize("name", sorted(ACCESSORS))
    def test_translations_differ_from_english(self, lang, name):
        assert ACCESSORS[name](lang) != ACCESSORS[name]("en")

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_tos_states_the_zero_tolerance_policy(self, lang):
        # The App Store 1.2 / Play UGC requirement, in every language it ships.
        assert "Ntripi" in get_tos(lang)
        assert len(get_tos(lang).splitlines()) > 20

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_names_every_translation_engine(self, lang):
        # TRANSLATION_PROVIDERS may name either engine, and an undisclosed
        # processor is a GDPR breach — in every language the policy ships in,
        # not only the authoritative one. Brand names are never translated.
        body = get_privacy(lang)
        # Chinese sets the parentheses full-width, as for its other processors.
        assert "Microsoft (Azure AI Translator)" in body or (
            "Microsoft（Azure AI Translator）" in body
        )

    @pytest.mark.parametrize("lang", SUPPORTED)
    @pytest.mark.parametrize("provider", IMAGE_MODERATION_PROVIDERS)
    def test_privacy_names_every_image_moderation_provider(self, lang, provider):
        # MODERATION_PROVIDER may select either scanner, so every one is named,
        # in every language. A provider added to config with no entry above
        # fails here until the policy names it.
        body = get_privacy(lang)
        name = IMAGE_MODERATION_PROCESSORS[provider]
        # Chinese sets the parentheses full-width, as for its other processors.
        assert name in body or name.replace(" (", "（").replace(")", "）") in body

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_names_google_maps_platform(self, lang):
        # Place search goes to Google from our server and every Google map is
        # loaded from Google by the device — a processor in every language.
        body = get_privacy(lang)
        assert "Google (Google Maps Platform)" in body or (
            "Google（Google Maps Platform）" in body
        )

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_tos_binds_users_to_googles_maps_terms(self, lang):
        # Google's Places policies: the app's terms must incorporate Google's
        # terms and privacy policy wherever its maps or place search are used.
        body = get_tos(lang)
        assert "https://www.google.com/help/terms_maps/" in body
        assert "https://policies.google.com/privacy" in body

    def test_tos_keeps_the_ratings_retention_clause(self):
        # privacy.py and migration e493ea56a71b both cite the ToS as the
        # consent basis for keeping anonymised ratings. Dropping it would cut
        # a stated legal basis out from under two files that name it. Since
        # 3.3 it says what deletion actually keeps — the score AND the text.
        body = get_tos("en")
        assert (
            "retained after account deletion without your name or any link to "
            "your account: the scores and the text you wrote stay with the "
            "itinerary"
        ) in body

    # How each language promised "score only" before 3.3 / 2.6 — deletion keeps
    # a review's text, so the promise was false wherever it appeared.
    SCORE_ONLY = {
        "en": "score only", "fr": "note seule", "es": "solo la puntuación",
        "de": "nur die Punktzahl", "ar": "الدرجة فقط", "zh": "仅保留分数",
    }

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_no_document_promises_a_score_only_rating(self, lang):
        assert self.SCORE_ONLY[lang] not in get_tos(lang)
        assert self.SCORE_ONLY[lang] not in get_privacy(lang)

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_both_documents_name_the_web_deletion_page(self, lang):
        # Google Play's deletion URL, and the only erasure path a suspended
        # account has — named in the terms (§7) and twice in the policy (§10–11).
        assert "ntripi.app/delete-account" in get_tos(lang)
        assert get_privacy(lang).count("ntripi.app/delete-account") >= 2

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_names_every_email_processor(self, lang):
        # Resend sends every email Ntripi sends (the deletion link among them);
        # Google Workspace receives mail to our addresses. Both handle users'
        # addresses, so both are processors §5 must name.
        body = get_privacy(lang)
        assert "Resend" in body
        assert "Google (Google Workspace)" in body or "Google（Google Workspace）" in body

    # The app's own labels: the policy tells people where to tap, so it must
    # name what the screen says (2.7 still put Delete account under Security,
    # which the app had moved to Danger zone).
    APP_LABELS = ("securitySection", "dangerZoneSection", "settingsDeleteAccount",
                  "changeEmailTitle", "dobCorrectionTitle")

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_names_the_apps_own_labels(self, lang):
        arb = json.loads((FLUTTER_L10N / f"app_{lang}.arb").read_text(encoding="utf-8"))
        body = get_privacy(lang)
        missing = [arb[key] for key in self.APP_LABELS if arb[key] not in body]
        assert not missing, f"{lang}: the policy does not name {missing}"

    # Each language's word for "export". §11 once promised an in-app export that
    # does not exist; a copy of the data is asked for at privacy@ instead.
    EXPORT_WORD = {"en": "export", "fr": "export", "es": "export", "de": "export",
                   "ar": "تصدير", "zh": "导出"}

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_promises_no_in_app_export(self, lang):
        assert self.EXPORT_WORD[lang] not in get_privacy(lang).lower()

    # The Belgian authority's own site in that language, where it has one.
    BELGIAN_AUTHORITY_SITE = {"fr": "www.autoriteprotectiondonnees.be"}

    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_privacy_names_who_runs_ntripi_and_where_to_complain(self, lang):
        # GDPR Art. 13(1)(a) and 13(2)(d), Law 09-08 Art. 5.1.a: who is
        # responsible, how to reach them, and an authority to complain to.
        body = get_privacy(lang)
        assert "Ismail KARROUD" in body
        assert "privacy@ntripi.app" in body
        assert self.BELGIAN_AUTHORITY_SITE.get(lang, "www.dataprotectionauthority.be") in body


class TestPrevailingLanguageNotice:
    @pytest.mark.parametrize(
        "key",
        ["legal_notice_terms", "legal_notice_privacy", "legal_notice_guidelines"],
    )
    def test_english_carries_no_notice(self, key):
        # English is the authoritative text — nothing for it to prevail over.
        assert TRANSLATIONS[key]["en"] == ""

    @pytest.mark.parametrize("lang", NON_ENGLISH)
    @pytest.mark.parametrize(
        "key",
        ["legal_notice_terms", "legal_notice_privacy", "legal_notice_guidelines"],
    )
    def test_every_translation_carries_a_notice(self, lang, key):
        assert len(TRANSLATIONS[key][lang]) > 40


class TestLegalPages:
    @pytest.mark.parametrize("path", ["/terms", "/privacy", "/guidelines"])
    @pytest.mark.parametrize("lang", SUPPORTED)
    def test_page_renders_in_every_language(self, client: TestClient, path, lang):
        resp = client.get(f"{path}?lang={lang}")
        assert resp.status_code == 200
        assert f'<html lang="{lang}"' in resp.text

    @pytest.mark.parametrize("path", ["/terms", "/privacy", "/guidelines"])
    def test_arabic_renders_right_to_left(self, client: TestClient, path):
        # The body used to be pinned to dir="ltr" while it was English-only.
        resp = client.get(f"{path}?lang=ar")
        assert 'dir="rtl"' in resp.text
        assert 'class="legal-doc" dir="ltr"' not in resp.text

    @pytest.mark.parametrize("path", ["/terms", "/privacy", "/guidelines"])
    def test_translated_pages_show_the_prevailing_language_notice(
        self, client: TestClient, path
    ):
        assert "prévaut" in client.get(f"{path}?lang=fr").text
        # English shows no banner at all. Match the element, not the class name
        # — _base.html defines .error-banner in its stylesheet on every page.
        assert '<div class="error-banner"' not in client.get(f"{path}?lang=en").text

    def test_pages_show_their_document_version(self, client: TestClient):
        assert TOS_VERSION in client.get("/terms").text
        assert PRIVACY_VERSION in client.get("/privacy").text
        assert GUIDELINES_VERSION in client.get("/guidelines").text

    def test_headings_are_translated(self, client: TestClient):
        assert "Datenschutzerklärung" in client.get("/privacy?lang=de").text
        assert "使用条款" in client.get("/terms?lang=zh").text
        assert "Normas de la comunidad" in client.get("/guidelines?lang=es").text


class TestTosEndpointLocalisation:
    def test_carries_all_three_documents(self, client: TestClient):
        body = client.get("/auth/tos").json()
        for key in ("summary", "guidelines", "privacy"):
            assert len(body[key]) > 1000

    def test_language_follows_the_query_parameter(self, client: TestClient):
        body = client.get("/auth/tos?lang=fr").json()
        assert body["lang"] == "fr"
        assert body["summary"] == get_tos("fr")
        assert body["privacy"] == get_privacy("fr")
        assert "prévaut" in body["notice_terms"]

    def test_unknown_language_serves_english_without_a_notice(
        self, client: TestClient
    ):
        body = client.get("/auth/tos?lang=xx").json()
        assert body["lang"] == "en"
        assert body["summary"] == get_tos("en")
        assert body["notice_terms"] == ""
