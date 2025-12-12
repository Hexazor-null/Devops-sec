#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

# Usage: mitigate.sh action params...
# actions: block-ip <IP>, stop-pid <PID>, quarantine <file>, restore <file>
ACTION="$1"
shift

case "$ACTION" in
  block-ip)
    IP="$1"
    log "Blocking IP $IP"
    # try nft first
    if command -v nft >/dev/null 2>&1; then
      nft add table inet devopsfilter 2>/dev/null || true
      nft add chain inet devopsfilter input { type filter hook input priority 0 ; } 2>/dev/null || true
      nft add rule inet devopsfilter input ip saddr "$IP" drop || true
      log "Added nft rule to drop $IP"
    else
      # fallback to iptables
      iptables -I INPUT -s "$IP" -j DROP || true
      log "iptables drop $IP"
    fi
    ;;
  stop-pid)
    PID="$1"
    log "Stopping PID $PID"
    kill -9 "$PID" || true
    log "Stopped $PID"
    ;;
  quarantine)
    FILE="$1"
    mkdir -p "${BACKUP_DIR}/quarantine/${DATE}"
    if [ -f "$FILE" ]; then
      mv "$FILE" "${BACKUP_DIR}/quarantine/${DATE}/"
      log "Quarantined $FILE -> ${BACKUP_DIR}/quarantine/${DATE}/"
      chmod 000 "${BACKUP_DIR}/quarantine/${DATE}/$(basename $FILE)"
    else
      log "File not found: $FILE"
    fi
    ;;
  restore)
    FILE="$1"
    SRC="${BACKUP_DIR}/${FILE}"
    if [ -f "$SRC" ]; then
      cp "$SRC" "$FILE"
      log "Restored $FILE from backup"
    else
      log "Backup not found for $FILE"
    fi
    ;;
  *)
    echo "Usage: $0 {block-ip <IP>|stop-pid <PID>|quarantine <file>|restore <file>}"
    exit 2
    ;;
esac
