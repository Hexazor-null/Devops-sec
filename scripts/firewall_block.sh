cat > /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/firewall_block.sh <<'EOF'
#!/bin/bash
set -e
. "$(dirname "$0")/helpers.sh"
ensure_dirs

log "=== Auto Firewall Block ==="
PIDLIST="${LOG_DIR}/suspicious_pids.txt"

if [ ! -f "$PIDLIST" ]; then
    log "[OK] No suspicious PID list, skipping firewall block."
    exit 0
fi

# Ambil IP yang connect ke port mencurigakan (dari PID list)
SUS_IPS=$(ss -tnp | awk -v pfile="$PIDLIST" '
  NR>1 {
    # $0 contains users:(("proc",pid=1234,fd=..))
    if (match($0,/pid=[0-9]+/)) { pid=substr($0,RSTART+4,RLENGTH-4) } else { pid="" }
    ipport=$5
    split(ipport, a, ":"); ip=a[1]
    if (pid!="") { seen[pid]=ip }
  }
  END {
    # print unique ips for pids in pfile
    while ((getline line < pfile) > 0) {
      for (p in seen) {
        if (p==line && seen[p] != "") print seen[p]
      }
    }
  }' | sort -u)

if [ -z "$SUS_IPS" ]; then
    log "[OK] No IP to block."
    exit 0
fi

for IP in $SUS_IPS; do
    log "[BLOCK] Blocking IP: $IP"
    if command -v ufw >/dev/null 2>&1; then
        ufw --force allow 127.0.0.1 >/dev/null 2>&1 || true
        ufw deny from "$IP" >> "$LOG_FILE" 2>&1 || true
    elif command -v nft >/dev/null 2>&1; then
        nft add table inet devopsfilter 2>/dev/null || true
        nft add chain inet devopsfilter input { type filter hook input priority 0\; } 2>/dev/null || true
        nft add rule inet devopsfilter input ip saddr "$IP" drop 2>/dev/null || true
    else
        iptables -I INPUT -s "$IP" -j DROP 2>/dev/null || true
    fi
done
EOF
chmod +x /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/firewall_block.sh
