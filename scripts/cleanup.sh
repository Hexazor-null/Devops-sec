cat > /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/cleanup.sh <<'EOF'
#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

PIDLIST="${LOG_DIR}/suspicious_pids.txt"

log "=== Cleanup Suspicious Activity ==="

if [ ! -f "$PIDLIST" ]; then
    log "[OK] No suspicious PID file."
    exit 0
fi

for PID in $(cat "$PIDLIST"); do
    if ps -p "$PID" > /dev/null 2>&1; then
        EXE=$(readlink -f /proc/$PID/exe 2>/dev/null || true)
        log "[KILL] Killing suspicious PID $PID"
        kill -9 "$PID" 2>/dev/null || true
        if [ -n "$EXE" ] && [ -f "$EXE" ]; then
            log "[CLEAN] Quarantining executable $EXE"
            mkdir -p "${BASE_DIR}/quarantine"
            mv "$EXE" "${BASE_DIR}/quarantine/" 2>/dev/null || true
            chmod 000 "${BASE_DIR}/quarantine/$(basename "$EXE")" 2>/dev/null || true
        fi
    else
        log "[INFO] PID $PID not running"
    fi
done

rm -f "$PIDLIST"
log "[DONE] Cleanup completed."
EOF
chmod +x /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/cleanup.sh
