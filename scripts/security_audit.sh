#!/usr/bin/env bash
# Author: <Nahid Hasan>
# Date: 28.09.2025
set -euo pipefail

# Lightweight security audit script
BASE_DIR="$(cd "$(dirname "$0")/.." && pwd)"
OUT_DIR="${BASE_DIR}/reports/security_reports"
LOG_DIR="${BASE_DIR}/logs/security"
mkdir -p "$OUT_DIR" "$LOG_DIR"

TS=$(date +"%Y-%m-%d_%H-%M-%S")
OUT_FILE="${OUT_DIR}/security_audit_${TS}.txt"

{
  echo "Security audit report - $TS"
  echo "Host: $(hostname)"
  echo "Uptime: $(uptime -p)"
  echo ""
  echo "1) Checking for root login attempts (last 100 auth log lines):"
  if [ -f /var/log/auth.log ]; then
    tail -n 100 /var/log/auth.log || true
  elif [ -f /var/log/secure ]; then
    tail -n 100 /var/log/secure || true
  else
    echo "Auth log not found on this system"
  fi
  echo ""
  echo "2) Checking for world writable files (top 20):"
  find / -xdev -type f -perm -0002 -print 2>/dev/null | head -n 20 || true
  echo ""
  echo "3) Listening network ports:"
  if command -v ss >/dev/null 2>&1; then
    ss -tulpen || true
  else
    netstat -tulpen || true
  fi
  echo ""
  echo "4) Installed updates (last 20 apt/dpkg logs if available):"
  if [ -f /var/log/dpkg.log ]; then
    tail -n 50 /var/log/dpkg.log || true
  else
    echo "dpkg log not present"
  fi
  echo ""
  # Use lynis if available for a deeper scan (optional)
  if command -v lynis >/dev/null 2>&1; then
    echo "Running lynis quick scan..."
    lynis quick >> "$OUT_FILE.lynis" 2>&1 || true
    echo "Lynis results saved to $OUT_FILE.lynis"
  else
    echo "lynis not installed; skipping lynis scan"
  fi
} > "$OUT_FILE" 2>&1

# Copy to logs and keep recent 8 reports
cp "$OUT_FILE" "$LOG_DIR/" || true
find "$OUT_DIR" -type f -mtime +60 -name "security_audit_*.txt" -delete || true
