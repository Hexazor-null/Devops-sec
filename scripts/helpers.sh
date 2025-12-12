#!/bin/bash
# helpers.sh - utility functions

BASE_DIR="/home/m4rz0/portogithub/devops/server-sec-monitoring"

# all logs go here:
LOG_DIR="$BASE_DIR/log"
LOG_FILE="$LOG_DIR/devops_monitor.log"

BACKUP_DIR="$BASE_DIR/backup"

timestamp() {
  date +"%F %T"
}

log() {
  echo "[$(timestamp)] $*" >> "$LOG_FILE"
}

ensure_dirs() {
  mkdir -p "$LOG_DIR" "$BACKUP_DIR"
  touch "$LOG_FILE"
}
