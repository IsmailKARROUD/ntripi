"""drop waitlist

The homepage's waitlist is gone (decisions.md, 2026-12-13): its form took an
email address or a WhatsApp number with no notice at collection, nothing ever
deleted a row, and the table was empty when the owner removed it — the App
Store listing follows Apple's review, and the button of a store that is not
live now says the app is coming soon there, and asks for nothing.

The form stays live until this release replaces it, so somebody could still
join in between. Rather than drop their contact unseen, the upgrade refuses
while the table holds a row: the deploy stops and the running version stays.
The message gives the count only — an address in a deploy log is a copy
nobody purges.

The downgrade recreates the table and its unique index exactly as
a95274c6b972 created them.

Revision ID: 5fb6421fc58a
Revises: 3b31cf3670bd
Create Date: 2026-12-13 11:03:27.059138+00:00

"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


# revision identifiers, used by Alembic.
revision: str = '5fb6421fc58a'
down_revision: Union[str, None] = '3b31cf3670bd'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    rows = op.get_bind().execute(sa.text("SELECT COUNT(*) FROM waitlist")).scalar_one()
    if rows:
        raise RuntimeError(
            f"Cannot apply migration: the waitlist holds {rows} row(s). Write "
            f"to those people or delete the rows, then retry."
        )
    op.drop_index("ix_waitlist_email", table_name="waitlist")
    op.drop_table("waitlist")


def downgrade() -> None:
    op.create_table(
        "waitlist",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True, server_default=sa.text("gen_random_uuid()")),
        sa.Column("email", sa.String(255), nullable=True),
        sa.Column("whatsapp", sa.String(50), nullable=True),
        sa.Column("platform", sa.String(10), nullable=False, server_default="both"),
        sa.Column("created_at", sa.DateTime(timezone=True), nullable=False, server_default=sa.func.now()),
    )
    op.create_index("ix_waitlist_email", "waitlist", ["email"], unique=True)
