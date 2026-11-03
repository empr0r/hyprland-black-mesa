#!/usr/bin/env bash
# Also safe to run manually after a config reload to start missing components.
set -u

# Publish the session environment before starting the polkit user service.
systemctl --user import-environment DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE
dbus-update-activation-environment --systemd DISPLAY WAYLAND_DISPLAY XDG_CURRENT_DESKTOP XDG_SESSION_TYPE

if ! pgrep -u "$(id -u)" -x waybar >/dev/null; then
    waybar &
fi
if ! pgrep -u "$(id -u)" -x mako >/dev/null; then
    mako &
fi
systemctl --user start hyprpolkitagent.service

# Arch replaced swww with awww. Wait for its socket before setting the image.
if ! awww query >/dev/null 2>&1; then
    if ! pgrep -u "$(id -u)" -x awww-daemon >/dev/null; then
        awww-daemon &
    fi
fi
for ((attempt = 0; attempt < 50; attempt++)); do
    if awww query >/dev/null 2>&1; then
        awww img "$HOME/.config/hypr/wallpaper.png"
        exit $?
    fi
    sleep 0.1
done
printf '%s\n' 'Wallpaper: awww-daemon did not become ready within 5 seconds.' >&2
exit 1
