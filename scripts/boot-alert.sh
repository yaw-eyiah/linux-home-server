#!/bin/bash
# boot-alert.sh - sends a Telegram message when the server has restarted.

[ -f /home/yaw/.alert.conf ] && source /home/yaw/.alert.conf
if [ -z "$BOT_TOKEN" ] || [ -z "$CHAT_ID" ]; then
    exit 0
fi

log="/home/yaw/health.log"
booted=$(uptime -s | cut -c1-16)
last=$(awk -F' [|] ' -v b="$booted" '$1 < b {last=$1} END {print last}' "$log" 2> /dev/null)

msg="Server restarted at $booted."
if [ -n "$last" ]; then
    mins=$(( ($(date -d "$booted" +%s) - $(date -d "$last" +%s)) / 60 ))
    msg="$msg Last reading before that: $last, so it was off for about $((mins / 60))h $((mins % 60))m."
fi

for i in $(seq 1 10); do
    if curl -sf -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" -d chat_id="$CHAT_ID" --data-urlencode text="$msg" > /dev/null; then
        exit 0
    fi
    sleep 60
done
exit 1
