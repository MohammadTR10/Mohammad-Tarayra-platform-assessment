#!/bin/bash



set -o pipefail



LOG_FILE="/var/log/healthcheck.log"



run_healthcheck() {

    echo "===== System Healthcheck ====="


    echo "Host: $(hostname)"


    echo "Timestamp: $(date '+%Y-%m-%d %H:%M:%S')"


    UPTIME_VAL=$(uptime -p | sed 's/^up //')

    echo "Uptime: up $UPTIME_VAL"


    LOAD_AVG=$(cat /proc/loadavg | awk '{print $1, $2, $3}')

    echo "Load Average: $LOAD_AVG"


    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/")

    CPU_USED=$(awk -v idle="$CPU_IDLE" 'BEGIN { printf "%.1f", 100 - idle }')

    echo "CPU: ${CPU_USED}% used"


    MEM_TOTAL=$(free -m | awk '/^Mem:/ {print $2}')

    MEM_USED=$(free -m | awk '/^Mem:/ {print $3}')

    MEM_FREE=$(free -m | awk '/^Mem:/ {print $4}')

    echo "Memory: total=${MEM_TOTAL}MB used=${MEM_USED}MB free=${MEM_FREE}MB"


    DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}' | sed 's/%//')

    DISK_STATUS="OK"

    if [ "$DISK_USAGE" -ge 80 ]; then

        DISK_STATUS="WARNING"

    fi

    echo "Disk /: ${DISK_USAGE}% used - $DISK_STATUS"


    echo "Top memory processes:"

    ps -eo pid,comm,%mem --sort=-%mem | head -n 4

}



run_healthcheck | tee -a "$LOG_FILE"



exit 0
