#!/usr/bin/env bash
# Runs on the host before the backup container. A database gets a dump,
# not a copy of live files. Fail loudly so the backup doesn't run on stale dumps.
set -euo pipefail

DUMP_DIR="${DUMP_DIR:?set DUMP_DIR}"
mkdir -p "$DUMP_DIR"

# Example: PostgreSQL in a container named "db".
docker exec db pg_dump -U "${DB_USER:?}" "${DB_NAME:?}" | gzip > "$DUMP_DIR/db.sql.gz.tmp"
mv "$DUMP_DIR/db.sql.gz.tmp" "$DUMP_DIR/db.sql.gz"

# Example: SQLite uses the engine's own backup command.
# sqlite3 /srv/app/data/app.db ".backup '$DUMP_DIR/app.db'"
