#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Script to REMOVE Kanata setup on Omarchy / Arch Linux
# ==============================================================================

KANATA_USER="kanata"
SERVICE_FILE="/etc/systemd/system/kanata.service"
UDEV_RULE="/etc/udev/rules.d/50-kanata.rules"
KANATA_BIN="/usr/local/bin/kanata"
CONFIG_DIR="/etc/kanata"

echoinfo() {
    echo "[INFO] $1"
}
echoerror() {
    echo "[ERROR] $1" >&2
}

if [ "$(id -u)" -ne 0 ]; then
  echoerror "This script must be run with sudo or as root."
  exit 1
fi

echoinfo "Starting removal of Kanata setup on Omarchy..."

# STEP 1: Stop and Disable Service
echoinfo "Stopping and disabling kanata.service..."
systemctl stop kanata.service > /dev/null 2>&1 || true
systemctl disable kanata.service > /dev/null 2>&1 || true

# STEP 2: Remove Service File
echoinfo "Removing systemd service file: $SERVICE_FILE..."
rm -f "$SERVICE_FILE"

# STEP 3: Reload Systemd
echoinfo "Reloading systemd daemon..."
systemctl daemon-reload
systemctl reset-failed > /dev/null 2>&1 || true

# STEP 4: Remove Kanata Executable
echoinfo "Removing Kanata executable: $KANATA_BIN..."
rm -f "$KANATA_BIN"

# STEP 5: Remove udev Rule & Kernel Module Config
echoinfo "Removing udev rule: $UDEV_RULE..."
rm -f "$UDEV_RULE"
if [ -f /etc/modules-load.d/kanata.conf ]; then
    echoinfo "Removing modules-load configuration: /etc/modules-load.d/kanata.conf..."
    rm -f /etc/modules-load.d/kanata.conf
fi

# STEP 6: Remove Configuration Directory
echoinfo "Removing configuration directory: $CONFIG_DIR..."
rm -rf "$CONFIG_DIR"

# STEP 7: Delete User
if id "$KANATA_USER" > /dev/null 2>&1; then
    echoinfo "Deleting user '$KANATA_USER'..."
    userdel "$KANATA_USER" || true
fi

echoinfo "-----------------------------------------------------"
echoinfo "Kanata removal finished."
echoinfo "-----------------------------------------------------"

exit 0
