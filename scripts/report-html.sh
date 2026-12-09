#!/bin/bash

out="/var/www/html/report.html"

{
    echo '<!DOCTYPE html><html><head><meta charset="utf-8"><title>Server report</title></head><body>'
    echo '<h1>Access log report</h1>'
    echo "<p>Generated: $(date)</p>"
    echo '<pre>'
    /home/yaw/scripts/analyze.sh "$@" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'
    echo '</pre></body></html>'
} > "$out"

echo "Report written to $out"
EOF
chmod +x ~/scripts/report-html.sh
sudo ~/scripts/report-html.sh
