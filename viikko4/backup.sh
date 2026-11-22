#!/bin/bash

# Week 4 website backup script

set -e

SOURCE="/var/www/html"
DEST="ubuntu@192.168.1.203:/var/backups/week4/website"
KEY="/home/ubuntu/.ssh/week4_backup"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP="/tmp/website_backup_${TIMESTAMP}.tar.gz"
LOG="/home/ubuntu/week4/backup.log"

echo "[$(date)] Starting backup" >> "$LOG"

tar -czf "$BACKUP" -C /var/www html

scp -i "$KEY" "$BACKUP" "$DEST/"

rm -f "$BACKUP"

ssh -i "$KEY" ubuntu@192.168.1.203 \
  "cd /var/backups/week4/website && ls -1t website_backup_*.tar.gz | tail -n +3 | xargs -r rm -f"

echo "[$(date)] Backup completed successfully" >> "$LOG"
