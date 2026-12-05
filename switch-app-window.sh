#!/usr/bin/env bash
# Switch to, cycle between existing windows of, or launch an application on Hyprland (Omarchy)
# Usage: switch-app-window <window-pattern> [launch-command]

set -euo pipefail

if (($# == 0)); then
  echo "Usage: $0 <window-pattern> [launch-command]" >&2
  exit 1
fi

WINDOW_PATTERN="$1"
LAUNCH_COMMAND="${2:-"uwsm-app -- $WINDOW_PATTERN"}"

focus_window() {
  local addr="$1"
  hyprctl dispatch "hl.dsp.focus({ window = 'address:$addr' })" >/dev/null 2>&1 || \
  hyprctl dispatch focuswindow "address:$addr" >/dev/null 2>&1 || true
}

# Query clients matching the pattern by window class or initialClass first (strict application matching)
MATCHING_ADDRS=($(hyprctl clients -j 2>/dev/null | jq -r --arg p "$WINDOW_PATTERN" '.[] | select((.class|test($p;"i")) or (.initialClass|test($p;"i")))|.address' || true))

# Only if no window class matched, fallback to checking window title
if (( ${#MATCHING_ADDRS[@]} == 0 )); then
  MATCHING_ADDRS=($(hyprctl clients -j 2>/dev/null | jq -r --arg p "$WINDOW_PATTERN" '.[] | select(.title|test($p;"i"))|.address' || true))
fi

COUNT=${#MATCHING_ADDRS[@]}

if (( COUNT == 0 )); then
  # No open window found: launch application
  eval exec setsid $LAUNCH_COMMAND >/dev/null 2>&1 &
elif (( COUNT == 1 )); then
  # Single open window: focus it directly
  focus_window "${MATCHING_ADDRS[0]}"
else
  # Multiple open windows: cycle to the next one
  ACTIVE_ADDR=$(hyprctl activewindow -j 2>/dev/null | jq -r '.address // empty' || true)
  ACTIVE_IDX=-1
  for i in "${!MATCHING_ADDRS[@]}"; do
    if [[ "${MATCHING_ADDRS[$i]}" == "$ACTIVE_ADDR" ]]; then
      ACTIVE_IDX=$i
      break
    fi
  done
  NEXT_IDX=$(( (ACTIVE_IDX + 1) % COUNT ))
  focus_window "${MATCHING_ADDRS[$NEXT_IDX]}"
fi
