cat > /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_users.sh <<'EOF'
#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

BASELINE="${BASE_DIR}/baseline/users.list"
CURRENT=$(mktemp)
USERS_SNAPSHOT="${LOG_DIR}/users.snapshot"

who | awk '{print $1, $5}' | sort > "$CURRENT"

log "=== User Check ==="

DIFF=$(diff "$BASELINE" "$CURRENT" || true)

if [ -n "$DIFF" ]; then
    log "[WARN] Unauthorized user detected"
    echo "$DIFF" >> "$LOG_FILE"
else
    log "[OK] No unauthorized user."
fi

mv "$CURRENT" "$USERS_SNAPSHOT"
EOF
chmod +x /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_users.sh
