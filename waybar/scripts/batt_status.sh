#!/usr/bin/env bash
set -euo pipefail
bat="${BATTERY:-BAT0}"
cap="$(cat /sys/class/power_supply/$bat/capacity 2>/dev/null || echo 0)"
status="$(cat /sys/class/power_supply/$bat/status 2>/dev/null || echo Unknown)"
cls=""
if [[ "$status" == "Charging" ]]; then cls="charging"
elif (( cap < 15 )); then cls="critical"
elif (( cap < 40 )); then cls="warning"
fi
printf '{"text":"%s%%","class":"%s"}\n' "$cap" "$cls"
