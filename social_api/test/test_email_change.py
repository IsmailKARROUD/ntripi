"""
test_email_change.py — changing an account's email address (email_change_service).

The address changes only when both ends agree: the old address approves and the
new one confirms ("both"), or, the old inbox lost, the new address confirms after
a 7-day wait the old address or the app can cancel ("wait").

  TestRequest — re-authentication, the refusals, the limits, the emails sent.
  TestBoth    — either order of approve and confirm; the change and its effects.
  TestSignOut — every session ends; only the new address signs in.
  TestGoogle  — the old address's Google sign-in ends with it; how to get back in.
  TestCancel  — from the old address, from the app, by a newer request.
  TestWait    — only Cancel for the old address; the sweep's link after 7 days.
  TestPages   — a GET never spends a link; a bad link says so.
  TestPurge   — closed requests go after 30 days, their links with them.
"""

import re
import uuid
from datetime import datetime, timedelta, timezone

import pytest
from fastapi.testclient import TestClient
from markupsafe import escape
from sqlalchemy import select

from app.config import get_settings
from app.i18n import TRANSLATIONS
from app.models.email_change_request import EmailChangeRequest
from app.models.device_token import DeviceToken
from app.models.email_token import EmailToken
from app.models.security_audit_log import SecurityAuditLog
from app.models.user import User
from app.services import account_service, email_change_service, email_token_service, sweep_service
from conftest import TestingSessionLocal, auth_headers, patch_google_verifier, register_user

API = "/users/me/email-change"
NEW = "newaddress@example.com"
PASSWORD = "test1234"


@pytest.fixture()
def outbox(monkeypatch):
    """Every email sent, as (to, subject, html)."""
    sent = []
    monkeypatch.setattr(
        "app.services.email_service.send_email",
        lambda to, subject, html: sent.append((to, subject, html)),
    )
    return sent


@pytest.fixture()
def alice(client: TestClient):
    body = register_user(client, "alice", "alice@example.com")
    return {
        "id": uuid.UUID(body["user_id"]),
        "headers": auth_headers(body["access_token"]),
        "access": body["access_token"],
        "refresh": body["refresh_token"],
    }


def _ask(client, account, new_email=NEW, **extra):
    payload = {"new_email": new_email, "password": PASSWORD, **extra}
    return client.post(API, json=payload, headers=account["headers"])


def _token(html: str, path: str) -> str:
    match = re.search(re.escape(path) + r"\?token=([A-Za-z0-9_\-]+)", html)
    assert match, f"no {path} link in the email"
    return match.group(1)


def _mail_to(outbox, address):
    mails = [m for m in outbox if m[0] == address]
    assert mails, f"no email to {address}"
    return mails[-1]


def _shown(key: str, lang: str = "en", **kw) -> str:
    """A translation as a page prints it (Jinja escapes quotes)."""
    text = TRANSLATIONS[key][lang]
    return str(escape(text.format(**kw) if kw else text))


def _user(user_id) -> User:
    db = TestingSessionLocal()
    try:
        return db.get(User, user_id)
    finally:
        db.close()


def _events(user_id) -> list[str]:
    db = TestingSessionLocal()
    try:
        return [r.event_type for r in db.query(SecurityAuditLog)
                .filter(SecurityAuditLog.user_id == user_id)
                .order_by(SecurityAuditLog.created_at).all()]
    finally:
        db.close()


def _run_sweep() -> dict:
    db = TestingSessionLocal()
    try:
        return sweep_service.run_moderation_sweep(db, get_settings())
    finally:
        db.close()


def _approve(client, token):
    return client.post("/web/email-change/review", data={"token": token, "action": "approve"})


def _cancel(client, token):
    return client.post("/web/email-change/review", data={"token": token, "action": "cancel"})


def _confirm(client, token):
    return client.post("/web/email-change/confirm", data={"token": token})


class TestRequest:

    def test_both_addresses_get_their_link_and_the_old_one_sees_it_masked(self, client, alice, outbox):
        response = _ask(client, alice)

        assert response.status_code == 201
        body = response.json()
        assert body["new_email"] == NEW
        assert body["mode"] == "both"
        assert body["old_confirmed"] is False and body["new_confirmed"] is False
        old = _mail_to(outbox, "alice@example.com")
        assert "n***@example.com" in old[2]
        assert NEW not in old[2]
        _token(old[2], "/email-change/review")
        _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")
        assert "email_change_requested" in _events(alice["id"])
        assert client.get(API, headers=alice["headers"]).json()["new_email"] == NEW

    @pytest.mark.parametrize("credential, code", [
        ({"password": "wrong-password"}, "incorrect_password"),
        ({"password": None}, "incorrect_password"),
    ])
    def test_the_password_is_asked_again(self, client, alice, outbox, credential, code):
        response = _ask(client, alice, **credential)
        assert response.status_code == 401
        assert response.json()["code"] == code
        assert outbox == []

    def test_a_google_account_re_authenticates_with_google(self, client, monkeypatch, outbox):
        body = register_user(client, "gina", "gina@x.com")
        db = TestingSessionLocal()
        try:
            user = db.get(User, uuid.UUID(body["user_id"]))
            user.password_hash, user.google_sub = None, "google-sub-gina"
            db.commit()
        finally:
            db.close()
        headers = auth_headers(body["access_token"])

        patch_google_verifier(monkeypatch, sub="someone-else")
        refused = client.post(API, json={"new_email": NEW, "google_id_token": "t"}, headers=headers)
        assert refused.json()["code"] == "google_account_mismatch"

        patch_google_verifier(monkeypatch, sub="google-sub-gina")
        accepted = client.post(API, json={"new_email": NEW, "google_id_token": "t"}, headers=headers)
        assert accepted.status_code == 201

    def test_the_same_address_a_taken_one_and_a_blocked_one_are_refused(self, client, alice, outbox):
        register_user(client, "bobby", "bob@example.com")
        db = TestingSessionLocal()
        try:
            account_service._block_signup(db, "blocked@example.com")
            db.commit()
        finally:
            db.close()
        sent_before = len(outbox)  # bob's own sign-up mail

        assert _ask(client, alice, "Alice@Example.com").json()["code"] == "email_same_as_current"
        taken = _ask(client, alice, "bob@example.com")
        assert (taken.status_code, taken.json()["code"]) == (409, "email_taken")
        blocked = _ask(client, alice, "blocked@example.com")
        assert (blocked.status_code, blocked.json()["code"]) == (400, "email_unavailable")
        assert _ask(client, alice, "né@example.com").status_code == 422
        assert len(outbox) == sent_before

    def test_two_requests_a_day(self, client, alice, outbox):
        assert _ask(client, alice).status_code == 201
        assert _ask(client, alice, "other@example.com").status_code == 201

        third = _ask(client, alice, "third@example.com")

        assert (third.status_code, third.json()["code"]) == (429, "email_change_limited")

    def test_one_change_a_day(self, client, alice, outbox):
        _ask(client, alice)
        _approve(client, _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review"))
        _confirm(client, _token(_mail_to(outbox, NEW)[2], "/email-change/confirm"))
        assert _user(alice["id"]).email == NEW
        # The change signed every session out: sign in again, with the new address.
        token = client.post("/auth/login", json={"identifier": NEW, "password": PASSWORD}).json()["access_token"]

        again = _ask(client, {"headers": auth_headers(token)}, "later@example.com")

        assert (again.status_code, again.json()["code"]) == (429, "email_change_limited")


class TestBoth:

    def test_approve_then_confirm_changes_the_address(self, client, alice, outbox):
        db = TestingSessionLocal()
        try:
            reset_link = email_token_service.issue(
                db, alice["id"], email_token_service.PURPOSE_PASSWORD_RESET, timedelta(minutes=30))
            db.commit()
        finally:
            db.close()
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        approved = _approve(client, review)
        assert _shown("email_change_approved_heading") in approved.text
        assert _user(alice["id"]).email == "alice@example.com"

        done = _confirm(client, confirm)

        assert _shown("email_changed_heading") in done.text
        assert NEW in done.text
        user = _user(alice["id"])
        assert user.email == NEW and user.email_verified is True
        assert "email_changed" in _events(alice["id"])
        # The reset link went to the old address: it no longer works.
        db = TestingSessionLocal()
        try:
            with pytest.raises(email_token_service.InvalidTokenError):
                email_token_service.peek(db, reset_link, email_token_service.PURPOSE_PASSWORD_RESET)
        finally:
            db.close()
        # Both addresses are told; the old one sees the new address masked.
        told_old = _mail_to(outbox, "alice@example.com")
        assert told_old[1] == TRANSLATIONS["email_changed_old_subject"]["en"]
        assert "n***@example.com" in told_old[2] and NEW not in told_old[2]
        assert _mail_to(outbox, NEW)[1] == TRANSLATIONS["email_changed_new_subject"]["en"]
        # And the new address signs in — the old session ended with the change.
        login = client.post("/auth/login", json={"identifier": NEW, "password": PASSWORD})
        assert login.status_code == 200
        assert client.get(API, headers=auth_headers(login.json()["access_token"])).json() is None

    def test_confirm_then_approve_changes_it_and_the_old_page_stays_masked(self, client, alice, outbox):
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        assert _shown("email_change_confirmed_heading") in _confirm(client, confirm).text
        done = _approve(client, review)

        assert _shown("email_changed_heading") in done.text
        assert "n***@example.com" in done.text and NEW not in done.text
        assert _user(alice["id"]).email == NEW

    def test_an_address_taken_meanwhile_cancels_the_change(self, client, alice, outbox):
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")
        _approve(client, review)
        register_user(client, "carol", NEW)

        taken = _confirm(client, confirm)

        assert _shown("email_change_taken_heading") in taken.text
        assert _user(alice["id"]).email == "alice@example.com"
        assert client.get(API, headers=alice["headers"]).json() is None

    def test_an_expired_change_does_nothing(self, client, alice, outbox):
        _ask(client, alice)
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")
        db = TestingSessionLocal()
        try:
            req = db.execute(select(EmailChangeRequest)).scalar_one()
            req.expires_at = datetime.now(timezone.utc) - timedelta(minutes=1)
            db.commit()
        finally:
            db.close()

        assert _shown("email_change_link_invalid") in _confirm(client, confirm).text
        assert _user(alice["id"]).email == "alice@example.com"


class TestSignOut:
    """Once both addresses agree, every session ends and only the new address
    signs in — the old one is refused before and after."""

    def _login(self, client, identifier):
        return client.post("/auth/login", json={"identifier": identifier, "password": PASSWORD})

    def _complete(self, client, account, outbox):
        _ask(client, account)
        _approve(client, _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review"))
        assert _shown("email_changed_heading") in _confirm(
            client, _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")).text

    def test_every_session_ends_and_only_the_new_address_signs_in(self, client, alice, outbox):
        # A second device, signed in on its own, with push registered.
        second = self._login(client, "alice@example.com").json()
        registered = client.post(
            "/devices", json={"token": "alice-phone", "platform": "android", "locale": "en"},
            headers=auth_headers(second["access_token"]),
        )
        assert registered.status_code == 204

        self._complete(client, alice, outbox)

        # Neither device works: not with its access token, which has not
        # expired, and not by renewing the session.
        for access, refresh in ((alice["access"], alice["refresh"]),
                                (second["access_token"], second["refresh_token"])):
            assert client.get("/users/me", headers=auth_headers(access)).status_code == 401
            renewed = client.post("/auth/refresh", json={"refresh_token": refresh})
            assert (renewed.status_code, renewed.json()["code"]) == (401, "invalid_grant")
        # No signed-in device remains to send notifications to.
        db = TestingSessionLocal()
        try:
            assert db.query(DeviceToken).filter(DeviceToken.user_id == alice["id"]).count() == 0
        finally:
            db.close()

        # The old address cannot sign in — before the new one has...
        before = self._login(client, "alice@example.com")
        assert (before.status_code, before.json()["code"]) == (401, "login_invalid")
        # ...the new one does, and its session works...
        signed_in = self._login(client, NEW)
        assert signed_in.status_code == 200
        me = client.get("/users/me", headers=auth_headers(signed_in.json()["access_token"]))
        assert (me.status_code, me.json()["email"]) == (200, NEW)
        # ...and the old address still cannot, after.
        after = self._login(client, "alice@example.com")
        assert (after.status_code, after.json()["code"]) == (401, "login_invalid")

    def test_nothing_is_signed_out_while_the_change_waits(self, client, alice, outbox):
        _ask(client, alice)
        _approve(client, _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review"))

        assert client.get("/users/me", headers=alice["headers"]).status_code == 200
        assert self._login(client, "alice@example.com").status_code == 200


OLD_SUB, NEW_SUB = "google-sub-old", "google-sub-new"


def _with_google(client, *, password: bool) -> dict:
    """gina, linked to the Google account of her current address (OLD_SUB), with
    or without a password."""
    body = register_user(client, "gina", "gina@x.com")
    db = TestingSessionLocal()
    try:
        user = db.get(User, uuid.UUID(body["user_id"]))
        user.google_sub = OLD_SUB
        if not password:
            user.password_hash = None
        db.commit()
    finally:
        db.close()
    return {"id": uuid.UUID(body["user_id"]), "headers": auth_headers(body["access_token"])}


def _change_gina(client, monkeypatch, account, outbox, *, password: bool):
    """Both addresses agree; answers the last link's page."""
    if password:
        payload = {"new_email": NEW, "password": PASSWORD}
    else:
        patch_google_verifier(monkeypatch, sub=OLD_SUB, email="gina@x.com")
        payload = {"new_email": NEW, "google_id_token": "t"}
    assert client.post(API, json=payload, headers=account["headers"]).status_code == 201
    _approve(client, _token(_mail_to(outbox, "gina@x.com")[2], "/email-change/review"))
    page = _confirm(client, _token(_mail_to(outbox, NEW)[2], "/email-change/confirm"))
    assert _shown("email_changed_heading") in page.text
    return page


def _google_sign_in(client, monkeypatch, sub, email):
    """The app's first post for a Google account: no tos_accepted, which only a
    new account needs (tos_required)."""
    patch_google_verifier(monkeypatch, sub=sub, email=email)
    return client.post("/auth/google", json={"id_token": "t"})


def _user_count() -> int:
    db = TestingSessionLocal()
    try:
        return db.query(User).count()
    finally:
        db.close()


class TestGoogle:
    """The Google sign-in belonged to the old address: it ends with the change,
    and Google with the new address links itself at its first sign-in."""

    def test_the_old_google_account_no_longer_signs_in(self, client, monkeypatch, outbox):
        gina = _with_google(client, password=True)
        accounts = _user_count()
        _change_gina(client, monkeypatch, gina, outbox, password=True)
        assert _user_count() == accounts

        # Before the new address has signed in, the old Google account finds no
        # account: it is offered a new one (tos_required) and creates none.
        before = _google_sign_in(client, monkeypatch, OLD_SUB, "gina@x.com")
        assert (before.status_code, before.json()["code"]) == (400, "tos_required")
        assert _user_count() == accounts

        # Google with the new address signs in to gina's account and is its link now.
        signed_in = _google_sign_in(client, monkeypatch, NEW_SUB, NEW)
        assert signed_in.status_code == 200
        assert uuid.UUID(signed_in.json()["user_id"]) == gina["id"]
        assert _user(gina["id"]).google_sub == NEW_SUB
        # Her password still signs in, with the new address.
        login = client.post("/auth/login", json={"identifier": NEW, "password": PASSWORD})
        assert login.status_code == 200

        # And after, the old Google account still finds nothing.
        after = _google_sign_in(client, monkeypatch, OLD_SUB, "gina@x.com")
        assert (after.status_code, after.json()["code"]) == (400, "tos_required")
        assert _user_count() == accounts

    def test_a_google_only_account_chooses_a_password_with_forgot_password(
        self, client, monkeypatch, outbox,
    ):
        gina = _with_google(client, password=False)

        # While Google is linked the account needs no password; the email says
        # so and offers one anyway (since 2026-12-15 — it used to send nothing).
        client.post("/auth/forgot-password", json={"email": "gina@x.com"})
        offered = [m for m in outbox if m[0] == "gina@x.com" and "reset-password?token=" in m[2]]
        assert len(offered) == 1
        assert TRANSLATIONS["choose_password_email_body_google"]["en"] in offered[0][2]

        _change_gina(client, monkeypatch, gina, outbox, password=False)
        assert _user(gina["id"]).google_sub is None

        # Without Google, a password is the way back in: the new address gets
        # the link, and the password chosen there signs in with it.
        client.post("/auth/forgot-password", json={"email": NEW})
        html = _mail_to(outbox, NEW)[2]
        assert "reset-password?token=" in html
        assert TRANSLATIONS["choose_password_email_body"]["en"] in html
        reset_token = re.search(r"token=([A-Za-z0-9_\-]+)", html).group(1)
        done = client.post("/web/reset-password", data={
            "token": reset_token, "password": "chosen-at-last-9", "password_confirm": "chosen-at-last-9",
        })
        assert done.status_code == 200
        login = client.post("/auth/login", json={"identifier": NEW, "password": "chosen-at-last-9"})
        assert login.status_code == 200
        assert uuid.UUID(login.json()["user_id"]) == gina["id"]

    @pytest.mark.parametrize("password", [True, False])
    def test_the_last_page_and_the_new_address_say_how_to_sign_in(
        self, client, monkeypatch, outbox, password,
    ):
        gina = _with_google(client, password=password)
        page = _change_gina(client, monkeypatch, gina, outbox, password=password)

        said = "email_change_google_ended_password" if password else "email_change_google_ended_no_password"
        unsaid = "email_change_google_ended_no_password" if password else "email_change_google_ended_password"
        assert _shown(said) in page.text
        assert _shown(unsaid) not in page.text
        changed = [m for m in outbox if m[0] == NEW and m[1] == TRANSLATIONS["email_changed_new_subject"]["en"]]
        assert len(changed) == 1
        assert TRANSLATIONS[said]["en"] in changed[0][2]
        assert TRANSLATIONS[unsaid]["en"] not in changed[0][2]

    def test_an_account_without_google_is_told_nothing_about_it(self, client, alice, outbox):
        _ask(client, alice)
        _approve(client, _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review"))
        page = _confirm(client, _token(_mail_to(outbox, NEW)[2], "/email-change/confirm"))

        assert _shown("email_changed_heading") in page.text
        for key in ("email_change_google_ended_password", "email_change_google_ended_no_password"):
            assert _shown(key) not in page.text
            assert all(TRANSLATIONS[key]["en"] not in m[2] for m in outbox)


class TestCancel:

    def test_the_old_address_cancels(self, client, alice, outbox):
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        assert _shown("email_change_cancelled_heading") in _cancel(client, review).text

        assert _shown("email_change_link_invalid") in _confirm(client, confirm).text
        assert _user(alice["id"]).email == "alice@example.com"
        assert "email_change_cancelled" in _events(alice["id"])

    def test_the_app_cancels_and_cancelling_twice_answers_the_same(self, client, alice, outbox):
        _ask(client, alice)
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        assert client.delete(API, headers=alice["headers"]).status_code == 204
        assert client.delete(API, headers=alice["headers"]).status_code == 204

        assert client.get(API, headers=alice["headers"]).json() is None
        assert _shown("email_change_link_invalid") in _confirm(client, confirm).text

    def test_a_newer_request_cancels_the_last(self, client, alice, outbox):
        _ask(client, alice)
        first_confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        _ask(client, alice, "second@example.com")

        assert _shown("email_change_link_invalid") in _confirm(client, first_confirm).text
        assert client.get(API, headers=alice["headers"]).json()["new_email"] == "second@example.com"


class TestWait:

    def test_the_old_address_can_only_cancel_and_the_sweep_sends_the_link_after_7_days(
            self, client, alice, outbox):
        response = _ask(client, alice, lost_old_address=True)
        assert response.json()["mode"] == "wait"
        assert response.json()["available_at"] is not None
        old = _mail_to(outbox, "alice@example.com")
        assert old[1] == TRANSLATIONS["email_change_wait_subject"]["en"]
        assert not [m for m in outbox if m[0] == NEW]
        review = _token(old[2], "/email-change/review")

        page = client.get(f"/email-change/review?token={review}")
        assert _shown("email_change_cancel_button") in page.text
        assert _shown("email_change_approve_button") not in page.text
        assert _shown("email_change_link_invalid") in _approve(client, review).text

        assert _run_sweep()["email_change_links_sent"] == 0
        db = TestingSessionLocal()
        try:
            req = db.execute(select(EmailChangeRequest)).scalar_one()
            req.available_at = datetime.now(timezone.utc) - timedelta(minutes=1)
            db.commit()
        finally:
            db.close()
        assert _run_sweep()["email_change_links_sent"] == 1
        assert _run_sweep()["email_change_links_sent"] == 0

        done = _confirm(client, _token(_mail_to(outbox, NEW)[2], "/email-change/confirm"))

        assert _shown("email_changed_heading") in done.text
        assert _user(alice["id"]).email == NEW

    def test_the_old_address_cancels_during_the_wait(self, client, alice, outbox):
        _ask(client, alice, lost_old_address=True)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")

        _cancel(client, review)
        db = TestingSessionLocal()
        try:
            req = db.execute(select(EmailChangeRequest)).scalar_one()
            req.available_at = datetime.now(timezone.utc) - timedelta(minutes=1)
            db.commit()
        finally:
            db.close()

        assert _run_sweep()["email_change_links_sent"] == 0
        assert _user(alice["id"]).email == "alice@example.com"


class TestPages:

    def test_opening_a_link_never_spends_it(self, client, alice, outbox):
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")
        confirm = _token(_mail_to(outbox, NEW)[2], "/email-change/confirm")

        for _ in range(2):
            page = client.get(f"/email-change/review?token={review}")
            assert "n***@example.com" in page.text and NEW not in page.text
            assert _shown("email_change_approve_button") in page.text
            assert NEW in client.get(f"/email-change/confirm?token={confirm}").text

        assert _user(alice["id"]).email == "alice@example.com"

    @pytest.mark.parametrize("path", ["/email-change/review", "/email-change/confirm"])
    def test_a_bad_link_says_so(self, client, path):
        page = client.get(f"{path}?token=not-a-token")
        assert page.status_code == 200
        assert _shown("email_change_link_invalid") in page.text

    def test_a_link_of_the_other_kind_is_refused(self, client, alice, outbox):
        _ask(client, alice)
        review = _token(_mail_to(outbox, "alice@example.com")[2], "/email-change/review")

        assert _shown("email_change_link_invalid") in _confirm(client, review).text
        assert _user(alice["id"]).email == "alice@example.com"

    def test_the_pages_speak_the_link_language(self, client, alice, outbox):
        _ask(client, alice, lang="fr")
        old = _mail_to(outbox, "alice@example.com")
        assert old[1] == TRANSLATIONS["email_change_old_subject"]["fr"]
        review = _token(old[2], "/email-change/review")
        assert "lang=fr" in old[2]

        page = client.get(f"/email-change/review?token={review}&lang=fr")

        assert _shown("email_change_approve_button", "fr") in page.text


class TestPurge:

    def test_closed_requests_go_after_30_days_with_their_links(self, client, alice, outbox):
        _ask(client, alice)
        client.delete(API, headers=alice["headers"])
        _ask(client, alice, "kept@example.com")
        db = TestingSessionLocal()
        try:
            cancelled = db.execute(select(EmailChangeRequest).where(
                EmailChangeRequest.cancelled_at.is_not(None))).scalar_one()
            cancelled.cancelled_at = datetime.now(timezone.utc) - timedelta(days=31)
            cancelled_id = cancelled.id
            db.commit()
        finally:
            db.close()

        assert _run_sweep()["email_change_requests_purged"] == 1

        db = TestingSessionLocal()
        try:
            assert db.get(EmailChangeRequest, cancelled_id) is None
            assert not db.execute(select(EmailToken).where(
                EmailToken.email_change_id == cancelled_id)).first()
            assert db.execute(select(EmailChangeRequest)).scalar_one().new_email == "kept@example.com"
        finally:
            db.close()
