#!/bin/bash

# System Health Monitoring Script

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
LOG_DIR="$PROJECT_DIR/logs"
LOG_FILE="$LOG_DIR/system_health.log"

# Alert thresholds
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

mkdir -p "$LOG_DIR"

# Calculate CPU usage
read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
IDLE1=$((idle + iowait))
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))

sleep 1

read cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
IDLE2=$((idle + iowait))
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))

CPU_USAGE=$(awk -v idle1="$IDLE1" -v idle2="$IDLE2" \
-v total1="$TOTAL1" -v total2="$TOTAL2" \
'BEGIN {
    total=total2-total1
    if (total > 0)
        printf "%.2f", (1-(idle2-idle1)/total)*100
    else
        print "0.00"
}')

# Memory usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.2f", ($3/$2)*100}')

# Disk usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# Running process count
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

# Report
{
    echo "======================================"
    echo "SYSTEM HEALTH REPORT"
    echo "Date: $(date)"
    echo "======================================"

    echo "CPU Usage: ${CPU_USAGE}%"
    echo "Memory Usage: ${MEMORY_USAGE}%"
    echo "Disk Usage: ${DISK_USAGE}%"
    echo "Running Processes: ${PROCESS_COUNT}"

    echo "--------------------------------------"

    ALERT=0

    if awk -v usage="$CPU_USAGE" -v limit="$CPU_THRESHOLD" 'BEGIN {exit !(usage > limit)}'; then
        echo "[ALERT] High CPU usage!"
        ALERT=1
    fi

    if awk -v usage="$MEMORY_USAGE" -v limit="$MEMORY_THRESHOLD" 'BEGIN {exit !(usage > limit)}'; then
        echo "[ALERT] High Memory usage!"
        ALERT=1
    fi

    if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
        echo "[ALERT] High Disk usage!"
        ALERT=1
    fi

    if [ "$PROCESS_COUNT" -gt "$PROCESS_THRESHOLD" ]; then
        echo "[ALERT] High Process count!"
        ALERT=1
    fi

    if [ "$ALERT" -eq 0 ]; then
        echo "[OK] System health is normal."
    fi

    echo "======================================"
    echo
} | tee -a "$LOG_FILE"
