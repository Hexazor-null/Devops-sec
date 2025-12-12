#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

BASE_FILE="${BASE_DIR}/baseline.sha256"
META="${BASE_DIR}/baseline.meta.json"

log "Building baseline..."

# Snapshot of critical paths (adjustable)
CRITICAL=("/etc" "/usr/bin" "/usr/sbin" "/bin" "/sbin" "/var/www" "/home")

# Generate list of files and sha256 (may take time)
> "${BASE_FILE}"
for p in "${CRITICAL[@]}"; do
  if [ -d "$p" ]; then
    find "$p" -type f -not -path "*/.cache/*" -print0 | xargs -0 sha256sum >> "${BASE_FILE}" || true
  fi
done

# Save metadata: user list, groups, installed pkgs snapshot (simple)
getent passwd > "${BASE_DIR}/passwd.snapshot"
getent group > "${BASE_DIR}/group.snapshot"
ss -tulnp > "${BASE_DIR}/sockets.snapshot"
ps aux --sort=-%mem | head -n 200 > "${BASE_DIR}/process.snapshot"

jq -n --arg date "$(date -Iseconds)" '{"created":$date, "note":"baseline created"}' > "${META}"

log "Baseline built at ${BASE_FILE}. Keep it safe (copy offline)."
