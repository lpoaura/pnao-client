# Utilisation avec Docker

Le projet fournit un `Dockerfile` multi-stage et un fichier `docker-compose.yml`.
Une image est également publiée automatiquement sur le registre GitHub Container
Registry (GHCR) à chaque push sur `main` et à chaque tag de version.

## Image publiée sur GHCR

L'image est disponible à l'adresse :

```
ghcr.io/lpoaura/pnao-client
```

Les tags suivants sont produits par le workflow CI (`.github/workflows/docker.yml`) :

| Événement déclencheur | Tags générés |
| --- | --- |
| Push sur `main` | `latest` |
| Tag `X.Y.Z` | `X.Y.Z`, `X.Y` et `X` |
| Pull request | aucun tag (build de validation uniquement) |

Pour utiliser la dernière version de `main` :

```bash
docker pull ghcr.io/lpoaura/pnao-client:latest
```

Pour figer une version précise :

```bash
docker pull ghcr.io/lpoaura/pnao-client:1.2.3
```

## Prérequis

- Docker installé.
- Un fichier `.env` à la racine du projet, copié depuis `.env.sample` et renseigné
  (`PNAO_BASE_URL`, `PNAO_USERNAME`, `PNAO_PASSWORD`, `DATABASE_URL`).

## Avec Docker Compose (depuis les sources)

Docker Compose construit l'image localement et démarre une base PostgreSQL/PostGIS
de test (`postgis/postgis`) en parallèle :

```bash
docker compose run --rm pnao upgradedb
```

Puis télécharger et importer les données PNAO :

```bash
docker compose run --rm pnao fetch
```

La base de données est accessible depuis l'hôte sur le port `5432` (variable
`PGHOSTPORT`) et ses données sont persistées dans le volume `pgdata`.

## Avec l'image publiée (sans cloner le dépôt)

Exécuter les migrations de la base de données :

```bash
docker run --rm --env-file .env ghcr.io/lpoaura/pnao-client:latest upgradedb
```

Télécharger et importer les données :

```bash
docker run --rm --env-file .env ghcr.io/lpoaura/pnao-client:latest fetch
```

## Avec une image construite localement

Construire l'image depuis les sources :

```bash
docker build -t pnao-client .
```

Puis exécuter une commande :

```bash
docker run --rm --env-file .env pnao-client upgradedb
docker run --rm --env-file .env pnao-client fetch
```

## Remarques

- L'image exécute l'application avec l'utilisateur non-root `pnao` (uid 1000).
- Le point d'entrée de l'image est la commande `pnao` ; les sous-commandes
  disponibles sont `upgradedb` (migrations Alembic) et `fetch` (téléchargement).
- `DATABASE_URL` doit pointer vers une base PostgreSQL/PostGIS accessible depuis le
  conteneur (pensez au réseau Docker ou à `host.docker.internal` selon votre
  configuration).
