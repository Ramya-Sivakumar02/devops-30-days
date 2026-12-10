#!/usr/bin/env bash
# healthcheck.sh: checks disk usage, a process, and an HTTP endpoint.
# Exits 1 if any check fails (so CI/cron/monitoring can react).

set -uo pipefail

DISK_THRESHOLD="${DISK_THRESHOLD:-80}"
PROCESS_NAME="${PROCESS_NAME:-nginx}"
URL="${URL:-http://localhost}"
FAIL=0

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

# 1. Disk usage on /
usage=$(df -P / | awk 'NR==2 {gsub("%",""); print $5}')
if [ "$usage" -ge "$DISK_THRESHOLD" ]; then
  log "FAIL disk: / is ${usage}% (threshold ${DISK_THRESHOLD}%)"
  FAIL=1
else
  log "OK   disk: / is ${usage}%"
fi

# 2. Process running
if pgrep -x "$PROCESS_NAME" > /dev/null; then
  log "OK   process: $PROCESS_NAME is running"
else
  log "FAIL process: $PROCESS_NAME is not running"
  FAIL=1
fi

# 3. HTTP endpoint
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL") || true
if [ "$code" = "200" ]; then
  log "OK   http: $URL returned $code"
else
  log "FAIL http: $URL returned $code"
  FAIL=1
fi

exit $FAIL
