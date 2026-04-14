#!/bin/sh
set -eu

python <<'PY'
import os
import time

import psycopg2

settings = {
    "dbname": os.getenv("POSTGRES_DB", "student_elect"),
    "user": os.getenv("POSTGRES_USER", "student_elect"),
    "password": os.getenv("POSTGRES_PASSWORD", "student_elect"),
    "host": os.getenv("POSTGRES_HOST", "db"),
    "port": os.getenv("POSTGRES_PORT", "5432"),
}

for attempt in range(30):
    try:
        connection = psycopg2.connect(**settings)
        connection.close()
        print("Database connection established.", flush=True)
        break
    except Exception as exc:
        print(
            "Database unavailable (attempt {0}/30): {1}".format(attempt + 1, exc),
            flush=True,
        )
        time.sleep(2)
else:
    raise SystemExit("Database connection failed after multiple attempts.")
PY

/seed-data.sh

python manage.py migrate --noinput
python manage.py collectstatic --noinput

if [ "$#" -eq 0 ]; then
    set -- gunicorn --bind 0.0.0.0:8000 --workers "${GUNICORN_WORKERS:-3}" student_elect.wsgi:application
fi

exec "$@"
