#!/usr/bin/env bash
set -euo pipefail
export LC_ALL=C

have(){ command -v "$1" >/dev/null 2>&1; }
get_ip(){
  ip -o -4 addr show "$1" 2>/dev/null |
    awk 'NR == 1 {split($4, address, "/"); print address[1]}' || true
}
json(){
  python3 -c 'import json, sys; print(json.dumps(dict(zip(("text", "tooltip", "class"), sys.argv[1:])), ensure_ascii=False))' "$1" "$2" "$3"
}

# Prefer NetworkManager (nmcli) if available. A failed query can fall back to iw.
if have nmcli; then
  devices=$(nmcli -t -e no -f DEVICE,TYPE,STATE dev 2>/dev/null || true)
  # Ethernet first
  eth=$(awk -F: '!found && $2=="ethernet" && $3 ~ /^connected/ {print $1; found=1}' <<< "$devices")
  if [[ -n "$eth" ]]; then
    ip4=$(get_ip "$eth")
    speed="unknown"
    if have ethtool; then
      speed=$(ethtool "$eth" 2>/dev/null | awk -F': ' '/Speed:/ && !found {print $2; found=1}' || true)
      speed=${speed:-unknown}
    fi
    txt="ETH ${speed}"; [[ -n "$ip4" ]] && txt="$txt · $ip4"
    printf -v tip 'Interface: %s\nLink: %s\nIP: %s' "$eth" "$speed" "${ip4:-none}"
    json "$txt" "$tip" "ethernet"; exit 0
  fi

  # Disable nmcli's colon/backslash escaping and preserve everything after "yes:".
  wifi_dev=$(awk -F: '!found && $2=="wifi" && $3 ~ /^connected/ {print $1; found=1}' <<< "$devices")
  if [[ -n "$wifi_dev" ]]; then
    ssid=$(nmcli -t -e no -f ACTIVE,SSID dev wifi list ifname "$wifi_dev" --rescan no 2>/dev/null |
      awk '/^yes:/ && !found {print substr($0,5); found=1}' || true)
    strength=$(nmcli -t -e no -f ACTIVE,SIGNAL dev wifi list ifname "$wifi_dev" --rescan no 2>/dev/null |
      awk '/^yes:/ && !found {print substr($0,5); found=1}' || true)
    [[ "$strength" =~ ^[0-9]{1,3}$ ]] || strength=0
    strength=$((10#$strength))
    (( strength <= 100 )) || strength=100
    ip4=$(get_ip "$wifi_dev")
    cls="wifi-weak"
    if (( strength >= 70 )); then cls="wifi-strong"
    elif (( strength <= 20 )); then cls="wifi-none"; fi
    txt="${ssid} · ${strength}%"
    printf -v tip 'Interface: %s\nSSID: %s\nSignal: %s%%\nIP: %s' "$wifi_dev" "$ssid" "$strength" "${ip4:-none}"
    json "$txt" "$tip" "$cls"
    exit 0
  fi
fi

# Fallback: no working nmcli connection, try iw.
wifi_if=$(iw dev 2>/dev/null | awk '/Interface/ && !found {print $2; found=1}' || true)
if [[ -n "$wifi_if" ]]; then
  iw_out=$(iw dev "$wifi_if" link 2>/dev/null || true)
  if grep -q "Connected to" <<< "$iw_out"; then
    ssid=$(sed -n 's/^.*SSID: \(.*\)$/\1/p' <<< "$iw_out" | head -n1)
    rssi=$(sed -n 's/^.*signal: \(-\?[0-9]\+\) dBm.*$/\1/p' <<< "$iw_out" | head -n1)
    ip4=$(get_ip "$wifi_if")
    # Crude map: -30 dBm ~ 100%, -90 dBm ~ 0%.
    strength=0
    if [[ "$rssi" =~ ^-?[0-9]+$ ]]; then
      strength=$(awk -v s="$rssi" 'BEGIN{v=(s+90)/60*100; if(v<0)v=0; if(v>100)v=100; printf("%d", v)}')
    fi
    cls="wifi-weak"
    if (( strength >= 70 )); then cls="wifi-strong"
    elif (( strength <= 20 )); then cls="wifi-none"; fi
    txt="${ssid} · ${strength}%"
    printf -v tip 'Interface: %s\nSSID: %s\nSignal: %s dBm (~%s%%)\nIP: %s' "$wifi_if" "$ssid" "${rssi:-unknown}" "$strength" "${ip4:-none}"
    json "$txt" "$tip" "$cls"
    exit 0
  fi
fi

json "Wi-Fi · disconnected" "No link detected" "wifi-none"
