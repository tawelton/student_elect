# Docker Deployment

This repository now includes a production-oriented Docker setup for Django, PostgreSQL, Gunicorn, and Nginx.

## First run

1. Copy `.env.example` to `.env`.
2. Replace `DJANGO_SECRET_KEY` and the PostgreSQL credentials with real values.
3. Set `DJANGO_ALLOWED_HOSTS` to the hostnames you will serve.
4. Optionally place a first-boot seed bundle in `seed-data/`.

## Start the stack

```sh
docker compose up --build -d
```

The app will be available on `http://localhost:8000` by default.

## What happens on startup

- Waits for PostgreSQL to accept connections
- Looks for an optional first-boot seed bundle in `seed-data/`
- Restores `database.dump` or `database.sql` only when the database is still empty
- Copies `seed-data/media/` into the Docker media volume when present
- Runs `python manage.py migrate`
- Runs `python manage.py collectstatic --noinput`
- Starts Gunicorn behind Nginx

## First-boot seed bundle

The `web` container mounts `./seed-data` at runtime and checks it during startup.
If the folder is empty, startup continues normally.
If the database already contains tables, the seed step is skipped so restarts do not re-import data.

Expected layout:

```text
seed-data/
  database.dump
  media/
    candidates/
      IMG_7144.png
      ...
```

You can also provide `database.sql` instead of `database.dump`.

Typical usage:

1. Place the dump in `seed-data/database.dump`.
2. Copy uploaded files into `seed-data/media/`.
3. Start the stack against fresh Docker volumes.

## Useful commands

```sh
docker compose logs -f
docker compose down
docker compose exec web python manage.py createsuperuser
./restore-db.sh
```

To build and push an `amd64` image to the registry:

```sh
./push
./push 2026-04-13
```

The script defaults to `registry.tannerwelton.com/student_elect` and uses `docker buildx` with `linux/amd64`.

To restore a specific PostgreSQL custom-format dump into the local Docker database:

```sh
./restore-db.sh backups/student_elect-production-20260413.dump
```

This restore remains useful when you want to import production-derived data into an already-running stack instead of using the first-boot seed flow.

## Persistent data

- PostgreSQL data is stored in the `postgres_data` Docker volume.
- Uploaded media is stored in the `media_data` Docker volume.
- Collected static files are stored in the `static_data` Docker volume.
