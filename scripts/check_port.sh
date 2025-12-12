cat > /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_port.sh <<'EOF'
#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

BASELINE="${BASE_DIR}/baseline/ports.list"
CURRENT=$(mktemp)
SNAPSHOT="${LOG_DIR}/sockets.snapshot"
PIDLIST="${LOG_DIR}/suspicious_pids.txt"

# Ambil semua port listening
ss -tulnp | awk 'NR>1 {print $1, $5, $7}' | sort > "$CURRENT"

log "=== Port Check ==="

DIFF=$(diff "$BASELINE" "$CURRENT" || true)

if [ -n "$DIFF" ]; then
    log "[WARN] Port anomaly detected"
    echo "$DIFF" >> "$LOG_FILE"

    SUS_PIDS=$(grep LISTEN "$CURRENT" | grep -v -f "$BASELINE" | awk '{print $3}' | cut -d',' -f2 | sort -u)
    if [ -n "$SUS_PIDS" ]; then
        log "Suspicious PIDs: $SUS_PIDS"
        echo "$SUS_PIDS" > "$PIDLIST"
    fi
    mv "$CURRENT" "$SNAPSHOT"
else
    log "[OK] No port anomaly."
    rm -f "$CURRENT"
fi
EOF
chmod +x /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_port.sh
