#!/bin/bash

[ -f /home/yaw/.alert.conf ] && source /home/yaw/.alert.conf

log="${1:-/home/yaw/health.log}"
line=$(tail -n 1 "$log")
alerts="/home/yaw/alerts.log"
flag="/home/yaw/.alert_sent"
stamp=$(date '+%Y-%m-%d %H:%M')

notify() {
    echo "$stamp | ALERT: $1" >> "$alerts"
    if [ -z "$(find "$flag" -mmin -60 2>/dev/null)" ]; then
        curl -s -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" -d chat_id="$CHAT_ID" --data-urlencode text="Inspiron alert: $1" > /dev/null
        touch "$flag"
    fi
}

temp=$(echo "$line" | grep -oE 'temp [0-9.]+' | awk '{print $2}')
disk=$(echo "$line" | grep -oE 'disk [0-9]+' | awk '{print $2}')
mem=$(echo "$line" | grep -oE 'mem [0-9]+' | awk '{print $2}')
down=$(echo "$line" | grep -oE '[a-z]+ (inactive|failed)' | paste -sd, - | sed 's/,/, /g')

if [ -n "$down" ]; then
    notify "service problem: $down"
fi

if [ -n "$temp" ] && [ "${temp%.*}" -gt 80 ]; then
    notify "CPU temp ${temp}C"
fi

if [ -n "$disk" ] && [ "$disk" -gt 85 ]; then
    notify "disk at ${disk}%"
fi

if [ -n "$mem" ] && [ "$mem" -gt 90 ]; then
    notify "memory at ${mem}%"
fi
