#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Script to set up Kanata with a dedicated user and hardened systemd service
# Tailored for Arch Linux / Omarchy
# ==============================================================================

SYSTEM_KANATA_CONFIG_DST="/etc/kanata/kanata-config.kbd"
KANATA_VERSION="v1.11.0"
KANATA_ZIP_SHA256="d9f634afb4c7f078cc2aacf3998fd65b432d4d83296cc48a89f941525459b4e2"

KANATA_USER="kanata"
UINPUT_GROUP="uinput"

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

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
USER_KANATA_CONFIG_SRC="$SCRIPT_DIR/kanata-config.kbd"

if [ ! -f "$USER_KANATA_CONFIG_SRC" ]; then
    echoerror "Kanata config file not found at: $USER_KANATA_CONFIG_SRC"
    exit 1
fi

echoinfo "Using source config file: $USER_KANATA_CONFIG_SRC"
echoinfo "Starting Kanata setup for Omarchy..."

# STEP 1: Create Group & User
echoinfo "Ensuring group '$UINPUT_GROUP' exists..."
if ! getent group "$UINPUT_GROUP" >/dev/null; then
    groupadd "$UINPUT_GROUP"
else
    echoinfo "Group '$UINPUT_GROUP' already exists."
fi

echoinfo "Ensuring system user '$KANATA_USER' exists..."
if ! id -u "$KANATA_USER" >/dev/null 2>&1; then
    useradd --system --no-create-home --groups input,"$UINPUT_GROUP" --shell /bin/false --user-group "$KANATA_USER"
else
    usermod -a -G input,"$UINPUT_GROUP" "$KANATA_USER"
    echoinfo "User '$KANATA_USER' already exists."
fi

# STEP 2: Config Directory & File
echoinfo "Creating directory /etc/kanata..."
mkdir -p /etc/kanata

echoinfo "Deploying Kanata config to $SYSTEM_KANATA_CONFIG_DST..."
cp "$USER_KANATA_CONFIG_SRC" "$SYSTEM_KANATA_CONFIG_DST"
chown root:"$KANATA_USER" "$SYSTEM_KANATA_CONFIG_DST"
chmod 640 "$SYSTEM_KANATA_CONFIG_DST"

# STEP 3: udev & Kernel module
echoinfo "Creating udev rule for /dev/uinput..."
cat << 'RULE' > /etc/udev/rules.d/50-kanata.rules
KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
RULE

echoinfo "Ensuring 'uinput' kernel module is loaded..."
if command -v modprobe &> /dev/null; then
    modprobe uinput || true
fi
if [ -d /etc/modules-load.d ]; then
    echo "uinput" > /etc/modules-load.d/kanata.conf
fi

# STEP 4: Download and Install Kanata
KANATA_ZIP_URL="https://github.com/jtroo/kanata/releases/download/${KANATA_VERSION}/linux-binaries-x64.zip"
KANATA_BIN_PATH="/usr/local/bin/kanata"
TEMP_ZIP="/tmp/kanata-linux-binaries.zip"

echoinfo "Stopping kanata.service (if running)..."
systemctl stop kanata.service > /dev/null 2>&1 || true

if ! command -v unzip &> /dev/null; then
    echoinfo "Installing unzip..."
    pacman -Sy --noconfirm unzip
fi

echoinfo "Downloading Kanata ${KANATA_VERSION}..."
if ! curl -fSL -o "$TEMP_ZIP" "$KANATA_ZIP_URL"; then
    echoerror "Failed to download Kanata binary zip."
    exit 1
fi

echoinfo "Verifying SHA256 checksum..."
echo "$KANATA_ZIP_SHA256  $TEMP_ZIP" | sha256sum -c -

echoinfo "Extracting Kanata binary to $KANATA_BIN_PATH..."
unzip -o "$TEMP_ZIP" kanata_linux_x64 -d /usr/local/bin/
mv /usr/local/bin/kanata_linux_x64 "$KANATA_BIN_PATH"
rm -f "$TEMP_ZIP"

chown root:"$KANATA_USER" "$KANATA_BIN_PATH"
chmod 755 "$KANATA_BIN_PATH"

# STEP 5: Hardened Systemd Service
echoinfo "Creating systemd service /etc/systemd/system/kanata.service..."
cat << 'SERVICE_EOF' > /etc/systemd/system/kanata.service
[Unit]
Description=Kanata keyboard remapper (Omarchy)
Documentation=https://github.com/jtroo/kanata
Wants=modprobe@uinput.service
After=modprobe@uinput.service

[Service]
Type=simple
User=kanata
Group=kanata
ExecStart=/usr/local/bin/kanata --quiet --cfg /etc/kanata/kanata-config.kbd
Restart=no

# Hardening
CapabilityBoundingSet=
DeviceAllow=/dev/uinput rw
DeviceAllow=char-input
DeviceAllow=/dev/stdin
DevicePolicy=strict
PrivateDevices=true
BindPaths=/dev/uinput
BindReadOnlyPaths=/dev/stdin
BindReadOnlyPaths=/dev/input/
InaccessiblePaths=/dev/shm
LockPersonality=true
NoNewPrivileges=true
PrivateTmp=true
PrivateNetwork=true
PrivateUsers=true
ProtectHome=true
ProtectHostname=true
ProtectKernelTunables=true
ProtectKernelModules=true
ProtectKernelLogs=true
ProtectSystem=strict
ProtectControlGroups=true
RestrictAddressFamilies=AF_UNIX
RestrictNamespaces=true
SystemCallArchitectures=native
SystemCallErrorNumber=EPERM
SystemCallFilter=@system-service
SystemCallFilter=~@privileged @resources
RemoveIPC=true
IPAddressDeny=any
RestrictSUIDSGID=true
RestrictRealtime=true
MemoryDenyWriteExecute=true
UMask=0077

[Install]
WantedBy=multi-user.target
SERVICE_EOF

# STEP 6: Apply & Start
echoinfo "Reloading systemd daemon..."
systemctl daemon-reload

echoinfo "Triggering udev rules..."
udevadm control --reload-rules && udevadm trigger || true

if [ -c /dev/uinput ]; then
    chgrp "$UINPUT_GROUP" /dev/uinput && chmod 0660 /dev/uinput
    echoinfo "/dev/uinput permissions updated."
fi

echoinfo "Enabling and starting kanata.service..."
systemctl enable kanata.service
systemctl restart kanata.service

echoinfo "-----------------------------------------------------"
echoinfo "Kanata setup complete on Omarchy!"
echoinfo "Status: systemctl status kanata.service"
echoinfo "Config: /etc/kanata/kanata-config.kbd"
echoinfo "-----------------------------------------------------"

exit 0
