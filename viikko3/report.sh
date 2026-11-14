#!/usr/bin/env bash
set -euo pipefail

OUT_DIR="/var/www/viikko3"
GITHUB_URL="https://github.com/omattila/linuxservu"

get_disk_status() {
    local usage="$1"

    if [ "$usage" -ge 80 ]; then
        echo "WARNING"
    else
        echo "OK"
    fi
}

GENERATED_AT="$(TZ='Europe/Warsaw' date '+%Y-%m-%d %H:%M:%S %Z')"
UPTIME_TEXT="$(uptime -p)"
DISK_PCT="$(df -P / | awk 'NR==2 {gsub("%","",$5); print $5}')"
DISK_USAGE="${DISK_PCT}%"
DISK_STATUS="$(get_disk_status "$DISK_PCT")"

MEM_TOTAL="$(free -m | awk '/^Mem:/ {print $2}')"
MEM_AVAILABLE="$(free -m | awk '/^Mem:/ {print $7}')"

TEMP_FILE="$(mktemp "$OUT_DIR/.index.XXXXXX")"

cat > "$TEMP_FILE" <<EOF
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8">
    <title>Week 3 - Server Status Report</title>
</head>
<body>

<h1>Week 3 - Server Status Report</h1>

<p><strong>Report generated:</strong> $GENERATED_AT</p>
<p><strong>Server uptime:</strong> $UPTIME_TEXT</p>
<p><strong>Root filesystem disk usage:</strong> $DISK_USAGE</p>
<p><strong>Disk space status:</strong> $DISK_STATUS</p>
<p><strong>Total RAM:</strong> $MEM_TOTAL MiB</p>
<p><strong>Available RAM:</strong> $MEM_AVAILABLE MiB</p>

<hr>

<h2>Commands used</h2>

<ul>
    <li><code>date</code> displays the current date and time.</li>
    <li><code>uptime -p</code> displays server uptime.</li>
    <li><code>df -P / | awk 'NR==2 {print \$5}'</code> uses a pipe and extracts disk usage from the root filesystem.</li>
    <li><code>free -m</code> displays memory information.</li>
</ul>

<p>
GitHub repository:
<a href="$GITHUB_URL">$GITHUB_URL</a>
</p>

</body>
</html>
EOF

chmod 644 "$TEMP_FILE"
mv -f "$TEMP_FILE" "$OUT_DIR/index.html"
