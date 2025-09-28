#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025
set -euo pipefail

# system health collection script
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
LOG_DIR="${BASE_DIR}/logs/health"
REPORT_DIR="${BASE_DIR}/reports/health_reports"
mkdir -p "$LOG_DIR" "$REPORT_DIR"

TS=$(date +"%Y-%m-%d_%H-%M-%S")
OUT_FILE="$LOG_DIR/system_health_${TS}.log"

{
  echo "=== System Health Report: $TS ==="
  echo "Hostname: $(hostname)"
  echo "Uptime: $(uptime -p)"
  echo ""
  echo "--- Disk Usage ---"
  df -h
  echo ""
  echo "--- Memory ---"
  free -h
  echo ""
  echo "--- Top (5) by CPU ---"
  top -b -n 1 | head -n 25
  echo ""
  if command -v docker >/dev/null 2>&1; then
    echo "--- Docker Info ---"
    docker ps --format "table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}"
    echo ""
  fi
  echo "--- Network (ifconfig/ip) ---"
  if command -v ip >/dev/null 2>&1; then
    ip -4 addr show || true
  else
    ifconfig || true
  fi
  echo ""
} > "$OUT_FILE" 2>&1

# Keep a short copy in reports for easy reading
cp "$OUT_FILE" "${REPORT_DIR}/latest_system_health.log" || true

# Optional: remove very old health logs (30 days)
find "$LOG_DIR" -type f -mtime +30 -name "system_health_*.log" -delete || true