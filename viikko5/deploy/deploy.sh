#!/bin/bash
set -euo pipefail

REPO_DIR="$HOME/sivusto"
APP_DIR="$HOME/week5"

echo "Updating Week 5 from GitHub..."
git -C "$REPO_DIR" pull --ff-only origin main

echo "Copying application files..."
mkdir -p "$APP_DIR"
cp -a "$REPO_DIR/viikko5/." "$APP_DIR/"

echo "Installing dependencies..."
"$APP_DIR/venv/bin/pip" install -r "$APP_DIR/requirements.txt"

echo "Restarting Gunicorn..."
OLD_PID=$(ss -ltnp 'sport = :5001' | sed -n 's/.*pid=\([0-9][0-9]*\).*/\1/p' | head -n 1 || true)

if [ -n "$OLD_PID" ]; then
    kill "$OLD_PID"
    sleep 2
fi

rm -f "$APP_DIR/gunicorn.pid"

cd "$APP_DIR"
"$APP_DIR/venv/bin/gunicorn" \
    --daemon \
    --pid "$APP_DIR/gunicorn.pid" \
    --workers 2 \
    --bind 127.0.0.1:5001 \
    --access-logfile "$APP_DIR/gunicorn.log" \
    --error-logfile "$APP_DIR/gunicorn.log" \
    app:app

sleep 3
curl --fail http://127.0.0.1:5001/viikko5/health

echo "Week 5 deployment successful!"
