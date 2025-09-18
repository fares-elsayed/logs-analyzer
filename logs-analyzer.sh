#!/usr/bin/env bash
set -euo pipefail

# simple log analyzer for auth logs (SOC-friendly)
# usage: log-analyzer.sh [--log PATH] [--report PATH] [-h|--help]

usage() {
  cat <<'USG'
log-analyzer.sh - simple auth.log analyzer
Usage:
  log-analyzer.sh [--log PATH] [--report PATH] [-h|--help]

Options:
  --log PATH     Path to auth log (default: /var/log/auth.log)
  --report PATH  Write summary to PATH (optional)
  -h, --help     Show this help
Notes:
  - Script is read-only (won't modify logs).
  - For testing, point --log to a sample file you create.
USG
}

LOG="/var/log/auth.log"
REPORT=""

# parse args (very small parser)
while [[ $# -gt 0 ]]; do
  case "$1" in
    --log)
      LOG="$2"; shift 2 ;;
    --report)
      REPORT="$2"; shift 2 ;;
    -h|--help)
      usage; exit 0 ;;
    *)
      echo "Unknown arg: $1" >&2
      usage; exit 2 ;;
  esac
done

# helper to safely run grep on possibly-missing file
safe_grep() {
  local pattern="$1"; shift
  if [[ -f "$LOG" && -s "$LOG" ]]; then
    grep -E "$pattern" "$LOG" "$@"
  else
    # no file or empty -> no output, exit 0
    return 0
  fi
}

# header
out() {
  echo "$@"
}

report_write() {
  if [[ -n "$REPORT" ]]; then
    echo "$1" >> "$REPORT"
  fi
}

# clear report if requested
if [[ -n "$REPORT" ]]; then
  : > "$REPORT" 2>/dev/null || { echo "Warning: cannot write to report: $REPORT" >&2; REPORT=""; }
fi

out "==== log-analyzer report ===="
report_write "==== log-analyzer report ===="

# 1) count failed attempts (common tokens: Failed, authentication failure)
failed_count=0
if [[ -f "$LOG" ]]; then
  # try common failure keywords; count lines that likely represent failed logins
  failed_count=$(grep -E "Failed|failure|authentication failure|Invalid user|invalid user" "$LOG" 2>/dev/null | wc -l || true)
fi
out "Failed login attempts: $failed_count"
report_write "Failed login attempts: $failed_count"

# 2) top offending IPs (best-effort parsing)
out ""
report_write ""
out "Top offending IPs (by failed attempts):"
report_write "Top offending IPs (by failed attempts):"

if [[ -f "$LOG" ]]; then
  # Extract IPv4 addresses from failed lines, count & sort
  grep -E "Failed|failure|authentication failure|Invalid user|invalid user" "$LOG" 2>/dev/null \
    | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}' \
    | sort | uniq -c | sort -nr | head -n 20 \
    | awk '{printf "%6s %s\n", $1, $2}' \
    | tee >(while read -r line; do report_write "$line"; done)
else
  out "(log file not found or empty: $LOG)"
  report_write "(log file not found or empty)"
fi

# 3) last 10 successful logins (Accepted)
out ""
report_write ""
out "Last 10 successful logins (Accepted):"
report_write "Last 10 successful logins (Accepted):"

if [[ -f "$LOG" ]]; then
  grep -E "Accepted|session opened" "$LOG" 2>/dev/null | tail -n 10 | tee >(while read -r line; do report_write "$line"; done)
else
  out "(no successful-login data: $LOG missing or empty)"
  report_write "(no successful-login data)"
fi

out ""
report_write ""
out "Report generated at: $(date --iso-8601=seconds 2>/dev/null || date)"
report_write "Report generated at: $(date --iso-8601=seconds 2>/dev/null || date)"

out "==== end ===="
report_write "==== end ===="
