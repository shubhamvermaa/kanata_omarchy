#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$SCRIPT_DIR/kanata-config.kbd"
DST="/etc/kanata/kanata-config.kbd"

echo "Deploying $SRC to $DST..."
sudo cp "$SRC" "$DST"
sudo systemctl restart kanata.service
echo "Kanata service restarted successfully!"
