"""
test_password_reset.py — Password-reset flow (email link → web form).

Emails are never sent: app.services.email_service.send_email is monkeypatched
to capture the message, from which we extract the reset token.
"""

import re

import app.services.email_service as email_service_mod
from conftest import register_user


def _capture_emails(monkeypatch):
    sent = []
    monkeypatch.setattr(
        email_service_mod,
        "send_email",
        lambda to, subject, html: sent.append({"to": to, "subject": subject, "html": html}),
    )
    return sent


def _token_from(html: str) -> str:
    m = re.search(r"token=([A-Za-z0-9_-]+)", html)
    assert m, f"no token in email html: {html}"
    return m.group(1)


def test_forgot_password_sends_link_for_existing_account(client, monkeypatch):
    register_user(client, "resetme", "reset@example.com")
    sent = _capture_emails(monkeypatch)  # capture only the reset email, not registration's
    r = client.post("/auth/forgot-password", json={"email": "reset@example.com"})
    assert r.status_code == 200
    assert len(sent) == 1
    assert sent[0]["to"] == "reset@example.com"
    assert "reset-password?token=" in sent[0]["html"]


def test_forgot_password_is_enumeration_safe(client, monkeypatch):
    sent = _capture_emails(monkeypatch)
    r = client.post("/auth/forgot-password", json={"email": "nobody@example.com"})
    assert r.status_code == 200  # identical response to the existing-account case
    assert sent == []  # but nothing is actually sent


def test_reset_updates_password_and_revokes_sessions(client, monkeypatch):
    register_user(client, "changer", "change@example.com", password="oldpass123")
    sent = _capture_emails(monkeypatch)
    client.post("/auth/forgot-password", json={"email": "change@example.com"})
    token = _token_from(sent[0]["html"])

    done = client.post("/web/reset-password", data={
        "token": token, "password": "newpass456", "password_confirm": "newpass456",
    })
    assert done.status_code == 200
    assert "Password updated" in done.text

    assert client.post("/auth/login", json={
        "identifier": "change@example.com", "password": "newpass456"}).status_code == 200
    assert client.post("/auth/login", json={
        "identifier": "change@example.com", "password": "oldpass123"}).status_code == 401


def test_reset_token_is_single_use(client, monkeypatch):
    register_user(client, "single", "single@example.com")
    sent = _capture_emails(monkeypatch)
    client.post("/auth/forgot-password", json={"email": "single@example.com"})
    token = _token_from(sent[0]["html"])

    first = client.post("/web/reset-password", data={
        "token": token, "password": "newpass456", "password_confirm": "newpass456"})
    assert "Password updated" in first.text
    second = client.post("/web/reset-password", data={
        "token": token, "password": "another789", "password_confirm": "another789"})
    assert "Password updated" not in second.text  # consumed → invalid page


def test_a_reset_retires_every_other_outstanding_link(client, monkeypatch):
    """Each forgot-password request mints its own link; one left in an old email
    must not reset the password again after the user already chose a new one."""
    register_user(client, "twolinks", "twolinks@example.com")
    sent = _capture_emails(monkeypatch)
    client.post("/auth/forgot-password", json={"email": "twolinks@example.com"})
    client.post("/auth/forgot-password", json={"email": "twolinks@example.com"})
    first, second = (_token_from(m["html"]) for m in sent)

    used = client.post("/web/reset-password", data={
        "token": second, "password": "newpass456", "password_confirm": "newpass456"})
    assert "Password updated" in used.text
    stale = client.post("/web/reset-password", data={
        "token": first, "password": "hijack789x", "password_confirm": "hijack789x"})
    assert "Password updated" not in stale.text
    assert client.post("/auth/login", json={
        "identifier": "twolinks@example.com", "password": "newpass456"}).status_code == 200


def test_reset_password_mismatch_shows_error(client, monkeypatch):
    register_user(client, "mism", "mism@example.com")
    sent = _capture_emails(monkeypatch)
    client.post("/auth/forgot-password", json={"email": "mism@example.com"})
    token = _token_from(sent[0]["html"])
    r = client.post("/web/reset-password", data={
        "token": token, "password": "abcd1234", "password_confirm": "different1"})
    assert "do not match" in r.text.lower()


def test_reset_with_bad_token_shows_invalid_page(client):
    r = client.post("/web/reset-password", data={
        "token": "garbage", "password": "newpass456", "password_confirm": "newpass456"})
    assert "no longer valid" in r.text.lower()


def _google_only_account(client, monkeypatch, email="gonly@gmail.com"):
    """An account made with Google: Google linked, no password."""
    import app.routers.auth as auth_router
    monkeypatch.setattr(
        auth_router, "verify_google_id_token",
        lambda t: {"sub": "g-noreset", "email": email,
                   "email_verified": True, "name": "G", "picture": None},
    )
    r = client.post("/auth/google", json={
        "id_token": "fake", "tos_accepted": True, "date_of_birth": "2000-01-01"})
    assert r.status_code == 200


def test_a_google_account_without_a_password_gets_a_link_to_choose_one(client, monkeypatch):
    # Until 2026-12-15 forgot-password sent such an account nothing, and the
    # screen still said a link was on its way: it looked broken.
    _google_only_account(client, monkeypatch)
    sent = _capture_emails(monkeypatch)

    r = client.post("/auth/forgot-password", json={"email": "gonly@gmail.com"})

    assert r.status_code == 200
    assert len(sent) == 1
    assert sent[0]["subject"] == "Choose a password for your Ntripi account"
    assert "signs in with Google, so it has no password and needs none" in sent[0]["html"]
    done = client.post("/web/reset-password", data={
        "token": _token_from(sent[0]["html"]),
        "password": "chosen456", "password_confirm": "chosen456",
    })
    assert "Password updated" in done.text
    # The password it chose signs in, and Google still does too.
    assert client.post("/auth/login", json={
        "identifier": "gonly@gmail.com", "password": "chosen456"}).status_code == 200
    assert client.post("/auth/google", json={"id_token": "fake"}).status_code == 200


def test_the_email_is_in_the_language_the_app_sent(client, monkeypatch):
    register_user(client, "polyglot", "polyglot@example.com")
    sent = _capture_emails(monkeypatch)

    client.post("/auth/forgot-password", json={"email": "polyglot@example.com", "lang": "fr"})

    assert sent[0]["subject"] == "Réinitialisez votre mot de passe Ntripi"
    assert "Ce lien expire dans 30 minutes." in sent[0]["html"]
    # The link opens the reset page in the same language. branded_email_html
    # escapes it, so the separator arrives as an entity.
    assert "&amp;lang=fr" in sent[0]["html"]


def test_a_build_that_sends_no_language_or_an_unknown_one_gets_english(client, monkeypatch):
    from app.limiter import limiter

    register_user(client, "unspoken", "unspoken@example.com")
    sent = _capture_emails(monkeypatch)

    client.post("/auth/forgot-password", json={"email": "unspoken@example.com"})
    limiter._storage.reset()
    client.post("/auth/forgot-password", json={"email": "unspoken@example.com", "lang": "xx"})

    assert [m["subject"] for m in sent] == ["Reset your Ntripi password"] * 2
    assert "&amp;lang=en" in sent[1]["html"]


def test_a_google_accounts_emails_count_toward_the_same_limit(client, monkeypatch):
    _google_only_account(client, monkeypatch, email="gcapped@gmail.com")
    sent = _capture_emails(monkeypatch)

    for _ in range(3):
        client.post("/auth/forgot-password", json={"email": "gcapped@gmail.com"})

    assert len(sent) == 2  # two an hour, whichever email it is


def _reset_token(client, monkeypatch, email: str) -> str:
    sent = _capture_emails(monkeypatch)
    client.post("/auth/forgot-password", json={"email": email})
    return _token_from(sent[0]["html"])


def test_reset_with_an_over_long_password_is_a_form_error_not_a_500(client, monkeypatch):
    """bcrypt 5 raises past 72 bytes; the form must say so, not crash."""
    register_user(client, "longpass", "long@example.com")
    token = _reset_token(client, monkeypatch, "long@example.com")
    long_pw = "correct horse battery staple 1 " * 3  # 93 bytes

    r = client.post("/web/reset-password", data={
        "token": token, "password": long_pw, "password_confirm": long_pw})

    assert r.status_code == 200
    assert "too long" in r.text


def test_reset_rejects_non_ascii_digits_like_every_other_path(client, monkeypatch):
    register_user(client, "digits", "digits@example.com")
    token = _reset_token(client, monkeypatch, "digits@example.com")
    arabic_indic = "password١٢٣"  # digits the API and the app refuse

    r = client.post("/web/reset-password", data={
        "token": token, "password": arabic_indic, "password_confirm": arabic_indic})

    assert r.status_code == 200
    assert "at least one digit" in r.text
    assert "Password updated" not in r.text


# ---------------------------------------------------------------------------
# The per-account limit (auth_service.PASSWORD_RESET_EMAIL_LIMITS): 2 links an
# hour and 5 a day, counted from email_tokens, answered the same either way.
# ---------------------------------------------------------------------------

def _reset_tokens(email: str) -> list:
    from sqlalchemy import select
    from app.models.email_token import EmailToken
    from app.models.user import User
    from conftest import TestingSessionLocal

    db = TestingSessionLocal()
    try:
        user = db.execute(select(User).where(User.email == email)).scalar_one()
        return db.execute(
            select(EmailToken).where(
                EmailToken.user_id == user.id, EmailToken.purpose == "password_reset",
            )
        ).scalars().all()
    finally:
        db.close()


def _age_tokens(email: str, by) -> None:
    """Move every link this account was sent `by` into the past."""
    from sqlalchemy import select, update
    from app.models.email_token import EmailToken
    from app.models.user import User
    from conftest import TestingSessionLocal

    db = TestingSessionLocal()
    try:
        user = db.execute(select(User).where(User.email == email)).scalar_one()
        for row in db.execute(
            select(EmailToken).where(EmailToken.user_id == user.id)
        ).scalars():
            row.created_at = row.created_at - by
        db.commit()
    finally:
        db.close()


def test_a_third_reset_within_the_hour_sends_nothing_and_answers_the_same(client, monkeypatch):
    register_user(client, "capped", "capped@example.com")
    sent = _capture_emails(monkeypatch)

    answers = [client.post("/auth/forgot-password", json={"email": "capped@example.com"})
               for _ in range(3)]

    assert len(sent) == 2
    assert len(_reset_tokens("capped@example.com")) == 2  # no link minted for the third
    assert {r.status_code for r in answers} == {200}
    assert len({r.text for r in answers}) == 1  # the limit is never visible


def test_the_hourly_limit_rolls_and_the_daily_one_stops_the_sixth(client, monkeypatch):
    from datetime import timedelta
    from app.limiter import limiter

    register_user(client, "daily", "daily@example.com")
    sent = _capture_emails(monkeypatch)

    def ask_twice():
        # A fresh connection's count each time: the per-account limit must hold
        # however many connections ask (slowapi allows 3 an hour per IP).
        limiter._storage.reset()
        for _ in range(2):
            r = client.post("/auth/forgot-password", json={"email": "daily@example.com"})
            assert r.status_code == 200

    ask_twice()
    _age_tokens("daily@example.com", timedelta(hours=2))  # an hour later: two more
    ask_twice()
    _age_tokens("daily@example.com", timedelta(hours=2))
    ask_twice()  # the fifth goes; the sixth in 24 h does not

    assert len(sent) == 5

    _age_tokens("daily@example.com", timedelta(hours=24))  # a day on: allowed again
    ask_twice()
    assert len(sent) == 7


def test_other_kinds_of_link_do_not_count_toward_the_reset_limit(client, monkeypatch):
    from datetime import timedelta
    from sqlalchemy import select
    from app.models.user import User
    from app.services import email_token_service
    from conftest import TestingSessionLocal

    register_user(client, "mixed", "mixed@example.com")
    db = TestingSessionLocal()
    try:
        user = db.execute(select(User).where(User.email == "mixed@example.com")).scalar_one()
        for purpose in (email_token_service.PURPOSE_EMAIL_VERIFY,
                        email_token_service.PURPOSE_ACCOUNT_DELETE):
            for _ in range(3):
                email_token_service.issue(db, user.id, purpose, timedelta(hours=1))
        db.commit()
    finally:
        db.close()
    sent = _capture_emails(monkeypatch)

    client.post("/auth/forgot-password", json={"email": "mixed@example.com"})

    assert len(sent) == 1


def test_the_forgot_password_route_takes_no_database_session():
    """The structural half of "the same timing for every address": with no
    session the route cannot look the address up before it answers."""
    from fastapi.routing import APIRoute
    from app.main import app

    route = next(r for r in app.routes
                 if isinstance(r, APIRoute) and r.path == "/auth/forgot-password")
    names = set()

    def walk(dependant):
        for dep in dependant.dependencies:
            names.add(getattr(dep.call, "__name__", type(dep.call).__name__))
            walk(dep)

    walk(route.dependant)
    assert "get_db" not in names


def test_a_failing_mail_provider_never_reaches_the_caller(client, monkeypatch):
    register_user(client, "flaky", "flaky@example.com")

    def boom(**_):
        raise RuntimeError("provider down")

    monkeypatch.setattr(email_service_mod, "send_email", boom)
    r = client.post("/auth/forgot-password", json={"email": "flaky@example.com"})
    assert r.status_code == 200
