#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

TYPE="$1"
PAYLOAD="$2"

log "ALERT: $TYPE - $PAYLOAD"

# Optional: send to external webhook (uncomment and set URL)
# curl -s -X POST -H 'Content-Type: application/json' -d "{\"type\":\"$TYPE\",\"payload\":\"$PAYLOAD\"}" https://example.com/webhook || true
