FROM python:3.6-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        build-essential \
        libjpeg62-turbo-dev \
        libpq-dev \
        postgresql-client \
        zlib1g-dev \
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY entrypoint.sh /entrypoint.sh
COPY seed-data.sh /seed-data.sh
RUN chmod +x /entrypoint.sh \
    && chmod +x /seed-data.sh \
    && mkdir -p /vol/web/static /vol/web/media

COPY . .

ENTRYPOINT ["/entrypoint.sh"]
