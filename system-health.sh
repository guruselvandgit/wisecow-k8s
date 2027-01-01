#!/bin/bash

# System Health Monitoring Script

CPU_THRESHOLD=80
MEMORY_THRESHOLD=80
DISK_THRESHOLD=80
PROCESS_THRESHOLD=300

LOG_FILE="$HOME/system-health.log"

echo "===== SYSTEM HEALTH REPORT ====="
echo "Date: $(date)"
echo ""

# CPU Usage
read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
TOTAL1=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE1=$((idle + iowait))

sleep 1

read -r cpu user nice system idle iowait irq softirq steal guest guest_nice < /proc/stat
TOTAL2=$((user + nice + system + idle + iowait + irq + softirq + steal))
IDLE2=$((idle + iowait))

CPU_USAGE=$(awk -v t1="$TOTAL1" -v t2="$TOTAL2" \
-v i1="$IDLE1" -v i2="$IDLE2" \
'BEGIN { if (t2-t1 > 0) printf "%.0f", 100*(1-(i2-i1)/(t2-t1)); else print 0 }')

# Memory Usage
MEMORY_USAGE=$(free | awk '/Mem:/ {printf "%.0f", $3/$2*100}')

# Disk Usage
DISK_USAGE=$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')

# Running Processes
PROCESS_COUNT=$(ps -e --no-headers | wc -l)

echo "CPU Usage: $CPU_USAGE%"
echo "Memory Usage: $MEMORY_USAGE%"
echo "Disk Usage: $DISK_USAGE%"
echo "Running Processes: $PROCESS_COUNT"

echo "===== ALERTS ====="

ALERT=0

check_threshold() {
    NAME=$1
    VALUE=$2
    LIMIT=$3

    if [ "$VALUE" -gt "$LIMIT" ]; then
        MESSAGE="ALERT: $NAME exceeded threshold ($VALUE > $LIMIT)"
        echo "$MESSAGE"
        echo "$(date): $MESSAGE" >> "$LOG_FILE"
        ALERT=1
    fi
}

check_threshold "CPU" "$CPU_USAGE" "$CPU_THRESHOLD"
check_threshold "Memory" "$MEMORY_USAGE" "$MEMORY_THRESHOLD"
check_threshold "Disk" "$DISK_USAGE" "$DISK_THRESHOLD"
check_threshold "Process count" "$PROCESS_COUNT" "$PROCESS_THRESHOLD"

if [ "$ALERT" -eq 0 ]; then
    echo "System is healthy. No alerts."
fi

echo ""
echo "Log file: $LOG_FILE"
