"""validators/date_of_birth.py — the shape check every date of birth an API
takes goes through: sign-up (both paths), the terms gate's backfill and a
correction request (dob_correction_service)."""

from datetime import date

from app.services.age_service import is_plausible


def dob_must_be_plausible(v: date | None) -> date | None:
    # Shape only — a future or impossible date is a malformed request (422).
    # Being under 16 is a real date about a real person and answers 400 from
    # the router, so the client can tell the two apart.
    if v is not None and not is_plausible(v):
        raise ValueError("Date of birth is not a valid date.")
    return v
