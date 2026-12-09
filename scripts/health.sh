#!/bin/bash

log="$HOME/health.log"

svc() {
    if systemctl list-unit-files "$1.service" 2> /dev/null | grep -q "^$1.service"; then
        systemctl is-active "$1"
    else
        echo "not-installed"
    fi
}

stamp=$(date '+%Y-%m-%d %H:%M')
disk=$(df / --output=pcent | tail -n 1 | tr -d ' %')
mem=$(free | awk '/Mem:/ {printf "%d", $3/$2*100}')
temp=$(sensors 2>/dev/null | grep -m1 -E 'Package id 0|Core 0' | grep -oE '\+[0-9]+(\.[0-9])?' | head -n 1 | tr -d '+')
[ -z "$temp" ] && temp="n/a"

nginx=$(svc nginx)
tailscale=$(svc tailscaled)
ssh=$(svc ssh)

echo "$stamp | disk ${disk}% | mem ${mem}% | temp ${temp}C | nginx $nginx | tailscale $tailscale | ssh $ssh" >> "$log"
