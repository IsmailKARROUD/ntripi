"""
test_retention_coverage.py — every table has a stated retention period.

Personal data is kept no longer than its purpose needs (GDPR Art. 5(1)(e),
Moroccan Law 09-08 Art. 3.1.e). Every table in the schema is classified below
exactly once, by how long its rows live:

  PURGED      deleted after a stated period, by the sweep or when the next row
              of its kind is written. Each entry names the tests that prove it,
              and those tests must exist.
  WITH_OWNER  lives as long as the account or the trip it belongs to, and goes
              with it. Proven here: an ON DELETE CASCADE path leads from the
              table to `users`, whose row account_service.erase_account deletes.
  KEPT        outlives the person it concerns on purpose, for the reason given.

The same discipline as test_public_surface.py and test_edit_guard_coverage.py:
a new table fails the suite until somebody states its retention here, and a
classified table that disappears fails it too, so the list stays the truth. The
privacy policy's "How long we keep it" must say the same.
"""

import ast
from pathlib import Path

import app.models  # noqa: F401 — registers every model on Base.metadata
from app.database import Base

TEST_DIR = Path(__file__).parent

# table → (the rule, the tests that prove it)
PURGED = {
    "security_audit_log": (
        "SECURITY_LOG_RETENTION_DAYS after the event — the sweep",
        ("test_moderation_sweep.py::test_security_log_rows_past_retention_are_purged",),
    ),
    "refresh_tokens": (
        "token_util.EXPIRED_TOKEN_KEPT after the token expires — the sweep",
        ("test_moderation_sweep.py::test_refresh_tokens_go_a_month_after_they_expire",),
    ),
    "email_tokens": (
        "token_util.EXPIRED_TOKEN_KEPT after the link expires — the sweep; no limit "
        "window may look back further",
        ("test_moderation_sweep.py::test_email_links_go_a_month_after_they_expire",
         "test_moderation_sweep.py::test_no_email_link_limit_looks_back_past_the_purge"),
    ),
    "email_change_requests": (
        "email_change_service.KEPT_AFTER_CLOSE after the change completes, is "
        "cancelled or expires, its links with it — the sweep",
        ("test_email_change.py::TestPurge::test_closed_requests_go_after_30_days_with_their_links",),
    ),
    "device_tokens": (
        "DEVICE_TOKEN_RETENTION_DAYS without a check-in — the sweep; at once when "
        "FCM says the token is dead",
        ("test_push.py::test_the_sweep_purges_tokens_that_stopped_checking_in",),
    ),
    "notifications": (
        "NOTIFICATION_RETENTION_DAYS after being read, NOTIFICATION_MAX_AGE_DAYS "
        "at most — the sweep",
        ("test_notifications.py::test_purge_honours_the_read_window_and_the_hard_cap",),
    ),
    "bug_reports": (
        "BUG_REPORT_RETENTION_DAYS after the report is closed, screenshot first — "
        "the sweep; an open report waits to be read",
        ("test_bug_reports.py::test_purge_only_removes_closed_reports_past_retention",),
    ),
    "place_search_usage": (
        "hourly counters, once no budget reads them — the sweep",
        ("test_places_proxy.py::test_the_sweep_purges_hours_no_budget_reads",),
    ),
    "translation_user_usage": (
        "hourly counters, once no limit reads them — the sweep",
        ("test_translation_limits.py::TestCounters::test_purge_drops_only_counters_no_limit_reads",),
    ),
    "translation_provider_usage": (
        "daily counters per engine, with no user in them, once no limit reads "
        "them — the sweep",
        ("test_translation_limits.py::TestCounters::test_purge_drops_only_counters_no_limit_reads",),
    ),
    "itinerary_edit_locks": (
        "a claim long past any revival, EDIT_LOCK_TTL_SECONDS × PURGE_TTL_MULTIPLE "
        "after its last heartbeat — the sweep",
        ("test_itinerary_edit_lock.py::test_sweep_purges_long_dead_claims",),
    ),
    "text_moderation_cache": (
        "at expiry, TEXT_MODERATION_CACHE_TTL_DAYS; holds no text and no user — "
        "the sweep",
        ("test_moderation_sweep.py::test_expired_cache_entries_are_purged",),
    ),
    "text_moderation_decisions": (
        "TEXT_MODERATION_LOG_RETENTION_DAYS after the check, once reviewed — the "
        "sweep; an unreviewed one is the moderator's queue",
        ("test_moderation_sweep.py::test_purge_never_removes_an_unreviewed_queue_item",),
    ),
    "image_moderation_logs": (
        "moderation_service.LOG_RETENTION after the scan — the sweep, and each "
        "scan; an unreviewed one waits for review, and a known-illegal-image "
        "match is kept as evidence (a legal duty)",
        ("test_image_moderation.py::TestModerationRetentionAndDelete::test_old_logs_purged_on_next_scan",
         "test_moderation_record_retention.py::test_old_image_checks_and_ip_hashes_go_without_new_traffic",
         "test_admin_moderation.py::TestFlaggedQueue::test_retention_keeps_unreviewed_queue_rows",
         "test_csam_takedown.py::TestCsamRetention::test_csam_rows_survive_a_purge_that_removes_ordinary_ones"),
    ),
    # Since 2026-12-15 (Privacy 2.10 §10): kept while what they concern exists,
    # then MODERATION_RECORD_RETENTION_YEARS after the newest of them.
    "moderation_log": (
        "MODERATION_RECORD_RETENTION_YEARS after the newest decision or report "
        "about an account, trip or review that no longer exists — the sweep; kept "
        "while it exists, and whatever a legal escalation names stays",
        ("test_moderation_record_retention.py::test_a_deleted_accounts_records_go_five_years_after_the_last_one",
         "test_moderation_record_retention.py::test_while_the_account_exists_its_records_stay",
         "test_moderation_record_retention.py::test_whatever_a_legal_escalation_names_stays"),
    ),
    "content_reports": (
        "With the moderation records about the same target (above); an anonymous "
        "reporter's IP hash after report_service.RATE_WINDOW — the sweep, and each "
        "anonymous report; a report an escalation points at stays",
        ("test_moderation_record_retention.py::test_a_deleted_accounts_records_go_five_years_after_the_last_one",
         "test_moderation_record_retention.py::test_old_image_checks_and_ip_hashes_go_without_new_traffic",
         "test_moderation_record_retention.py::test_a_report_an_escalation_points_at_keeps_its_link"),
    ),
}

# table → what it holds; it lives and goes with the account or trip it belongs to
WITH_OWNER = {
    "users": "the account itself — account_service.erase_account deletes it",
    "follows": "who follows whom",
    "user_blocks": "a block, which is a preference",
    "password_history": "the newest five password hashes; an older one goes when "
                        "a new password is set",
    "appeals": "the account's appeals against moderation decisions",
    "dob_correction_requests": "the dates of birth the account asked to correct "
                               "to, and each decision: the record of what was "
                               "declared",
    "itineraries": "the account's trips",
    "tracks": "a trip's columns of stops",
    "stops": "a trip's places",
    "annotations": "a stop's notes",
    "itinerary_annotations": "a trip's notes",
    "transit_segments": "how a trip goes from one stop to the next",
    "transport_legs": "one leg of that journey",
    "saved_itineraries": "a bookmark",
    "itinerary_allowed_users": "who may see a restricted trip",
    "itinerary_editors": "who may edit a trip",
    "content_translations": "translations of a trip's text; each also goes when "
                            "its source text changes",
}

# table → why it outlives the person it concerns
KEPT = {
    "itinerary_ratings": (
        "A review outlives its author anonymised (user_id SET NULL): the score and "
        "text stay with the trip so its average holds, as Privacy §10 says and "
        "sign-up consents to. It goes with the trip."
    ),
    "signup_blocks": (
        "A keyed hash of an erased suspended account's address, never the address, "
        "so the person cannot sign up again — until an operator lifts the block."
    ),
    "legal_escalations": (
        "A possible offence under legal review, such as a known-illegal-image "
        "match, kept as evidence. How long is a lawyer's question — "
        "docs/backlog.md."
    ),
}


def test_every_table_states_its_retention_once():
    classified = [*PURGED, *WITH_OWNER, *KEPT]
    twice = sorted({name for name in classified if classified.count(name) > 1})
    assert not twice, f"classified more than once: {twice}"

    live = set(Base.metadata.tables)
    unstated = sorted(live - set(classified))
    assert not unstated, (
        f"no stated retention for {unstated}: classify each in "
        "test_retention_coverage.py as purged after a period (naming the test "
        "that proves it), deleted with its owner, or kept for a stated reason"
    )
    gone = sorted(set(classified) - live)
    assert not gone, f"classified but no longer in the schema: {gone}"


def _cascades_to_users(table, seen: frozenset = frozenset()) -> bool:
    for fk in table.foreign_keys:
        if (fk.ondelete or "").upper() != "CASCADE":
            continue
        parent = fk.column.table
        if parent.name == "users":
            return True
        if parent.name not in seen and _cascades_to_users(parent, seen | {table.name}):
            return True
    return False


def test_what_lives_with_its_owner_is_deleted_with_it():
    """An ON DELETE CASCADE path to `users`: erasing the account takes the row."""
    tables = Base.metadata.tables
    stranded = sorted(
        name for name in WITH_OWNER
        if name != "users" and not _cascades_to_users(tables[name])
    )
    assert not stranded, f"no ON DELETE CASCADE path to users: {stranded}"


def _defined_tests(path: Path) -> set[str]:
    tree = ast.parse(path.read_text(encoding="utf-8"))
    names: set[str] = set()
    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            names.add(node.name)
        elif isinstance(node, ast.ClassDef):
            names.update(
                f"{node.name}::{item.name}" for item in node.body
                if isinstance(item, (ast.FunctionDef, ast.AsyncFunctionDef))
            )
    return names


def test_every_purge_names_tests_that_exist():
    unproven = []
    for table, (rule, proofs) in PURGED.items():
        assert rule.strip() and proofs, f"{table}: state the rule and its test"
        for proof in proofs:
            filename, _, name = proof.partition("::")
            path = TEST_DIR / filename
            if not path.is_file() or name not in _defined_tests(path):
                unproven.append(f"{table}: {proof}")
    assert not unproven, f"named tests that do not exist: {unproven}"


def test_every_other_table_says_what_it_holds_or_why_it_stays():
    assert all(text.strip() for text in [*WITH_OWNER.values(), *KEPT.values()])
