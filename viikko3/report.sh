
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

<h2>Current server status</h2>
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
    <li><code>uptime -p</code> displays how long the server has been running.</li>
    <li><code>df -P /</code> displays disk usage of the root filesystem.</li>
    <li><code>df -P / | awk 'NR==2 {print \$5}'</code> uses a pipe and awk to extract the disk usage percentage.</li>
    <li><code>free -m</code> displays memory information in MiB.</li>
</ul>

<h2>How the Bash script works</h2>
<p>
The script collects the server date, uptime, disk usage and memory information.
It uses variables and command substitution to store the command results.
The get_disk_status function checks the disk usage percentage.
An if statement returns WARNING when disk usage is 80 percent or higher.
Otherwise, the status is OK.
The script generates an HTML report and replaces the previous report.
</p>

<h2>Automatic scheduling</h2>
<p>
The script is scheduled with cron to run once every minute.
The cron entry is:
</p>
<pre>* * * * * /bin/bash /home/ubuntu/server-report/report.sh</pre>
<p>
The cron service is enabled and active. It starts automatically after a server reboot.
</p>

<h2>Testing and results</h2>
<ul>
    <li>Bash syntax check using bash -n: passed.</li>
    <li>Manual script execution: passed.</li>
    <li>Disk usage test at 50 percent: OK.</li>
    <li>Disk usage test at 80 percent: WARNING.</li>
    <li>Disk usage test at 90 percent: WARNING.</li>
    <li>Automatic report updates were verified using changing timestamps.</li>
    <li>After reboot, nginx, cron and sivusto.service were all active.</li>
    <li>Automatic report updates continued after reboot.</li>
</ul>

<h2>Problem solved and lessons learned</h2>
<p>
Initially, the report was generated in a different directory than the one
configured in Nginx. The output directory was corrected to
/var/www/viikko3 so that Nginx could serve the report correctly.
This demonstrated the importance of checking the web server configuration
and file paths.
</p>

<h2>GitHub repository</h2>
<p>
<a href="$GITHUB_URL">$GITHUB_URL</a>
</p>

</body>
</html>
EOF

chmod 644 "$TEMP_FILE"
mv -f "$TEMP_FILE" "$OUT_DIR/index.html"

