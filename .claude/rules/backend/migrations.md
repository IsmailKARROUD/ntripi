---
paths:
  - "social_api/alembic/**"
  - "social_api/app/models/**"
---

# Backend — models and migrations

One of the project's rule files; the root `CLAUDE.md` lists them all. Claude Code loads this one by itself when it reads, writes or edits a file matching `paths` above.

## Architectural Patterns

### Database Invariants

- **Every FK column needs an explicit index** (`index=True`, or an entry in `__table_args__`). PostgreSQL creates one for the *referenced* key, never for the referencing column: without it the join seq-scans, and a DELETE on the parent locks the child table and scans it whole — which is what a CASCADE to `users.id` does on every account deletion. A column that is the **trailing** half of a composite PK is not covered either: `saved_itineraries` and `itinerary_allowed_users` are keyed `(itinerary_id, user_id)`, so `WHERE user_id = ?` cannot use the PK index. `ix_itinerary_editors_user` is the precedent. The eight remaining unindexed FKs are all `SET NULL` admin/audit columns with no hot read and no cascade scan — deliberately left alone.

## Alembic Migration Rules (CRITICAL)

- **Never hand-write a revision ID** — always generate one with `venv/bin/alembic revision -m "description"` (or `--autogenerate` if a DB is reachable). Hand-written placeholder IDs (e.g. `a1b2c3d4e5f6`) silently collide with existing migrations, fork the chain, and crash Railway on `alembic upgrade head`.
- **Always verify a single head before committing** — run `venv/bin/alembic heads` from `social_api/`. If it lists more than one `(head)`, stop and fix the branch (create a merge migration or remove a duplicate stub) before adding a new migration.
- **Never keep two files with the same revision ID** — if a stub (`*_stub_*.py`) and the original file both exist for the same revision, delete the stub; the original is authoritative.
- **`down_revision` must point to the current single head** — read `venv/bin/alembic heads` to get the exact revision string; do not guess from file names or dates.
- **Adding an index to a populated table needs `CREATE INDEX CONCURRENTLY`** — a plain `CREATE INDEX` holds a write lock for the length of the build, and migrations run at deploy on Railway. It cannot execute inside a transaction, so it is not a flag flip: wrap it in `with op.get_context().autocommit_block():` and pass `postgresql_concurrently=True`. Guard the block on `op.get_context().dialect.name == "postgresql"` and keep a plain branch for anything else. The trade-off is that autocommit forfeits the migration's atomicity — a failed concurrent build leaves an `INVALID` index to drop by hand (`SELECT * FROM pg_index WHERE NOT indisvalid`). `a681984a1a04` is the reference implementation.

## What NOT To Do

- Do NOT add a table without stating its retention in `test_retention_coverage.py` — purged after a period (naming the test that proves it), deleted with its owner (an ON DELETE CASCADE path to `users`), or kept for a stated reason; the test fails until you do, and the privacy policy's §10 must say the same
