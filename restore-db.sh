#!/bin/sh
set -eu

DUMP_PATH="${1:-backups/student_elect-production-20260413.dump}"
CONTAINER_DUMP_PATH="/tmp/$(basename "$DUMP_PATH")"

if [ ! -f "$DUMP_PATH" ]; then
    echo "Dump file not found: $DUMP_PATH" >&2
    exit 1
fi

if ! docker compose ps db >/dev/null 2>&1; then
    echo "Docker Compose database service is not available." >&2
    exit 1
fi

echo "Restoring dump from $DUMP_PATH into local Docker database..."

docker cp "$DUMP_PATH" student_elect-db-1:"$CONTAINER_DUMP_PATH"

docker compose exec -T db sh -lc '
    export PGPASSWORD="$POSTGRES_PASSWORD"
    pg_restore \
        --clean \
        --if-exists \
        --no-owner \
        --no-privileges \
        -U "$POSTGRES_USER" \
        -d "$POSTGRES_DB" \
        "'"$CONTAINER_DUMP_PATH"'"
    rm -f "'"$CONTAINER_DUMP_PATH"'"
'

echo "Restore completed."
