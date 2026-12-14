"""users session version

Revision ID: e7603efc783c
Revises: b1f903310c4b
Create Date: 2026-12-13

users.session_version is written into every access token ("sv");
get_current_user refuses a token carrying an older one. Raising it
(user_service.sign_out_everywhere) ends at once every session whose access
token has not expired yet — revoking the refresh tokens alone would leave each
working until its access token runs out.

A NOT NULL column with a constant default: Postgres 11+ stores the default in
the catalogue, so the ALTER touches no row and holds its lock only briefly.
Every existing account starts at 0, which is what tokens without the claim
read as — nobody is signed out by the deploy.
"""
from typing import Sequence, Union

from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision: str = 'e7603efc783c'
down_revision: Union[str, None] = 'b1f903310c4b'
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


def upgrade() -> None:
    op.add_column("users", sa.Column(
        "session_version", sa.Integer(), nullable=False, server_default="0",
    ))


def downgrade() -> None:
    op.drop_column("users", "session_version")
