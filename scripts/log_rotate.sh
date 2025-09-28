#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025
set -euo pipefail

# Simple log rotation & compression
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="${BASE_DIR}/logs"
RETENTION_DAYS=14

echo "[`date --iso-8601=seconds`] Starting log rotation in $LOG_DIR"

# Compress plain log files bigger than 1MB (but skip previously compressed)
find "$LOG_DIR" -type f -name "*.log" -size +1M -not -name "*.gz" -print0 | while IFS= read -r -d '' file; do
  echo "Compressing $file"
  gzip -9 "$file" || true
done

# Rotate files older than RETENTION_DAYS (delete)
find "$LOG_DIR" -type f -mtime +"$RETENTION_DAYS" -name "*.gz" -print -delete || true

echo "[`date --iso-8601=seconds`] Log rotation done"
