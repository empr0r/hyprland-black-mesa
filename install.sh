#!/usr/bin/env bash
set -euo pipefail
repo_dir=$(CDPATH= cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
if ! command -v python3 >/dev/null 2>&1; then
    printf '%s\n' 'Python 3.10+ is required. On Arch: sudo pacman -S --needed python' >&2
    exit 1
fi
exec python3 "$repo_dir/scripts/install.py" "$@"
