#!/usr/bin/env bash
# Linux counterpart of install.ps1: points SuperCollider's startup file at this repo.
# Writes a 1-line loader to ~/.config/SuperCollider/startup.scd (existing file is
# backed up once) and checks that SuperDirt and sc3-plugins are installed. Safe to re-run.
set -euo pipefail

repo="$(cd "$(dirname "$0")/.." && pwd)"
conf="${XDG_CONFIG_HOME:-$HOME/.config}/SuperCollider"
data="${XDG_DATA_HOME:-$HOME/.local/share}/SuperCollider"
target="$conf/startup.scd"
marker="// music-setup loader"

mkdir -p "$conf"
if [[ -f "$target" ]] && ! head -n 1 "$target" | grep -q "^$marker"; then
    backup="$target.bak-$(date +%Y%m%d-%H%M%S)"
    cp "$target" "$backup"
    echo "Backed up existing startup.scd -> $backup"
fi
printf '%s\n"%s".load;\n' "$marker (written by scripts/install.sh, edit the repo file instead)" \
    "$repo/supercollider/startup.scd" > "$target"
echo "Loader written: $target -> $repo/supercollider/startup.scd"

check() { # name, then candidate paths
    local name="$1"; shift
    for p in "$@"; do [[ -e "$p" ]] && { echo "[ok]      $name"; return; }; done
    echo "[missing] $name  (see README: Linux)"
}
check "SuperDirt quark" "$data/downloaded-quarks/SuperDirt"
check "sc3-plugins" "$data/Extensions/SC3plugins" /usr/share/SuperCollider/Extensions/SC3plugins \
    /usr/local/share/SuperCollider/Extensions/SC3plugins
