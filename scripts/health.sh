#!/bin/bash

log="$HOME/health.log"

stamp=$(date '+%Y-%m-%d %H:%M')
disk=$(df / --output=pcent | tail -n 1 | tr -d ' %')
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
temp=$(sensors 2>/dev/null | grep -m1 -E 'Package id 0|Core 0' | grep -oE '\+[0-9]+(\.[0-9])?' | head -n 1 | tr -d '+')
[ -z "$temp" ] && temp="n/a"

nginx=$(systemctl is-active nginx)
tailscale=$(systemctl is-active tailscaled)
ssh=$(systemctl is-active ssh)

echo "$stamp | disk ${disk}% | mem ${mem}% | temp ${temp}C | nginx $nginx | tailscale $tailscale | ssh $ssh" >> "$log"
