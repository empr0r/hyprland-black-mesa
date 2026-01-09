#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

log()  { printf "\n\033[1m==>\033[0m %s\n" "$*"; }
warn() { printf "\n\033[33m[warn]\033[0m %s\n" "$*"; }

need_cmd() {
  command -v "$1" >/dev/null 2>&1 || { echo "ERROR: missing command: $1" >&2; exit 1; }
}

REQUIRED_PACMAN_PKGS=(
  hyprland
  hyprpaper
  waybar
  wofi
  kitty
  fastfetch
  xdg-desktop-portal
  xdg-desktop-portal-hyprland
  greetd
  greetd-regreet
  polkit-gnome
)

install_required_pacman() {
  if ! command -v pacman >/dev/null 2>&1; then
    warn "pacman not found; skipping dependency install."
    return 0
  fi

  log "Installing required pacman packages..."
  sudo pacman -Syu --needed "${REQUIRED_PACMAN_PKGS[@]}"
}

link_dir() {
  local src="$1"
  local dst="$2"
  mkdir -p "$(dirname "$dst")"
  ln -sfn "$src" "$dst"
  echo "  linked: $dst -> $src"
}

deploy_user_configs() {
  log "Linking user configs..."
  mkdir -p "$HOME/.config"

  [ -d "$REPO_ROOT/hypr" ]      && link_dir "$REPO_ROOT/hypr"      "$HOME/.config/hypr"
  [ -d "$REPO_ROOT/waybar" ]    && link_dir "$REPO_ROOT/waybar"    "$HOME/.config/waybar"
  [ -d "$REPO_ROOT/kitty" ]     && link_dir "$REPO_ROOT/kitty"     "$HOME/.config/kitty"
  [ -d "$REPO_ROOT/wofi" ]      && link_dir "$REPO_ROOT/wofi"      "$HOME/.config/wofi"
  [ -d "$REPO_ROOT/gtk-3.0" ]   && link_dir "$REPO_ROOT/gtk-3.0"   "$HOME/.config/gtk-3.0"
  [ -d "$REPO_ROOT/fastfetch" ] && link_dir "$REPO_ROOT/fastfetch" "$HOME/.config/fastfetch"

  [ -f "$REPO_ROOT/electron-flags.conf" ] && \
    ln -sfn "$REPO_ROOT/electron-flags.conf" "$HOME/.config/electron-flags.conf"

  [ -f "$REPO_ROOT/.bashrc" ] && \
    ln -sfn "$REPO_ROOT/.bashrc" "$HOME/.bashrc"
}

deploy_greetd_configs() {
  log "Installing greetd configs..."

  for f in config.toml regreet.toml regreet.css; do
    [ -f "$REPO_ROOT/greetd/$f" ] || {
      echo "ERROR: Missing greetd/$f" >&2
      exit 1
    }
  done

  sudo mkdir -p /etc/greetd
  sudo install -m 0644 "$REPO_ROOT/greetd/config.toml"  /etc/greetd/config.toml
  sudo install -m 0644 "$REPO_ROOT/greetd/regreet.toml" /etc/greetd/regreet.toml
  sudo install -m 0644 "$REPO_ROOT/greetd/regreet.css"  /etc/greetd/regreet.css
}

enable_greetd() {
  log "Enabling greetd..."
  sudo systemctl enable --now greetd
}

main() {
  need_cmd bash

  log "Repo: $REPO_ROOT"
  install_required_pacman
  deploy_user_configs
  deploy_greetd_configs
  enable_greetd

  log "Complete."
}

main "$@"

