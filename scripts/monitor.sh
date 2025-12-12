#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

THRESHOLD_MEM_PERCENT=40.0
THRESHOLD_CPU_PERCENT=80.0

alert() {
  /bin/bash "$(dirname "$0")/alert.sh" "$@"
}

log "=== Monitor run start ==="

CURRENT_SOCKETS=$(mktemp)
ss -tulnp > "$CURRENT_SOCKETS"
if [ -f "${BASE_DIR}/sockets.snapshot" ]; then
  NEW_SOCKETS=$(comm -13 <(sort "${BASE_DIR}/sockets.snapshot") <(sort "$CURRENT_SOCKETS") || true)
  if [ -n "$NEW_SOCKETS" ]; then
    log "New sockets detected"
    echo "$NEW_SOCKETS" >> "$LOG_FILE"
    alert "new-socket" "$NEW_SOCKETS"
  fi
else
  cp "$CURRENT_SOCKETS" "${BASE_DIR}/sockets.snapshot"
fi
rm -f "$CURRENT_SOCKETS"

HIGH_MEM=$(ps aux --sort=-%mem | awk -v thresh="$THRESHOLD_MEM_PERCENT" 'NR>1 && $4>thresh {print $1,$2,$4,$11}' | head -n 20)
if [ -n "$HIGH_MEM" ]; then
  log "High memory processes detected"
  echo "$HIGH_MEM" >> "$LOG_FILE"
  alert "high-mem" "$HIGH_MEM"
fi

HIGH_CPU=$(ps aux --sort=-%cpu | awk -v thresh="$THRESHOLD_CPU_PERCENT" 'NR>1 && $3>thresh {print $1,$2,$3,$11}' | head -n 20)
if [ -n "$HIGH_CPU" ]; then
  log "High CPU processes detected"
  echo "$HIGH_CPU" >> "$LOG_FILE"
  alert "high-cpu" "$HIGH_CPU"
fi

getent passwd > "${BASE_DIR}/passwd.now"
if [ -f "${BASE_DIR}/passwd.snapshot" ]; then
  DIFF_USERS=$(comm -13 <(cut -d: -f1 "${BASE_DIR}/passwd.snapshot" | sort) <(cut -d: -f1 "${BASE_DIR}/passwd.now" | sort) || true)
  if [ -n "$DIFF_USERS" ]; then
    log "New users found: $DIFF_USERS"
    alert "new-users" "$DIFF_USERS"
  fi
fi
mv "${BASE_DIR}/passwd.now" "${BASE_DIR}/passwd.snapshot" || true

CRON_NOW=$(mktemp)
crontab -l -u root 2>/dev/null || true > "$CRON_NOW"
if [ -f "${BASE_DIR}/crontab.root" ]; then
  if ! cmp -s "$CRON_NOW" "${BASE_DIR}/crontab.root"; then
    log "Root crontab changed"
    alert "crontab-change" "$(cat $CRON_NOW)"
  fi
fi
mv "$CRON_NOW" "${BASE_DIR}/crontab.root" || true

if [ -f "${BASE_DIR}/baseline.sha256" ]; then
  TMPCHK=$(mktemp)
  awk '{print $2}' "${BASE_DIR}/baseline.sha256" | xargs -r sha256sum > "$TMPCHK" || true
  DIFFS=$(comm -23 <(sort "${BASE_DIR}/baseline.sha256") <(sort "$TMPCHK") || true)
  if [ -n "$DIFFS" ]; then
    log "File integrity changed"
    echo "$DIFFS" >> "$LOG_FILE"
    alert "integrity-changed" "$DIFFS"
  fi
  rm -f "$TMPCHK"
fi

SUIDS=$(find / -xdev -perm /4000 -type f -mtime -3 2>/dev/null | head -n 50)
if [ -n "$SUIDS" ]; then
  log "New SUID files found"
  echo "$SUIDS" >> "$LOG_FILE"
  alert "new-suid" "$SUIDS"
fi

if [ -f /var/log/auth.log ]; then
  FAILS=$(grep "Failed password" /var/log/auth.log | tail -n 50)
  if [ -n "$FAILS" ]; then
    COUNT=$(echo "$FAILS" | wc -l)
    if [ "$COUNT" -gt 10 ]; then
      log "Many failed ssh attempts: $COUNT"
      alert "ssh-bruteforce" "count=$COUNT"
    fi
  fi
fi

log "=== Monitor run end ==="
