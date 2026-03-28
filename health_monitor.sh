#!/bin/bash

SERVICE_FILE="services.txt"
LOG_FILE="/var/log/health_monitor.log"

echo "User: $(whoami)"
echo "Host: $(hostname)"

total=0
healthy=0
recovered=0
failed=0

if [[ ! -f "$SERVICE_FILE" ]]; then
    echo "services.txt nahi mila"
    exit 1
fi

if [[ ! -s "$SERVICE_FILE" ]]; then
    echo "services.txt empty hai"
    exit 1
fi

while read -r service
do
    ((total++))
    status=$(systemctl is-active "$service" 2>/dev/null)

    if [[ "$status" == "active" ]]; then
        echo "$service : HEALTHY"
        ((healthy++))
    else
        echo "$service : NOT RUNNING → Restarting..."
        sleep 2

        new_status=$(systemctl is-active "$service" 2>/dev/null)

        if [[ "$new_status" == "active" ]]; then
            echo "$service : RECOVERED"
            ((recovered++))
        else
            echo "$service : FAILED"
            ((failed++))
        fi
    fi

done < "$SERVICE_FILE"

echo "-----------------------------"
echo "SUMMARY"
echo "Total: $total"
echo "Healthy: $healthy"
echo "Recovered: $recovered"
echo "Failed: $failed"
