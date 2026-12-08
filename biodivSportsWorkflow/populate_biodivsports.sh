#!/usr/bin/env bash
#
# populate_biodivsports.sh — Peupler sensitivity_sensitivearea depuis les données PNAO
#
# Usage :
#   ./populate_biodivsports.sh [--dry-run] [--dburl <url>]
#
# Exemples :
#   ./populate_biodivsports.sh
#   ./populate_biodivsports.sh --dry-run
#   ./populate_biodivsports.sh --dburl "postgresql://user:pass@localhost:5432/biodivsports"
#
# Variables d'environnement :
#   DATABASE_URL  — URL de connexion PostgreSQL (utilisée si --dburl absent)

set -euo pipefail

DRY_RUN=false
DB_URL="${DATABASE_URL:-}"

usage() {
    sed -n '2,15p' "$0" | sed 's/^# \{0,1\}//'
    exit "${1:-0}"
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run)  DRY_RUN=true; shift ;;
        --dburl)    DB_URL="$2"; shift 2 ;;
        -h|--help)  usage 0 ;;
        *)          echo "Option inconnue : $1" >&2; usage 1 ;;
    esac
done

if [[ -z "$DB_URL" ]]; then
    echo "Erreur : aucune URL de base de données fournie." >&2
    echo "Définissez DATABASE_URL ou passez --dburl <url>." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SQL_FILE="${SCRIPT_DIR}/populate_sensitive_areas_from_pnao.sql"

if [[ ! -f "$SQL_FILE" ]]; then
    echo "Erreur : fichier SQL introuvable : $SQL_FILE" >&2
    exit 1
fi

if [[ "$DRY_RUN" == true ]]; then
    echo "=== Mode dry-run : la fonction sera créée mais pas exécutée ==="
    psql "$DB_URL" -v ON_ERROR_STOP=1 -f "$SQL_FILE"
    echo "Dry-run terminé. Aucune donnée modifiée."
else
    echo "=== Création de la fonction ==="
    psql "$DB_URL" -v ON_ERROR_STOP=1 -f "$SQL_FILE"
    echo "=== Exécution de populate_sensitive_areas_from_pnao() ==="
    psql "$DB_URL" -v ON_ERROR_STOP=1 -c "SELECT populate_sensitive_areas_from_pnao();"
    echo "Terminé."
fi
