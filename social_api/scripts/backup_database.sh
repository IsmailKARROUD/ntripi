#!/bin/bash
# Monthly copy of the production database, kept on this Mac, and proved restorable.
#
#   social_api/scripts/backup_database.sh            make a copy and test it
#   social_api/scripts/backup_database.sh --forget   forget the saved database address
#
# What it does, every run:
#   1. reads production's DATABASE_PUBLIC_URL from the macOS Keychain (asks once);
#   2. dumps the database with the pg_dump of the same major version Railway runs;
#   3. restores the dump into a throwaway local Postgres (a Unix socket in /tmp,
#      no TCP port) and checks it: same schema version, same tables, no table
#      emptied, row counts close to production's;
#   4. deletes the throwaway database, keeps the newest $KEEP dumps in
#      ~/ntripi-backups and deletes older ones.
# It only reads from production. Railway's own backups are a separate thing.
#
# Each dump holds every user's personal data: it stays in ~/ntripi-backups
# (owner-only permissions, on a FileVault disk), never in a synced folder.

set -euo pipefail
umask 077

BACKUP_DIR="$HOME/ntripi-backups"
KEEP=3
KC_SERVICE="ntripi-railway-database"
KC_ACCOUNT="DATABASE_PUBLIC_URL"
SOCKET_PORT=54329

say()  { printf '\n==> %s\n' "$*"; }
fail() { printf '\nFAILED: %s\n' "$*" >&2; exit 1; }

if [[ "${1:-}" == "--forget" ]]; then
  security delete-generic-password -s "$KC_SERVICE" -a "$KC_ACCOUNT" >/dev/null 2>&1 \
    && echo "Forgotten. The next run asks for the address again." \
    || echo "Nothing was saved."
  exit 0
fi

# --- 1. The production address ------------------------------------------------
# NTRIPI_DB_URL overrides the Keychain (for testing the script against another database).
DB_URL="${NTRIPI_DB_URL:-}"
if [[ -z "$DB_URL" ]]; then
  DB_URL="$(security find-generic-password -s "$KC_SERVICE" -a "$KC_ACCOUNT" -w 2>/dev/null || true)"
fi
if [[ -z "$DB_URL" ]]; then
  echo "Railway dashboard → Postgres → Variables → copy DATABASE_PUBLIC_URL."
  echo "It is saved in your macOS Keychain, so this is asked only once."
  echo "Paste it twice when asked (nothing shows while you paste):"
  security add-generic-password -U -s "$KC_SERVICE" -a "$KC_ACCOUNT" -w
  DB_URL="$(security find-generic-password -s "$KC_SERVICE" -a "$KC_ACCOUNT" -w)"
fi

# --- 2. Matching tools ----------------------------------------------------------
BREW_PREFIX="$(brew --prefix 2>/dev/null || echo /usr/local)"
ANY_PSQL="$(command -v psql || ls -1d "$BREW_PREFIX"/opt/postgresql@*/bin/psql 2>/dev/null | tail -n 1 || true)"
[[ -n "$ANY_PSQL" ]] || fail "psql not found. Run: brew install postgresql@18"

say "Connecting to production"
VERSION_NUM="$("$ANY_PSQL" "$DB_URL" -X -Atc "SHOW server_version_num" 2>/dev/null)" \
  || fail "could not reach the database. If Railway's password changed, run: $0 --forget — then run this again."
MAJOR="${VERSION_NUM:0:2}"
PG="$BREW_PREFIX/opt/postgresql@$MAJOR/bin"
[[ -x "$PG/pg_dump" ]] || fail "production runs Postgres $MAJOR. Run: brew install postgresql@$MAJOR — then run this again."
echo "Production runs Postgres $MAJOR; using $PG"

# --- 3. The dump -----------------------------------------------------------------
mkdir -p "$BACKUP_DIR"
chmod 700 "$BACKUP_DIR"
DUMP="$BACKUP_DIR/ntripi-$(date +%Y-%m-%d-%H%M).dump"

say "Copying the database to $DUMP"
"$PG/pg_dump" --format=custom --no-owner --no-acl --file "$DUMP" "$DB_URL" \
  || { rm -f "$DUMP"; fail "pg_dump stopped with an error (above). No copy was kept."; }
"$PG/pg_restore" --list "$DUMP" >/dev/null || fail "the copy cannot be read back."
echo "Size: $(du -h "$DUMP" | cut -f1)"

# One count per table, in one query; the same on both sides.
COUNTS_SQL="SELECT c.relname || '|' || (xpath('/row/n/text()', query_to_xml(format('SELECT count(*) AS n FROM %I.%I', n.nspname, c.relname), false, true, '')))[1]::text
FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
WHERE n.nspname = 'public' AND c.relkind = 'r' ORDER BY 1"
SCHEMA_SQL="SELECT version_num FROM alembic_version"

# Counted right after the dump: the closest moment to the copy we can get.
PROD_COUNTS="$("$PG/psql" "$DB_URL" -X -At -c "$COUNTS_SQL")"
PROD_SCHEMA="$("$PG/psql" "$DB_URL" -X -At -c "$SCHEMA_SQL")"

# --- 4. The restore into a throwaway database -----------------------------------
WORK="$(mktemp -d /tmp/ntripi-restore.XXXXXX)"
STARTED=0
cleanup() {
  if [[ "$STARTED" == 1 ]]; then
    "$PG/pg_ctl" -D "$WORK/data" -m fast stop >/dev/null 2>&1 || true
  fi
  rm -rf "$WORK"
}
trap cleanup EXIT

say "Restoring the copy into a throwaway database"
"$PG/initdb" -D "$WORK/data" -U postgres --auth=trust >/dev/null
# No TCP at all: only a socket inside $WORK, so nothing else on this Mac is touched.
"$PG/pg_ctl" -D "$WORK/data" -l "$WORK/server.log" -w \
  -o "-c listen_addresses='' -k $WORK -p $SOCKET_PORT" start >/dev/null
STARTED=1
LOCAL=(-h "$WORK" -p "$SOCKET_PORT" -U postgres)
"$PG/createdb" "${LOCAL[@]}" ntripi_restore
"$PG/pg_restore" "${LOCAL[@]}" -d ntripi_restore --no-owner --no-acl \
  --exit-on-error --single-transaction "$DUMP" \
  || fail "the copy did not restore cleanly (error above). Keep $DUMP and send me the error."

COPY_COUNTS="$("$PG/psql" "${LOCAL[@]}" -d ntripi_restore -X -At -c "$COUNTS_SQL")"
COPY_SCHEMA="$("$PG/psql" "${LOCAL[@]}" -d ntripi_restore -X -At -c "$SCHEMA_SQL")"
NEWEST_USER="$("$PG/psql" "${LOCAL[@]}" -d ntripi_restore -X -At -c "SELECT max(created_at) FROM users" 2>/dev/null || echo "?")"

# --- 5. The checks ----------------------------------------------------------------
say "Checking the copy against production"
PROBLEMS=0

if [[ "$COPY_SCHEMA" == "$PROD_SCHEMA" ]]; then
  echo "OK    schema version $COPY_SCHEMA on both"
else
  echo "FAIL  schema version: production $PROD_SCHEMA, copy $COPY_SCHEMA"
  PROBLEMS=1
fi

# A table missing on either side, or emptied in the copy, fails. A small gap in
# a count is the site still running while the copy was made: reported, not failed.
COMPARE="$(awk -F'|' '
  NR == FNR { prod[$1] = $2; next }
  { copy[$1] = $2 }
  END {
    fails = 0; tables = 0; gaps = ""
    for (t in prod) {
      tables++
      if (!(t in copy)) { print "FAIL  table " t " is missing from the copy"; fails++; continue }
      p = prod[t] + 0; c = copy[t] + 0
      if (p > 0 && c == 0) { print "FAIL  table " t " is empty in the copy (production has " p ")"; fails++; continue }
      if (p != c) gaps = gaps "\n      " t ": production " p ", copy " c
    }
    for (t in copy) if (!(t in prod)) { print "FAIL  table " t " exists only in the copy"; fails++ }
    if (fails == 0) print "OK    all " tables " tables present, none emptied"
    if (gaps != "") print "NOTE  counts that moved while the copy was made (normal on a live site):" gaps
    print "#FAILS " fails
  }' <(printf '%s\n' "$PROD_COUNTS") <(printf '%s\n' "$COPY_COUNTS"))"
printf '%s\n' "$COMPARE" | grep -v '^#FAILS'
[[ "$(printf '%s\n' "$COMPARE" | awk '/^#FAILS/ {print $2}')" == "0" ]] || PROBLEMS=1

printf '%s\n' "$COPY_COUNTS" | awk -F'|' '$1 == "users" || $1 == "itineraries" || $1 == "stops" {
  printf "      %s: %s\n", $1, $2 }'
echo "      newest account in the copy: $NEWEST_USER"

[[ "$PROBLEMS" == 0 ]] || fail "the copy does not match production (see FAIL lines). $DUMP is kept; send me the output."

# --- 6. Keep the newest $KEEP copies -------------------------------------------
say "Keeping the newest $KEEP copies in $BACKUP_DIR"
ls -1t "$BACKUP_DIR"/ntripi-*.dump | tail -n +"$((KEEP + 1))" | while IFS= read -r old; do
  rm -f "$old" && echo "Deleted $(basename "$old")"
done
ls -1t "$BACKUP_DIR"/ntripi-*.dump | sed 's/^/      /'

printf '\nPASSED — the copy is complete and restores cleanly.\n'
