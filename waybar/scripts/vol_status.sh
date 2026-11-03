#!/usr/bin/env bash
# ~/.config/waybar/scripts/vol_status.sh
set -euo pipefail

# Ensure predictable output
export LANG=C LC_ALL=C

# Find default sink
sink="$(pactl get-default-sink 2>/dev/null || true)"
if [[ -z "${sink:-}" ]]; then
  echo '{"text":"n/a","class":"muted"}'
  exit 0
fi

# Volume (first percentage)
vol_raw="$(pactl get-sink-volume "$sink" 2>/dev/null | grep -oE '[0-9]+%' | head -n1 || echo 0%)"
vol="${vol_raw%%%}"   # strip '%'

# Mute state
muted="$(pactl get-sink-mute "$sink" 2>/dev/null | awk '{print $2}' || echo no)"

cls=""
if [[ "$muted" == "yes" ]]; then
  cls="muted"
elif (( vol == 0 )); then
  cls="off"
elif (( vol < 30 )); then
  cls="low"
elif (( vol >= 70 )); then
  cls="high"
fi

# Emit JSON (class only when needed)
if [[ -n "$cls" ]]; then
  printf '{ "text": "%s%%", "class": "%s" }\n' "$vol" "$cls"
else
  printf '{ "text": "%s%%" }\n' "$vol"
fi
