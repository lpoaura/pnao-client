# syntax=docker/dockerfile:1

FROM python:3.12-slim-bookworm AS builder

ENV PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1 \
    POETRY_NO_INTERACTION=1 \
    POETRY_VIRTUALENVS_IN_PROJECT=1

RUN pip install --no-cache-dir poetry==2.3.2

WORKDIR /build

COPY pyproject.toml poetry.lock ./
RUN poetry install --only main --no-root

COPY README.md ./README.md
COPY pnao_client ./pnao_client
COPY alembic.ini ./alembic.ini
RUN poetry install --only main


FROM python:3.12-slim-bookworm AS runtime

ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PATH="/app/.venv/bin:$PATH"

RUN apt-get update \
    && apt-get install -y --no-install-recommends libpq5 \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd --gid 1000 pnao \
    && useradd --uid 1000 --gid 1000 --shell /bin/sh --create-home pnao

WORKDIR /app

COPY --from=builder --chown=pnao:pnao /build/.venv /app/.venv
COPY --from=builder --chown=pnao:pnao /build/pnao_client /app/pnao_client
COPY --chown=pnao:pnao alembic.ini /app/alembic.ini

USER pnao

ENTRYPOINT ["pnao"]
CMD ["--help"]
