#!/usr/bin/env bash
# Cycle through all windows across all workspaces in Hyprland
# Usage: cycle-workspace-windows [forward|backward]

set -euo pipefail

DIRECTION="${1:-forward}"

# Get all visible/mapped windows across all regular workspaces, sorted by workspace & address
mapfile -t ADDRS < <(hyprctl clients -j 2>/dev/null | jq -r '[.[] | select(.mapped == true and .hidden == false and .workspace.id > 0)] | sort_by(.workspace.id, .address) | .[].address' || true)

COUNT=${#ADDRS[@]}

if (( COUNT <= 1 )); then
  exit 0
fi

ACTIVE_ADDR=$(hyprctl activewindow -j 2>/dev/null | jq -r '.address // empty' || true)

ACTIVE_IDX=-1
for i in "${!ADDRS[@]}"; do
  if [[ "${ADDRS[$i]}" == "$ACTIVE_ADDR" ]]; then
    ACTIVE_IDX=$i
    break
  fi
done

if [[ "$DIRECTION" == "backward" || "$DIRECTION" == "prev" ]]; then
  TARGET_IDX=$(( (ACTIVE_IDX - 1 + COUNT) % COUNT ))
else
  TARGET_IDX=$(( (ACTIVE_IDX + 1) % COUNT ))
fi

TARGET_ADDR="${ADDRS[$TARGET_IDX]}"

hyprctl dispatch "hl.dsp.focus({ window = 'address:$TARGET_ADDR' })" >/dev/null 2>&1 || \
hyprctl dispatch focuswindow "address:$TARGET_ADDR" >/dev/null 2>&1 || true

hyprctl dispatch "hl.dsp.window.bring_to_top()" >/dev/null 2>&1 || true
