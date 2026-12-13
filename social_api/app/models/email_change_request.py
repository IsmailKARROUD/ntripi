"""
models/email_change_request.py — a request to change an account's email address.

The address changes only once both ends agree (email_change_service):
- mode "both": the old address approves and the new address confirms, within
  BOTH_TTL;
- mode "wait": the person can no longer open the old inbox, so after WAIT_PERIOD
  the new address gets its link, while the old address and the app could cancel.

The links are email_tokens rows pointing here (email_tokens.email_change_id) and
go with the request. One open request per account: a new one cancels the last.
The sweep deletes a request 30 days after it completes, is cancelled or expires.
"""

import uuid
from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, String, func
from sqlalchemy.dialects.postgresql import UUID
from sqlalchemy.orm import Mapped, mapped_column

from app.database import Base


class EmailChangeRequest(Base):
    __tablename__ = "email_change_requests"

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

    # Lowercased, like users.email. Never shown in full to the old address.
    new_email: Mapped[str] = mapped_column(String(255), nullable=False)

    # "both" | "wait" — see the module docstring.
    mode: Mapped[str] = mapped_column(String(8), nullable=False)

    # The language of its emails, which may go out days later from the sweep.
    lang: Mapped[str] = mapped_column(String(8), nullable=False)

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), nullable=False
    )

    # "wait" mode: when the new address gets its link. Null in "both" mode.
    available_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    # After this an incomplete request is dead. "wait" mode sets it only once
    # the new address's link has gone out.
    expires_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    old_confirmed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    new_link_sent_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    new_confirmed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    completed_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
    cancelled_at: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )
