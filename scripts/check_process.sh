cat > /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_process.sh <<'EOF'
#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

BASELINE="${BASE_DIR}/baseline/processes.list"
CURRENT=$(mktemp)
SNAPSHOT="${LOG_DIR}/processes.snapshot"
PIDLIST="${LOG_DIR}/suspicious_pids.txt"

ps aux --sort=pid | awk '{print $1, $2, $11}' | sort > "$CURRENT"

log "=== Process Check ==="

DIFF=$(diff "$BASELINE" "$CURRENT" || true)

if [ -n "$DIFF" ]; then
    log "[WARN] Suspicious process found"
    echo "$DIFF" >> "$LOG_FILE"

    SUS_PIDS=$(grep -v -f "$BASELINE" "$CURRENT" | awk '{print $2}' | sort -u)
    echo "$SUS_PIDS" > "$PIDLIST"
    # save snapshot
    mv "$CURRENT" "$SNAPSHOT"
else
    log "[OK] No suspicious process."
    rm -f "$CURRENT"
fi
EOF
chmod +x /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_process.sh
