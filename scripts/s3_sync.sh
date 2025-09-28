#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025
set -euo pipefail

# Sync logs/backups to S3
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$BASE_DIR/config/aws.conf" 2>/dev/null || true

S3_BUCKET=${S3_BUCKET:-}
S3_PREFIX=${S3_PREFIX:-backups}
AWS_CLI_PATH=${AWS_CLI_PATH:-aws}
SYNC_SRC="${BASE_DIR}/logs"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")

if [ -z "$S3_BUCKET" ]; then
  echo "[`date --iso-8601=seconds`] ERROR: S3_BUCKET not set in config/aws.conf"
  exit 1
fi

if ! command -v "$AWS_CLI_PATH" >/dev/null 2>&1; then
  echo "[`date --iso-8601=seconds`] ERROR: aws cli not found. Install AWS CLI v2."
  exit 1
fi

echo "[`date --iso-8601=seconds`] Syncing $SYNC_SRC to $S3_BUCKET/$S3_PREFIX at $TIMESTAMP"
"$AWS_CLI_PATH" s3 sync "$SYNC_SRC" "${S3_BUCKET}/${S3_PREFIX}/${TIMESTAMP}/" --storage-class STANDARD || {
  echo "[`date --iso-8601=seconds`] ERROR: aws s3 sync failed" >&2
  exit 1
}
echo "[`date --iso-8601=seconds`] S3 sync completed"
