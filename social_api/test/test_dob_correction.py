"""
test_dob_correction.py — correcting a date of birth (dob_correction_service).

The person asks in the app; a moderator decides at /admin/dob-corrections. No
proof of age is ever asked. A date under 16 is never approved: the moderator
suspends the account, and the sweep deletes it 30 days later unless it was
restored or an appeal is waiting.

  TestRequest   — what the person may ask, the refusals, one pending request at
                  a time, two a day, withdrawing, where the date came from.
  TestModerator — the queue, approve, decline, suspend, each decision once.
  TestUnderage  — the deletion 30 days after a suspension, and what holds it.
"""

import re
import uuid
from datetime import date, datetime, timedelta, timezone
from pathlib import Path

import pytest
from sqlalchemy import select, update

from app.config import get_settings
from app.i18n import TRANSLATIONS
from app.models.dob_correction_request import DobCorrectionRequest
from app.models.legal_escalation import LegalEscalation
from app.models.moderation_log import ModerationLog
from app.models.user import User
from app.services import account_service, admin_service, dob_correction_service, sweep_service
from conftest import (
    ADMIN_BASIC, TestingSessionLocal, admin_session, auth_headers, make_admin,
    register_user,
)

API = "/users/me/dob-correction"
PAGE = "/admin/dob-corrections"
SIGNED_UP = date(2000, 1, 1)  # conftest.ADULT_DOB, typed at sign-up
TYPO = date(2001, 1, 1)
_today = date.today()
CHILD = date(_today.year - 10, 6, 15)  # ten, whatever the day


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
def dana(client):
    body = register_user(client, "dana", "dana@example.com")
    return {"id": uuid.UUID(body["user_id"]), "headers": auth_headers(body["access_token"])}


@pytest.fixture()
def moderator(client, admin_enabled):
    body = register_user(client, "opsadmin", "ops@example.com")
    make_admin("ops@example.com")
    admin_session(client, "ops@example.com")
    return uuid.UUID(body["user_id"])


def _ask(client, account, when, **extra):
    payload = {"date_of_birth": when.isoformat(), **extra}
    return client.post(API, json=payload, headers=account["headers"])


def _decide(client, request_id, decision):
    return client.post(
        f"{PAGE}/{request_id}/decide", data={"decision": decision},
        auth=ADMIN_BASIC, follow_redirects=False,
    )


def _user(user_id) -> User | None:
    db = TestingSessionLocal()
    try:
        return db.get(User, user_id)
    finally:
        db.close()


def _requests(user_id) -> list[DobCorrectionRequest]:
    db = TestingSessionLocal()
    try:
        return db.execute(
            select(DobCorrectionRequest)
            .where(DobCorrectionRequest.user_id == user_id)
            .order_by(DobCorrectionRequest.created_at)
        ).scalars().all()
    finally:
        db.close()


def _pending_id(user_id) -> uuid.UUID:
    [req] = [r for r in _requests(user_id) if r.status == "pending"]
    return req.id


def _tr(key: str, lang: str = "en", **kw) -> str:
    text = TRANSLATIONS[key][lang]
    return text.format(**kw) if kw else text


class TestRequest:

    def test_a_request_waits_for_a_moderator(self, client, dana):
        asked = _ask(client, dana, TYPO, lang="fr")
        assert asked.status_code == 201
        body = asked.json()
        assert (body["requested_date"], body["status"], body["under_minimum_age"]) == (
            TYPO.isoformat(), "pending", False)
        assert body["decided_at"] is None
        assert client.get(API, headers=dana["headers"]).json() == body

        # Nothing changes until a moderator decides.
        me = client.get("/users/me", headers=dana["headers"]).json()
        assert (me["date_of_birth"], me["dob_source"]) == (SIGNED_UP.isoformat(), "self")
        [req] = _requests(dana["id"])
        assert (req.previous_date, req.previous_source, req.lang) == (SIGNED_UP, "self", "fr")

    def test_nothing_asked_reads_as_null(self, client, dana):
        response = client.get(API, headers=dana["headers"])
        assert (response.status_code, response.json()) == (200, None)

    def test_the_same_date_and_an_impossible_one_are_refused(self, client, dana):
        same = _ask(client, dana, SIGNED_UP)
        assert (same.status_code, same.json()["code"]) == (400, "dob_same_as_current")
        future = _ask(client, dana, _today + timedelta(days=1))
        assert future.status_code == 422
        assert _requests(dana["id"]) == []

    def test_an_account_with_no_date_declares_it_at_the_terms_gate(self, client, dana):
        db = TestingSessionLocal()
        try:
            db.execute(update(User).where(User.id == dana["id"])
                       .values(date_of_birth=None, dob_source=None))
            db.commit()
        finally:
            db.close()
        refused = _ask(client, dana, TYPO)
        assert (refused.status_code, refused.json()["code"]) == (409, "dob_not_declared")

    def test_a_date_under_16_needs_the_warning_confirmed(self, client, dana):
        unconfirmed = _ask(client, dana, CHILD)
        assert (unconfirmed.status_code, unconfirmed.json()["code"]) == (
            400, "underage_confirmation_required")
        assert _requests(dana["id"]) == []

        confirmed = _ask(client, dana, CHILD, confirm_under_minimum_age=True)
        assert confirmed.status_code == 201
        assert confirmed.json()["under_minimum_age"] is True

    def test_a_new_request_replaces_the_pending_one(self, client, dana):
        _ask(client, dana, TYPO)
        second = _ask(client, dana, date(2000, 2, 1))
        assert second.status_code == 201
        assert [r.status for r in _requests(dana["id"])] == ["cancelled", "pending"]
        assert client.get(API, headers=dana["headers"]).json()["requested_date"] == "2000-02-01"

    def test_two_requests_a_day(self, client, dana):
        assert _ask(client, dana, TYPO).status_code == 201
        assert client.delete(API, headers=dana["headers"]).status_code == 204
        assert _ask(client, dana, TYPO).status_code == 201
        third = _ask(client, dana, date(2000, 2, 1))
        assert (third.status_code, third.json()["code"]) == (429, "dob_correction_limited")

    def test_withdrawing_twice_answers_the_same(self, client, dana):
        _ask(client, dana, TYPO)
        assert client.delete(API, headers=dana["headers"]).status_code == 204
        assert client.delete(API, headers=dana["headers"]).status_code == 204
        assert [r.status for r in _requests(dana["id"])] == ["cancelled"]
        # A withdrawn request is the person's own doing: nothing to show.
        assert client.get(API, headers=dana["headers"]).json() is None


class TestModerator:

    def test_the_queue_shows_each_request_and_marks_one_under_16(
        self, client, dana, moderator,
    ):
        other = register_user(client, "omar", "omar@example.com")
        _ask(client, dana, TYPO)
        _ask(client, {"headers": auth_headers(other["access_token"])}, CHILD,
             confirm_under_minimum_age=True)

        page = client.get(PAGE, auth=ADMIN_BASIC)
        assert page.status_code == 200
        assert "dana" in page.text and "omar" in page.text
        assert TYPO.isoformat() in page.text and CHILD.isoformat() in page.text
        assert "they confirmed the warning" in page.text
        # Approve for dana's typo; only Suspend or Decline for the child's date.
        assert page.text.count('value="approve"') == 1
        assert page.text.count('value="suspend"') == 1
        assert page.text.count('value="decline"') == 2
        # The nav badge counts the queue.
        assert re.search(r"Birth dates<span class=\"badge\">2</span>", page.text)

    def test_approving_changes_the_date_and_tells_the_person(
        self, client, dana, moderator, outbox,
    ):
        _ask(client, dana, TYPO, lang="es")
        decided = _decide(client, _pending_id(dana["id"]), "approve")
        assert decided.status_code == 303 and "error" not in decided.headers["location"]

        user = _user(dana["id"])
        assert (user.date_of_birth, user.dob_source) == (TYPO, "corrected")
        [req] = _requests(dana["id"])
        assert (req.status, req.decided_by) == ("approved", moderator)
        assert req.decided_at is not None
        [(to, subject, html)] = outbox
        assert (to, subject) == ("dana@example.com", _tr("dob_correction_approved_subject", "es"))
        assert _tr("dob_correction_approved_body", "es") in html

        shown = client.get(API, headers=dana["headers"]).json()
        assert shown["status"] == "approved"
        me = client.get("/users/me", headers=dana["headers"]).json()
        assert (me["date_of_birth"], me["dob_source"]) == (TYPO.isoformat(), "corrected")

    def test_declining_keeps_the_date(self, client, dana, moderator, outbox):
        _ask(client, dana, TYPO)
        _decide(client, _pending_id(dana["id"]), "decline")

        user = _user(dana["id"])
        assert (user.date_of_birth, user.dob_source) == (SIGNED_UP, "self")
        assert [r.status for r in _requests(dana["id"])] == ["declined"]
        [(to, subject, _)] = outbox
        assert (to, subject) == ("dana@example.com", _tr("dob_correction_declined_subject"))

    def test_a_date_under_16_is_never_approved(self, client, dana, moderator, outbox):
        _ask(client, dana, CHILD, confirm_under_minimum_age=True)
        refused = _decide(client, _pending_id(dana["id"]), "approve")
        assert "error=" in refused.headers["location"]

        assert _user(dana["id"]).date_of_birth == SIGNED_UP
        assert [r.status for r in _requests(dana["id"])] == ["pending"]
        assert outbox == []

    def test_suspending_for_a_date_under_16(self, client, dana, moderator, outbox):
        _ask(client, dana, CHILD, confirm_under_minimum_age=True, lang="de")
        _decide(client, _pending_id(dana["id"]), "suspend")

        user = _user(dana["id"])
        assert user.is_active is False
        # The date stays: an appeal that restores the account must not leave an
        # active account holding a date under 16.
        assert user.date_of_birth == SIGNED_UP
        assert [r.status for r in _requests(dana["id"])] == ["suspended"]
        db = TestingSessionLocal()
        try:
            [ban] = db.execute(select(ModerationLog).where(
                ModerationLog.target_id == dana["id"])).scalars().all()
            assert (ban.action, ban.reason) == ("ban", dob_correction_service.UNDERAGE_REASON)
        finally:
            db.close()

        [(to, subject, html)] = outbox
        assert (to, subject) == ("dana@example.com", _tr("dob_underage_suspended_subject", "de"))
        assert _tr("dob_underage_suspended_body", "de", age=16, days=30) in html
        assert "/appeal/" in html
        refused = client.get("/users/me", headers=dana["headers"])
        assert refused.status_code == 403

    def test_only_a_date_under_16_suspends(self, client, dana, moderator, outbox):
        _ask(client, dana, TYPO)
        refused = _decide(client, _pending_id(dana["id"]), "suspend")
        assert "error=" in refused.headers["location"]
        assert _user(dana["id"]).is_active is True
        assert [r.status for r in _requests(dana["id"])] == ["pending"]
        assert outbox == []

    def test_each_request_is_decided_once(self, client, dana, moderator, outbox):
        _ask(client, dana, TYPO)
        request_id = _pending_id(dana["id"])
        _decide(client, request_id, "decline")
        again = _decide(client, request_id, "approve")
        assert "error=" in again.headers["location"]
        assert _user(dana["id"]).date_of_birth == SIGNED_UP
        assert len(outbox) == 1

    def test_a_withdrawn_request_can_no_longer_be_decided(self, client, dana, moderator, outbox):
        _ask(client, dana, TYPO)
        request_id = _pending_id(dana["id"])
        client.delete(API, headers=dana["headers"])
        refused = _decide(client, request_id, "approve")
        assert "error=" in refused.headers["location"]
        assert _user(dana["id"]).date_of_birth == SIGNED_UP


def _suspend_child(client, dana, lang="en") -> uuid.UUID:
    _ask(client, dana, CHILD, confirm_under_minimum_age=True, lang=lang)
    request_id = _pending_id(dana["id"])
    _decide(client, request_id, "suspend")
    return request_id


def _days_ago(request_id, days: int) -> None:
    db = TestingSessionLocal()
    try:
        db.execute(update(DobCorrectionRequest)
                   .where(DobCorrectionRequest.id == request_id)
                   .values(decided_at=datetime.now(timezone.utc) - timedelta(days=days)))
        db.commit()
    finally:
        db.close()


def _sweep() -> dict:
    db = TestingSessionLocal()
    try:
        return sweep_service.run_moderation_sweep(db, get_settings())
    finally:
        db.close()


class TestUnderage:

    def test_the_account_goes_30_days_after_the_suspension(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana, lang="fr")
        outbox.clear()
        _days_ago(request_id, 31)

        assert _sweep()["underage_erasures"] == 1
        assert _user(dana["id"]) is None
        # Its request went with it; the suspension's audit row stays.
        assert _requests(dana["id"]) == []
        db = TestingSessionLocal()
        try:
            assert account_service.is_signup_blocked(db, "dana@example.com")
            assert db.execute(select(ModerationLog).where(
                ModerationLog.target_id == dana["id"])).scalars().first() is not None
        finally:
            db.close()
        [(to, subject, html)] = outbox
        assert (to, subject) == ("dana@example.com", _tr("dob_underage_erased_subject", "fr"))
        assert _tr("dob_underage_erased_body", "fr", age=16) in html

    def test_nothing_happens_before_30_days(self, client, dana, moderator, outbox):
        request_id = _suspend_child(client, dana)
        _days_ago(request_id, 29)
        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None

    def test_a_restored_account_stays_even_if_suspended_again(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana)
        db = TestingSessionLocal()
        try:
            admin = db.get(User, moderator)
            admin_service.unban_user(db, admin, db.get(User, dana["id"]), "typo, appeal by email")
        finally:
            db.close()
        # Restored at once, not when the sweep next looks...
        assert [r.status for r in _requests(dana["id"])] == ["restored"]

        # ...so a suspension for something else, inside the 30 days, brings
        # nothing back.
        db = TestingSessionLocal()
        try:
            admin = db.get(User, moderator)
            admin_service.ban_user(db, admin, db.get(User, dana["id"]), "harassment")
        finally:
            db.close()
        _days_ago(request_id, 31)
        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None

    def test_an_account_reactivated_outside_the_app_is_never_erased(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana)
        # An operator's SQL, which no code path marks: the sweep's safety net.
        db = TestingSessionLocal()
        try:
            db.execute(update(User).where(User.id == dana["id"]).values(is_active=True))
            db.commit()
        finally:
            db.close()
        _days_ago(request_id, 31)

        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None
        assert [r.status for r in _requests(dana["id"])] == ["restored"]

    def test_an_appeal_that_lifts_the_suspension_ends_it(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana)
        token = re.search(r"/appeal/([A-Za-z0-9_\-.]+)", outbox[-1][2]).group(1)
        client.post("/web/appeal", data={"token": token, "reason": "I typed the wrong year."})
        db = TestingSessionLocal()
        try:
            from app.models.appeal import Appeal
            from app.services import appeal_service
            appeal = db.execute(select(Appeal).where(Appeal.user_id == dana["id"])).scalar_one()
            appeal_service.decide_appeal(db, db.get(User, moderator), appeal, "restore", "")
        finally:
            db.close()

        assert _user(dana["id"]).is_active is True
        assert [r.status for r in _requests(dana["id"])] == ["restored"]
        _days_ago(request_id, 31)
        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None

    def test_an_appeal_waiting_holds_the_deletion_until_it_is_decided(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana)
        token = re.search(r"/appeal/([A-Za-z0-9_\-.]+)", outbox[-1][2]).group(1)
        filed = client.post("/web/appeal", data={"token": token, "reason": "I typed the wrong year."})
        assert filed.status_code == 200
        _days_ago(request_id, 31)

        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None

        db = TestingSessionLocal()
        try:
            from app.models.appeal import Appeal
            from app.services import appeal_service
            appeal = db.execute(select(Appeal).where(Appeal.user_id == dana["id"])).scalar_one()
            appeal_service.decide_appeal(db, db.get(User, moderator), appeal, "uphold", "")
        finally:
            db.close()
        assert _sweep()["underage_erasures"] == 1
        assert _user(dana["id"]) is None

    def test_a_legal_hold_waits_for_the_escalation_to_close(
        self, client, dana, moderator, outbox,
    ):
        request_id = _suspend_child(client, dana)
        db = TestingSessionLocal()
        try:
            hold = LegalEscalation(target_type="user", target_id=dana["id"], source="report")
            db.add(hold)
            db.commit()
            hold_id = hold.id
        finally:
            db.close()
        _days_ago(request_id, 31)

        assert _sweep()["underage_erasures"] == 0
        assert _user(dana["id"]) is not None

        db = TestingSessionLocal()
        try:
            db.get(LegalEscalation, hold_id).closed_at = datetime.now(timezone.utc)
            db.commit()
        finally:
            db.close()
        assert _sweep()["underage_erasures"] == 1
        assert _user(dana["id"]) is None


FLUTTER_LIB = Path(__file__).resolve().parents[2] / "social_flutter" / "lib"


def test_the_app_tells_the_same_numbers():
    """The app's warning names the minimum age and the 30 days before a
    suspended account is deleted: read from its source, like test_text_limits."""
    def constant(relative: str, name: str) -> int:
        source = (FLUTTER_LIB / relative).read_text(encoding="utf-8")
        match = re.search(rf"const int {name} = (\d+);", source)
        assert match, f"{name} not found in {relative}"
        return int(match.group(1))

    from app.services.age_service import MINIMUM_AGE
    assert constant("shared/widgets/date_of_birth_field.dart", "kMinimumAge") == MINIMUM_AGE
    assert constant("features/profile/domain/dob_correction.dart", "kUnderageErasureDays") == (
        dob_correction_service.UNDERAGE_ERASURE_DELAY.days)
