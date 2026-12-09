#!/bin/bash

log="/home/yaw/health.log"
out="/var/www/html/health.html"

if [ ! -s "$log" ]; then
    echo "No data in $log yet"
    exit 1
fi

count=$(wc -l < "$log")
latest=$(tail -n 1 "$log")
max_temp=$(grep -oE 'temp [0-9.]+' "$log" | awk '{print $2}' | sort -n | tail -n 1)
max_disk=$(grep -oE 'disk [0-9]+' "$log" | awk '{print $2}' | sort -n | tail -n 1)
max_mem=$(grep -oE 'mem [0-9]+' "$log" | awk '{print $2}' | sort -n | tail -n 1)
problems=$(grep -cE 'inactive|failed' "$log")

{
    echo '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Server health</title></head><body>'
    echo '<h1>Server health</h1>'
    echo "<p>Generated: $(date)</p>"
    echo '<h2>Latest reading</h2>'
    echo "<pre>$latest</pre>"
    echo '<h2>Since monitoring began</h2>'
    echo '<pre>'
    echo "Readings recorded: $count"
    echo "Highest CPU temp:  ${max_temp:-n/a} C"
    echo "Highest disk use:  ${max_disk:-n/a} %"
    echo "Highest memory:    ${max_mem:-n/a} %"
    echo "Readings with a service down: $problems"
    echo '</pre>'
    echo '<h2>Last 20 readings</h2>'
    echo '<pre>'
    tail -n 20 "$log"
    echo '</pre></body></html>'
} > "$out"

echo "Report written to $out"
