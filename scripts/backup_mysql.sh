#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025

set -euo pipefail

# Simple MySQL backup script with rotation
# Requires: mysqldump

BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$BASE_DIR/config/db.conf" 2>/dev/null || true

# Fallback if config not sourced: try env vars
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-3306}
DB_USER=${DB_USER:-root}
DB_PASS=${DB_PASS:-}
DB_NAME=${DB_NAME:-}
BACKUP_RETENTION_DAYS=${BACKUP_RETENTION_DAYS:-7}
BACKUP_DIR=${BACKUP_DIR:-"$BASE_DIR/logs/backup"}

TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
mkdir -p "$BACKUP_DIR"

BACKUP_FILE="${BACKUP_DIR}/${DB_NAME}_${TIMESTAMP}.sql.gz"

echo "[`date --iso-8601=seconds`] Starting DB backup: ${BACKUP_FILE}"

# Export MYSQL_PWD to avoid interactive prompt (avoid in shared env)
export MYSQL_PWD="${DB_PASS}"

# Run mysqldump
if command -v mysqldump >/dev/null 2>&1; then
  mysqldump -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" "$DB_NAME" \
    | gzip -c > "$BACKUP_FILE"
  echo "[`date --iso-8601=seconds`] Backup completed: $BACKUP_FILE"
else
  echo "[`date --iso-8601=seconds`] ERROR: mysqldump not found. Install mysql-client." >&2
  exit 1
fi

# Remove old backups
find "$BACKUP_DIR" -type f -mtime +"$BACKUP_RETENTION_DAYS" -name "${DB_NAME}_*.sql.gz" -print -delete || true

# unset MYSQL_PWD
unset MYSQL_PWD
