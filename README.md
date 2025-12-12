# 🚀 Server Security Monitoring System

### **Linux Host Intrusion & Anomaly Detection (DevOps Project)**

## 📌 Overview

This project is a **lightweight server security monitoring system** built using Bash scripts.
It provides real-time detection for:

* Unexpected open ports
* Suspicious processes
* Unauthorized logged-in users
* File integrity changes
* SSH brute-force attempts
* Newly created SUID files
* CPU & RAM anomalies
* Malware-like behavior

It also includes:

* **Automatic firewall blocking**
* **Automatic cleanup & quarantine**
* **Full logging system (`/log`)**
* **Systemd Timer / Cron integration**

Designed to be simple, fast, agentless, and perfect for DevOps portfolios or personal server defense.

## 📁 Directory Structure

```
server-sec-monitoring/
│
├── baseline/
│   ├── ports.list
│   ├── processes.list
│   ├── users.list
│   ├── passwd.snapshot
│   └── baseline.sha256
│
├── log/
│   ├── devops_monitor.log
│   ├── processes.snapshot
│   ├── sockets.snapshot
│   ├── users.snapshot
│   └── suspicious_pids.txt
│
├── scripts/
│   ├── helpers.sh
│   ├── monitor.sh
│   ├── check_port.sh
│   ├── check_process.sh
│   ├── check_users.sh
│   ├── firewall_block.sh
│   ├── cleanup.sh
│   └── alert.sh
│
└── crontab.root
```
## ⚙️ Features

### 🔹 **Port Monitoring**

* Detects new LISTEN ports
* Ignores ephemeral UDP ports (Firefox, WebRTC, DNS, etc.)
* Triggers alert + logs anomalies

### 🔹 **Process Monitoring**

* Compares running processes with baseline
* Extracts suspicious PIDs
* Stores snapshots for forensics

### 🔹 **User Activity Monitoring**

* Detects unauthorized or unexpected logins
* Saves login snapshots to `/log/users.snapshot`

### 🔹 **File Integrity Monitoring**

* SHA-256 hashing
* Alerts when protected files change

### 🔹 **SSH Brute Force Detection**

* Reads `/var/log/auth.log`
* Alerts when failed SSH attempts exceed threshold

### 🔹 **Automatic Firewall Blocking**

* Blocks attacker IPs based on malicious PIDs
* Works with:

  * UFW
  * nftables
  * iptables

### 🔹 **Cleanup & Quarantine**

* Kills malicious processes
* Moves executables to `quarantine/`
* Locks infected binaries (chmod 000)

## 🧠 Smart Socket Filtering

To avoid false positives, only LISTEN ports are analyzed:

```
ss -tulnp | grep LISTEN
```

UDP ephemeral ports (e.g., browser traffic) are ignored.

## 🛠️ helpers.sh

```bash
#!/bin/bash
BASE_DIR="/home/m4rz0/portogithub/devops/server-sec-monitoring"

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
```

## 🔍 monitor.sh

Main monitoring script performing:

* Port anomaly detection
* Process anomaly detection
* User activity comparison
* Crontab integrity check
* SHA-256 integrity check
* SUID anomaly detection
* SSH brute force detection
* Webhook-compatible alerting
* Logging everything into `/log/devops_monitor.log`

Lightweight and production-ready.

## 📡 alert.sh

Alert format:

```
[2025-12-12 13:15:06] ALERT: <type> - <payload>
```

Webhook-ready:

```bash
curl -X POST https://example.com/webhook ...
```

## 🔥 firewall_block.sh

* Reads suspicious PIDs
* Extracts associated remote IPs
* Blocks them automatically
* Logs every action
* Supports UFW, nftables, iptables

## 🧹 cleanup.sh

Perform post-intrusion cleanup:

* Kill malicious PIDs
* Quarantine executables
* Remove write permissions
* Clear suspicious PID list

## 🕒 Scheduling Options

### **Systemd Timer (recommended)**

```
sudo systemctl enable devops-monitor.timer
sudo systemctl start devops-monitor.timer
```

### **Cron Alternative**

```
*/5 * * * * bash /scripts/monitor.sh
```
## 📑 Sample Log Output

```
[2025-12-12 13:03:01] === Monitor run start ===
[2025-12-12 13:03:01] High CPU processes detected
[2025-12-12 13:03:01] ALERT: high-cpu - pid=2307
[2025-12-12 13:03:35] === Monitor run end ===
```
## 🎯 Suitable For

* DevOps Engineer Portfolio
* Security Engineer Learning Project
* Personal VPS IDS/IPS
* Linux Forensics Training
* Shell Scripting & Automation Practice

## 🌟 Status: **Stable & Production-Ready**

This system has fully working:

✔ Real-time anomaly detection
✔ Automatic IP blocking
✔ Automatic cleanup
✔ Reliable logging
✔ Clean directory structure
✔ No false positives from UDP
✔ Easily extendable

## 🚀 Future Enhancements

* Web dashboard (Flask / Express)
* Telegram/Discord alert bot
* Kernel rootkit detector
* Machine learning anomaly scoring
* Docker/container monitoring layer
