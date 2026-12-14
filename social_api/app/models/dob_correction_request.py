"""
models/dob_correction_request.py — a request to correct an account's date of birth.

The person asks in the app; a moderator decides at /admin/dob-corrections
(dob_correction_service). No proof of age is ever asked: a moderator approves an
obvious typo and declines when unsure, and the declared date then stays.

A date under the minimum age is accepted, marked (under_minimum_age), and can
never be approved: the moderator suspends the account instead, and the sweep
deletes it 30 days later unless it was restored or an appeal is waiting.

Status: pending → approved | declined | cancelled (by the person, or replaced by
a newer request) | suspended (under the minimum age) → restored (the account
was reactivated, by an unban or an appeal: admin_service.reactivate_account).
One pending request per account.
Kept with the account as the record of what was declared, and deleted with it.
"""

import uuid
from datetime import date, datetime

from sqlalchemy import Boolean, CheckConstraint, Date, DateTime, ForeignKey, String, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base

PENDING = "pending"
APPROVED = "approved"
DECLINED = "declined"
CANCELLED = "cancelled"
SUSPENDED = "suspended"
RESTORED = "restored"
STATUSES = (PENDING, APPROVED, DECLINED, CANCELLED, SUSPENDED, RESTORED)

_STATUSES_SQL = ",".join(f"'{status}'" for status in STATUSES)


class DobCorrectionRequest(Base):
    __tablename__ = "dob_correction_requests"

    __table_args__ = (
        CheckConstraint(
            f"status IN ({_STATUSES_SQL})",
            name="ck_dob_correction_status",
        ),
    )

    id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        primary_key=True,
        default=uuid.uuid4,
        server_default=func.gen_random_uuid(),
    )

    user_id: Mapped[uuid.UUID] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="CASCADE"),
        nullable=False,
        index=True,
    )

    # The account's date and its source when the request was made: the record of
    # what stood before, whatever is decided.
    previous_date: Mapped[date] = mapped_column(Date, nullable=False)
    previous_source: Mapped[str | None] = mapped_column(String(16), nullable=True)

    requested_date: Mapped[date] = mapped_column(Date, nullable=False)

    # Under the minimum age on the day it was asked — the queue's marker. The
    # decision checks the age again on its own day.
    under_minimum_age: Mapped[bool] = mapped_column(Boolean, nullable=False)

    status: Mapped[str] = mapped_column(String(16), nullable=False, default=PENDING)

    # The language of the emails a decision sends, possibly days later.
    lang: Mapped[str] = mapped_column(String(8), nullable=False)

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    decided_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    # The moderator who decided. SET NULL: the decision outlives their account.
    decided_by: Mapped[uuid.UUID | None] = mapped_column(
        UUID(as_uuid=True),
        ForeignKey("users.id", ondelete="SET NULL"),
        nullable=True,
        index=True,
    )
