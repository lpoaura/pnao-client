
# Changelog
All notable changes to this project will be documented in this file.

## [0.3.0] - 2026-12-08

### Added
- Commande CLI `pnao upgradedb` pour appliquer les migrations Alembic embarquées
- Colonne `code_aire` (unique, indexée) et colonne `updated_at` sur la table `raw_data`
- Workflow Biodiv'Sports : scripts SQL et shell de peuplement des zones sensibles depuis PNAO
- Dockerfile, docker-compose et environnement Dev Container (VS Code)
- Workflow CI GitHub Actions pour build et push de l'image Docker
- Timeout HTTP (5s connexion / 30s lecture) et limite de taille de réponse (100 Mio)
- Validation de la structure des exports PNAO avant insertion en base
- Méthode `close()` sur le client API pour effacer les secrets de la mémoire
- Linter SQL `sqruff` et configuration `pre-commit`
- Tests : `test_alembic.py`, `test_config.py`, couverture étendue de `test_cli.py`
- Documentation Docker (`docs/source/docker.md`)
- Licence AGPL v3

### Changed
- Remplacement de `psycopg2-binary` par `psycopg` v3
- Insertion en base par upsert (`INSERT ... ON CONFLICT`) au lieu d'insert simple
- Dossier `alembic/` déplacé dans `pnao_client/migrations/` pour embarquement dans le package
- Montées de versions : requests 2.34, SQLAlchemy 2.1, Alembic 1.20, pytest 9, Sphinx 7.4

## [0.2.0] - Update dependencies et code review
- Update code dependencies
- Migrate from black/isort/flake8 to ruff
- Improve documentation
- Add GH workflows
- Add unit tests

## [0.1.0] - Initial release
- Client API avec refresh token
- CLI argparse
- PostgreSQL JSONB + index GIN
- Alembic
- Sphinx + GitHub Pages
