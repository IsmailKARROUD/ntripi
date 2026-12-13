"""email change requests

Revision ID: b1f903310c4b
Revises: 5fb6421fc58a
Create Date: 2026-12-13 15:22:43.738537+00:00

A person changes their email address in the app (email_change_service): the
request is a row here, and each link it emails is an email_tokens row pointing
at it through the new email_tokens.email_change_id.

The index on that column is built CONCURRENTLY: email_tokens holds rows, and a
plain CREATE INDEX would block its writes (every password reset and deletion
link) for the length of the build. It cannot run inside a transaction, hence the
autocommit block and the non-Postgres branch (a681984a1a04 is the reference).
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa
from sqlalchemy.dialects import postgresql


# revision identifiers, used by Alembic.
revision: str = 'b1f903310c4b'
down_revision: Union[str, None] = '5fb6421fc58a'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None

_INDEX = "ix_email_tokens_email_change_id"


def _is_postgres() -> bool:
    return op.get_context().dialect.name == "postgresql"


def upgrade() -> None:
    op.create_table(
        "email_change_requests",
        sa.Column("id", postgresql.UUID(as_uuid=True), primary_key=True,
                  server_default=sa.text("gen_random_uuid()")),
        sa.Column("user_id", postgresql.UUID(as_uuid=True),
                  sa.ForeignKey("users.id", ondelete="CASCADE"), nullable=False),
        sa.Column("new_email", sa.String(255), nullable=False),
        sa.Column("mode", sa.String(8), nullable=False),
        sa.Column("lang", sa.String(8), nullable=False),
        sa.Column("created_at", sa.DateTime(timezone=True),
                  server_default=sa.text("now()"), nullable=False),
        sa.Column("available_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("expires_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("old_confirmed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("new_link_sent_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("new_confirmed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("completed_at", sa.DateTime(timezone=True), nullable=True),
        sa.Column("cancelled_at", sa.DateTime(timezone=True), nullable=True),
    )
    # A new table: nothing to lock, so the plain build is fine here.
    op.create_index("ix_email_change_requests_user_id", "email_change_requests",
                    ["user_id"])

    # Nullable with no default: the ALTER only touches the catalogue.
    op.add_column("email_tokens", sa.Column(
        "email_change_id", postgresql.UUID(as_uuid=True),
        sa.ForeignKey("email_change_requests.id", ondelete="CASCADE",
                      name="fk_email_tokens_email_change_id"),
        nullable=True,
    ))
    if _is_postgres():
        with op.get_context().autocommit_block():
            op.create_index(_INDEX, "email_tokens", ["email_change_id"],
                            postgresql_concurrently=True)
    else:
        op.create_index(_INDEX, "email_tokens", ["email_change_id"])


def downgrade() -> None:
    if _is_postgres():
        with op.get_context().autocommit_block():
            op.drop_index(_INDEX, table_name="email_tokens",
                          postgresql_concurrently=True)
    else:
        op.drop_index(_INDEX, table_name="email_tokens")
    op.drop_constraint("fk_email_tokens_email_change_id", "email_tokens",
                       type_="foreignkey")
    op.drop_column("email_tokens", "email_change_id")
    op.drop_index("ix_email_change_requests_user_id",
                  table_name="email_change_requests")
    op.drop_table("email_change_requests")
