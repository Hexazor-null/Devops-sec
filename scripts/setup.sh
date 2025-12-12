#!/bin/bash
set -e
# Run as root
. "$(dirname "$0")/helpers.sh"

ensure_dirs

log "Starting setup..."
# Install minimal tools (Debian/Ubuntu)
if command -v apt >/dev/null 2>&1; then
  apt update
  DEBIAN_FRONTEND=noninteractive apt install -y auditd wget curl lsof ssdeep jq git unattended-upgrades
fi

# Create monitoring user (non-login) for some operations
useradd --system --no-create-home --shell /usr/sbin/nologin devopsmon 2>/dev/null || true

# Set file permissions
chown -R root:root "$BASE_DIR"
chmod -R 700 "$BASE_DIR"

log "Setup complete. Run baseline.sh to build baseline."
