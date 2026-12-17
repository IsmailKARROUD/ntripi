"""dob correction requests

Revision ID: c69ed48493ec
Revises: e7603efc783c
Create Date: 2026-12-14 12:26:06.354303+00:00

A person asks in the app to correct their date of birth, and a moderator decides
(dob_correction_service). Each request is a row here, kept with the account as
the record of what was declared, and deleted with it. A new table, so its
indexes are built plainly: there is nothing to lock.
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


# revision identifiers, used by Alembic.
revision: str = 'c69ed48493ec'
down_revision: Union[str, None] = 'e7603efc783c'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.create_table(
        "dob_correction_requests",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True,
                  server_default=sa.text("gen_random_uuid()")),
        sa.Column("user_id", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("previous_date", sa.Date(), nullable=False),
        sa.Column("previous_source", sa.String(16), nullable=True),
        sa.Column("requested_date", sa.Date(), nullable=False),
        sa.Column("under_minimum_age", sa.Boolean(), nullable=False),
        sa.Column("status", sa.String(16), nullable=False),
        sa.Column("lang", sa.String(8), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True),
                  server_default=sa.text("now()"), nullable=False),
        sa.Column("decided_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("decided_by", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("users.id", ondelete="SET NULL"), nullable=True),
        sa.CheckConstraint(
            "status IN ('pending','approved','declined','cancelled','suspended','restored')",
            name="ck_dob_correction_status",
        ),
    )
    op.create_index("ix_dob_correction_requests_user_id", "dob_correction_requests",
                    ["user_id"])
    op.create_index("ix_dob_correction_requests_decided_by", "dob_correction_requests",
                    ["decided_by"])


def downgrade() -> None:
    op.drop_index("ix_dob_correction_requests_decided_by",
                  table_name="dob_correction_requests")
    op.drop_index("ix_dob_correction_requests_user_id",
                  table_name="dob_correction_requests")
    op.drop_table("dob_correction_requests")
