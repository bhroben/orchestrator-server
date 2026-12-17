#!/usr/bin/env bash
# Idempotent one-time setup for a fresh Ubuntu VPS hosting the Prefect stack.
# Usage (on the VM): bash bootstrap-vps.sh
set -euo pipefail

if ! command -v docker >/dev/null 2>&1; then
    curl -fsSL https://get.docker.com | sh
    sudo usermod -aG docker "$USER"
fi

sudo systemctl enable --now docker

if ! docker compose version >/dev/null 2>&1; then
    sudo apt-get update
    sudo apt-get install -y docker-compose-plugin
fi

# Host nginx/certbot are replaced by Caddy inside Docker Compose.
if systemctl list-unit-files | grep -q '^nginx\.service'; then
    sudo systemctl disable --now nginx || true
fi
if systemctl list-unit-files | grep -q '^certbot\.timer'; then
    sudo systemctl disable --now certbot.timer || true
fi

mkdir -p "$HOME/orchestrator-server/logs"
echo "Bootstrap complete. Deploy via the GitHub Actions workflow."
