#!/usr/bin/env bash
set -euo pipefail

report_error() {
    printf '%s\n' "$1" >&2
    if command -v notify-send >/dev/null 2>&1; then
        notify-send -u critical 'Screenshot' "$1" || true
    fi
}

mode="${1:-full}"
case "$mode" in
    full) dependencies=(grim swappy) ;;
    region) dependencies=(grim slurp swappy) ;;
    *) printf 'Usage: %s [full|region]\n' "$0" >&2; exit 2 ;;
esac
for dependency in "${dependencies[@]}"; do
    if ! command -v "$dependency" >/dev/null 2>&1; then
        report_error "Missing $dependency. Install screenshot tools with: sudo pacman -S --needed grim slurp swappy"
        exit 1
    fi
done

capture_args=()
if [[ "$mode" == region ]]; then
    geometry=$(slurp) || exit 0
    [[ -n "$geometry" ]] || exit 0
    capture_args=(-g "$geometry")
fi

capture_file=$(mktemp "${XDG_RUNTIME_DIR:-${TMPDIR:-/tmp}}/hypr-screenshot.XXXXXX.png")
trap 'rm -f -- "$capture_file"' EXIT
if ! grim "${capture_args[@]}" "$capture_file"; then
    report_error 'Screen capture failed; Swappy was not opened.'
    exit 1
fi
swappy -f "$capture_file"
