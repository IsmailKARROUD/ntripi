"""
test_sqlite_column_affinity.py — the suite's SQLite keeps what the ORM writes.

SQLite stores a value according to the type its column was declared with (the
column's affinity), not the value's own type: a column of numeric affinity turns
any text that reads as a number into a number. The models' UUID columns were
declared `UUID`, which has numeric affinity, so the hex of an id such as
12345678-1234-4123-8123-1234567e8901 was stored as inf and could not be loaded
back. About 1.5 uuid4s in a million do this, enough to fail a CI run now and
then (2026-12-21). conftest now creates them as CHAR(32) (uuid_as_text_on_sqlite);
Postgres, in production, has a real uuid type.

  * two users whose ids read as numbers are stored as text and load back;
  * every column that holds free text keeps text that reads as a number as
    text — SQLite itself answers, on a probe table declared with its type;
  * every column's type is classified here, so a new kind of column (INET,
    ARRAY, a type of its own) fails until somebody checks how SQLite stores it.
"""

import sqlite3
import uuid
from contextlib import closing
from functools import cache

from fastapi.testclient import TestClient
from sqlalchemy import (
    JSON, Boolean, Date, DateTime, Integer, Numeric, String, Time, Uuid,
    func, select, text,
)

from conftest import TestingSessionLocal
import app.models  # noqa: F401 — registers every model on Base.metadata
from app.database import Base
from app.models.user import User

# Hex that reads as a number: digits around one "e" (stored as inf) and only
# digits (1.2345678123441238e+31). Fixed, since a uuid4() is almost never one.
NUMBER_LIKE_IDS = {
    "reads_as_inf": uuid.UUID("12345678-1234-4123-8123-1234567e8901"),
    "reads_as_digits": uuid.UUID("12345678-1234-4123-8123-123456789012"),
}

# Text that can read as a number (an id's hex, a name, a code): only a column of
# text affinity keeps it as text.
FREE_TEXT = (String, Uuid)
# Numbers, and text that never reads as one: ISO dates and times, and JSON, whose
# bare numbers are stored as numbers and come back as numbers.
KEPT_AS_WRITTEN = (Integer, Boolean, Numeric, Date, DateTime, Time, JSON)


@cache
def _keeps_text(declared: str) -> bool:
    """Whether SQLite stores text that reads as a number as text in a column
    declared with this type."""
    with closing(sqlite3.connect(":memory:")) as probe:
        probe.execute(f"CREATE TABLE probe (value {declared})")
        probe.execute("INSERT INTO probe VALUES (?)",
                      (NUMBER_LIKE_IDS["reads_as_inf"].hex,))
        return probe.execute("SELECT typeof(value) FROM probe").fetchone() == ("text",)


class TestIdsThatReadAsNumbers:

    def test_they_are_stored_as_text_and_load_back(self, client: TestClient):
        with TestingSessionLocal() as db:
            db.add_all(
                User(id=user_id, username=name, username_lower=name,
                     email=f"{name}@example.com")
                for name, user_id in NUMBER_LIKE_IDS.items()
            )
            db.commit()

        with TestingSessionLocal() as db:
            for name, user_id in NUMBER_LIKE_IDS.items():
                stored_as = db.scalar(
                    select(func.typeof(User.id)).where(User.username_lower == name)
                )
                assert stored_as == "text", f"{user_id} was stored as {stored_as}"
                loaded = db.get(User, user_id)
                assert (loaded.id, loaded.username) == (user_id, name)


class TestEveryColumn:

    def test_has_a_type_classified_here(self, client: TestClient):
        unclassified = [
            f"{table.name}.{column.name}: {column.type!r}"
            for table in Base.metadata.sorted_tables
            for column in table.columns
            if not isinstance(column.type, FREE_TEXT + KEPT_AS_WRITTEN)
        ]
        assert not unclassified, (
            "A kind of column this file has not seen: check how SQLite stores "
            "its values, then add its type to FREE_TEXT or KEPT_AS_WRITTEN:\n"
            + "\n".join(unclassified)
        )

    def test_that_holds_free_text_keeps_it_as_text(self, client: TestClient):
        turned_into_numbers = []
        with TestingSessionLocal() as db:
            for table in Base.metadata.sorted_tables:
                declared = {
                    name: type_ for _cid, name, type_, *_ in
                    db.execute(text(f'PRAGMA table_info("{table.name}")'))
                }
                turned_into_numbers += [
                    f"{table.name}.{column.name} {declared[column.name]}"
                    for column in table.columns
                    if isinstance(column.type, FREE_TEXT)
                    and not _keeps_text(declared[column.name])
                ]
        assert not turned_into_numbers, (
            "SQLite turns text that reads as a number into a number in these "
            "columns, and such a value then comes back as a float: create them "
            "with a text type on SQLite, as conftest's uuid_as_text_on_sqlite "
            "does for UUID:\n" + "\n".join(turned_into_numbers)
        )
