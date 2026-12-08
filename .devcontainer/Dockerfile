FROM mcr.microsoft.com/devcontainers/python:3.12-bookworm

# Add the official PostgreSQL APT repository (PGDG): Debian bookworm only ships
# postgresql-client-15, but the db service uses PostgreSQL 19 (docker-compose.yml)
RUN apt-get update && apt-get install -y --no-install-recommends \
    gnupg \
    && install -d /usr/share/postgresql-common/pgdg \
    && curl -fsSL https://www.postgresql.org/media/keys/ACCC4CF8.asc \
        | gpg --dearmor -o /usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg \
    && echo "deb [signed-by=/usr/share/postgresql-common/pgdg/apt.postgresql.org.gpg] http://apt.postgresql.org/pub/repos/apt bookworm-pgdg main" \
        > /etc/apt/sources.list.d/pgdg.list \
    && rm -rf /var/lib/apt/lists/*

# Install system dependencies required by psycopg2 and PostGIS client tools
# postgresql-client-19 comes from the PGDG repo added above; libpq-dev resolves
# to the matching 19.x version from the same repo
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    libpq-dev \
    postgresql-client-19 \
    && rm -rf /var/lib/apt/lists/*

# Install Poetry (pinned to match CI)
RUN pipx install poetry==2.3.2 && pipx ensurepath

# Install pre-commit globally so it is available in postCreateCommand
RUN pip install pre-commit

USER vscode
