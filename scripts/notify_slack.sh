#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025
set -euo pipefail

# Simple Slack/Discord webhook notifier
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
source "$BASE_DIR/config/slack.conf" 2>/dev/null || true

WEBHOOK_URL=${WEBHOOK_URL:-}
NOTIFY_CHANNEL=${NOTIFY_CHANNEL:-"#ops"}

if [ -z "$WEBHOOK_URL" ]; then
  echo "[`date --iso-8601=seconds`] No WEBHOOK_URL configured; skipping notify"
  exit 0
fi

TITLE=${1:-"Notification from linux-cron-automation"}
MESSAGE=${2:-"See logs for details."}

payload=$(jq -n --arg ch "$NOTIFY_CHANNEL" --arg t "$TITLE" --arg m "$MESSAGE" \
  '{channel: $ch, text: ($t + " - " + $m)}')

curl -s -X POST -H 'Content-type: application/json' --data "$payload" "$WEBHOOK_URL" >/dev/null 2>&1 || true
echo "[`date --iso-8601=seconds`] Notification sent"
