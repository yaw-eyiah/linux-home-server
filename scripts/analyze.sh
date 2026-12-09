#!/bin/bash 

log="${1:-/var/log/nginx/access.log}"
top="${2:-5}"

if [ ! -r "$log" ]; then 
     echo "Error: cannot read $log (try running with sudo)"
    exit 1
fi

echo "== Access log report: $log =="
echo "Total requests: $(wc -l  < "$log")"
echo

echo "== Top $top visitors (IP) --"
awk '{print $1}' "$log" | sort | uniq -c | sort -rn | head -n "$top"
echo 

echo "-- Status codes --" 
awk '{print $9}' "$log" | sort | uniq -c | sort -rn 
echo 

echo "-- Top $top requested pages --" 
awk '{print $7}' "$log" | sort | uniq -c | sort -rn  | head -n "$top"

