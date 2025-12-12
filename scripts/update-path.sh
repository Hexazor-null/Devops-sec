#!/bin/bash

LOG="/home/m4rz0/portogithub/devops/server-sec-monitoring/log/devops_monitor.log"

echo "[${date}] === Monitor run start ===" >> "$LOG"

bash /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_port.sh
bash /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_process.sh
bash /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/check_users.sh
bash /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/firewall_block.sh
bash /home/m4rz0/portogithub/devops/server-sec-monitoring/scripts/cleanup.sh

echo "[${date}] === Monitor run end ===" >> "$LOG"
