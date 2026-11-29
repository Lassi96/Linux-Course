#!/usr/bin/env bash
set -euo pipefail

COMMIT_SHA="${1:?Usage: deploy.sh <commit-sha>}"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_DIR="/opt/week5"
ENV_FILE="/etc/week5/week5.env"

sudo mkdir -p "$APP_DIR" /etc/nginx/snippets
sudo rsync -a --delete \
  --exclude ".git" \
  --exclude ".github" \
  --exclude "tests" \
  --exclude "venv" \
  "$SRC_DIR/" "$APP_DIR/"

sudo chown -R week5:week5 "$APP_DIR"

if [ ! -d "$APP_DIR/venv" ]; then
  sudo -u week5 python3 -m venv "$APP_DIR/venv"
fi
sudo -u week5 "$APP_DIR/venv/bin/pip" install --quiet --upgrade pip
sudo -u week5 "$APP_DIR/venv/bin/pip" install --quiet -r "$APP_DIR/requirements.txt"

sudo cp "$APP_DIR/deploy/week5.service" /etc/systemd/system/week5.service
sudo cp "$APP_DIR/deploy/week5-nginx.conf" /etc/nginx/snippets/week5-nginx.conf

if grep -q "^APP_COMMIT_SHA=" "$ENV_FILE"; then
  sudo sed -i "s/^APP_COMMIT_SHA=.*/APP_COMMIT_SHA=${COMMIT_SHA}/" "$ENV_FILE"
else
  echo "APP_COMMIT_SHA=${COMMIT_SHA}" | sudo tee -a "$ENV_FILE" > /dev/null
fi
sudo chown root:week5 "$ENV_FILE"
sudo chmod 640 "$ENV_FILE"

sudo nginx -t
sudo systemctl reload nginx
sudo systemctl daemon-reload
sudo systemctl restart week5.service
sudo systemctl is-active --quiet week5.service

curl -sf http://127.0.0.1/week5/health | grep -q "$COMMIT_SHA"
