#!/usr/bin/env bash
set -euo pipefail

have(){ command -v "$1" >/dev/null 2>&1; }
get_ip(){ ip -o -4 addr show "$1" 2>/dev/null | awk '{print $4}' | cut -d/ -f1 | head -n1; }
json(){ printf '{ "text":"%s", "tooltip":"%s", "class":"%s" }\n' "$1" "$2" "$3"; }

# Prefer NetworkManager (nmcli) if available
if have nmcli; then
  # Ethernet first
  eth=$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2=="ethernet" && $3 ~ /^connected/ {print $1; exit}')
  if [[ -n "${eth}" ]]; then
    ip4=$(get_ip "$eth")
    speed="unknown"
    if have ethtool; then
      speed=$(ethtool "$eth" 2>/dev/null | awk -F': ' '/Speed:/ {print $2; exit}')
    fi
    txt="ETH ${speed}"; [[ -n "$ip4" ]] && txt="$txt · $ip4"
    tip="Interface: $eth\nLink: ${speed}\nIP: ${ip4:-none}"
    json "$txt" "$tip" "ethernet"; exit 0
  fi

  # Wi-Fi via nmcli
  wifi_dev=$(nmcli -t -f DEVICE,TYPE,STATE dev | awk -F: '$2=="wifi" && $3 ~ /^connected/ {print $1; exit}')
  if [[ -n "${wifi_dev}" ]]; then
    ssid=$(nmcli -t -f ACTIVE,SSID dev wifi | awk -F: '$1=="yes"{print $2; exit}')
    strength=$(nmcli -t -f IN-USE,SIGNAL dev wifi | awk -F: '$1=="*"{print $2; exit}')
    ip4=$(get_ip "$wifi_dev")
    cls="wifi-weak"
    if [[ "$strength" -ge 70 ]]; then cls="wifi-strong"
    elif [[ "$strength" -le 20 ]]; then cls="wifi-none"; fi
    txt="${ssid} · ${strength}%"
    tip="Interface: $wifi_dev\nSSID: ${ssid}\nSignal: ${strength}%\nIP: ${ip4:-none}"
    json "$txt" "$tip" "$cls"
    exit 0
  fi
fi

# Fallback: no nmcli, try iw
wifi_if=$(iw dev 2>/dev/null | awk '/Interface/ {print $2; exit}' || true)
if [[ -n "$wifi_if" ]]; then
  iw_out=$(iw dev "$wifi_if" link 2>/dev/null || true)
  if grep -q "Connected to" <<< "$iw_out"; then
    ssid=$(sed -n 's/^.*SSID: \(.*\)$/\1/p' <<< "$iw_out" | head -n1)
    rssi=$(sed -n 's/^.*signal: \(-\?[0-9]\+\) dBm.*$/\1/p' <<< "$iw_out" | head -n1)
    ip4=$(get_ip "$wifi_if")
    # crude map: -30 dBm ~ 100%, -90 dBm ~ 0%
    strength=$(awk -v s="$rssi" 'BEGIN{v=(s+90)/60*100; if(v<0)v=0; if(v>100)v=100; printf("%d", v)}')
    cls="wifi-weak"
    if [[ "$strength" -ge 70 ]]; then cls="wifi-strong"
    elif [[ "$strength" -le 20 ]]; then cls="wifi-none"; fi
    txt="${ssid} · ${strength}%%"
    tip="Interface: ${wifi_if}\nSSID: ${ssid}\nSignal: ${rssi} dBm (~${strength}%%)\nIP: ${ip4:-none}"
    json "$txt" "$tip" "$cls"
    exit 0
  fi
fi

json "Wi-Fi · disconnected" "No link detected" "wifi-none"
