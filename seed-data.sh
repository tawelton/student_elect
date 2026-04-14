#!/bin/sh
set -eu

SEED_DATA_DIR="${SEED_DATA_DIR:-/seed-data}"
SEED_DUMP_PATH="${SEED_DUMP_PATH:-$SEED_DATA_DIR/database.dump}"
SEED_SQL_PATH="${SEED_SQL_PATH:-$SEED_DATA_DIR/database.sql}"
SEED_MEDIA_DIR="${SEED_MEDIA_DIR:-$SEED_DATA_DIR/media}"
DB_NAME="${POSTGRES_DB:-student_elect}"
DB_USER="${POSTGRES_USER:-student_elect}"
DB_PASSWORD="${POSTGRES_PASSWORD:-student_elect}"
DB_HOST="${POSTGRES_HOST:-db}"
DB_PORT="${POSTGRES_PORT:-5432}"
MEDIA_ROOT="${DJANGO_MEDIA_ROOT:-/vol/web/media}"

export PGPASSWORD="$DB_PASSWORD"

log() {
    echo "[seed-data] $1"
}

db_query() {
    psql \
        -h "$DB_HOST" \
        -p "$DB_PORT" \
        -U "$DB_USER" \
        -d "$DB_NAME" \
        -tAc "$1"
}

has_dump() {
    [ -f "$SEED_DUMP_PATH" ] || [ -f "$SEED_SQL_PATH" ]
}

has_media() {
    [ -d "$SEED_MEDIA_DIR" ]
}

database_is_empty() {
    table_count="$(db_query "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema = 'public';")"
    [ "$table_count" = "0" ]
}

copy_media() {
    if [ ! -d "$SEED_MEDIA_DIR" ]; then
        log "skipped-no-media"
        return
    fi

    mkdir -p "$MEDIA_ROOT"
    cp -R "$SEED_MEDIA_DIR"/. "$MEDIA_ROOT"/
    log "copied-media"
}

restore_dump() {
    if [ -f "$SEED_DUMP_PATH" ]; then
        log "restoring database.dump"
        pg_restore \
            --clean \
            --if-exists \
            --no-owner \
            --no-privileges \
            -h "$DB_HOST" \
            -p "$DB_PORT" \
            -U "$DB_USER" \
            -d "$DB_NAME" \
            "$SEED_DUMP_PATH"
        log "seeded-database"
        return
    fi

    if [ -f "$SEED_SQL_PATH" ]; then
        log "restoring database.sql"
        psql \
            -h "$DB_HOST" \
            -p "$DB_PORT" \
            -U "$DB_USER" \
            -d "$DB_NAME" \
            -f "$SEED_SQL_PATH"
        log "seeded-database"
        return
    fi

    log "skipped-no-dump"
}

if [ ! -d "$SEED_DATA_DIR" ]; then
    log "skipped-no-bundle"
    exit 0
fi

if ! has_dump && ! has_media; then
    log "skipped-no-bundle"
    exit 0
fi

if ! database_is_empty; then
    log "skipped-nonempty-db"
    exit 0
fi

restore_dump
copy_media
