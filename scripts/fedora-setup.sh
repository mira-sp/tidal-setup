#!/usr/bin/env bash
# One-time setup on Bazzite (or any distro with distrobox + PipeWire), in a Fedora container.
#
# Fedora 44 has GHC 9.10.3 but no SuperCollider, so SuperCollider and sc3-plugins 3.14.1 are
# built from source inside the container. Tidal 1.10.3 comes from cabal, SuperDirt 1.7.4 from
# the Quarks. VS Code stays on the host (normal or Flatpak) and uses the container's GHCi.
# The container shares your home folder and the host's PipeWire.
#
# Run from the repo on the host:   ./scripts/fedora-setup.sh [container]   (default: music)
# Safe to re-run: finished steps are skipped. An existing container of that name is reused.
set -euo pipefail

box="${1:-music}"
repo="$(cd "$(dirname "$0")/.." && pwd)"

if ! podman container exists "$box"; then
    distrobox create --yes --name "$box" --image registry.fedoraproject.org/fedora-toolbox:44
fi

distrobox enter "$box" -- bash -s "$repo" <<'INSIDE'
set -euo pipefail
repo="$1"
sc_version=3.14.1
tidal_version=1.10.3
build=/var/tmp/sc-build

echo "==> System packages"
sudo dnf install -y pipewire-jack-audio-connection-kit pipewire-jack-audio-connection-kit-devel
sudo dnf install -y git cmake gcc-c++ make libsndfile-devel fftw-devel alsa-lib-devel \
    avahi-devel readline-devel libXt-devel systemd-devel gmp-devel ncurses-devel \
    qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtsvg-devel qt6-qtwebengine-devel \
    qt6-qtwebsockets-devel qt6-qttools-devel qt6-qtwayland \
    ghc-compiler ghc-devel cabal-install perl-interpreter

fetch() { # GitHub repo name
    [[ -d "$build/$1" ]] || git clone --depth 1 --recurse-submodules --shallow-submodules \
        -b "Version-$sc_version" "https://github.com/supercollider/$1.git" "$build/$1"
}

if [[ ! -x /usr/local/bin/scide || ! -d /usr/local/share/SuperCollider/Extensions/SC3plugins ]]; then
    mkdir -p "$build"
    fetch supercollider
    fetch sc3-plugins

    echo "==> SuperCollider $sc_version (from source)"
    # Qt 6.11 no longer turns the modifier flags into a number by itself
    sed -i 's/\.arg(e->modifiers())/.arg(e->modifiers().toInt())/' \
        "$build/supercollider/editors/sc-ide/widgets/code_editor/editor.cpp"
    # distrobox mounts the host's icons read-only at /usr/local/share/icons
    sed -i 's#${CMAKE_INSTALL_PREFIX}/share/icons#/usr/share/icons#' \
        "$build/supercollider/platform/linux/CMakeLists.txt"
    cmake -S "$build/supercollider" -B "$build/build-sc" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr/local -DSUPERNOVA=OFF -DSC_EL=OFF -DSC_VIM=OFF \
        -DSC_ED=OFF -DENABLE_TESTSUITE=OFF -DNATIVE=OFF
    cmake --build "$build/build-sc" -j "$(( ($(nproc) + 1) / 2 ))"
    sudo cmake --install "$build/build-sc"

    echo "==> sc3-plugins $sc_version (from source)"
    cmake -S "$build/sc3-plugins" -B "$build/build-plugins" -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX=/usr/local -DSC_PATH="$build/supercollider" -DSUPERNOVA=OFF
    cmake --build "$build/build-plugins" -j "$(( ($(nproc) + 1) / 2 ))"
    sudo cmake --install "$build/build-plugins"
    rm -rf "$build"
fi

echo "==> Tidal $tidal_version (cabal)"
if ! ghc -e 'import Sound.Tidal.Boot' >/dev/null 2>&1; then
    cabal update
    cabal install --lib "tidal-$tidal_version"
fi

echo "==> SuperDirt"
if [[ ! -d "$HOME/.local/share/SuperCollider/downloaded-quarks/SuperDirt" ]]; then
    tmp="$(mktemp --suffix=.scd)"
    echo 'Quarks.checkForUpdates({ Quarks.install("SuperDirt", "v1.7.4"); 0.exit })' > "$tmp"
    QT_QPA_PLATFORM=offscreen sclang "$tmp" </dev/null
    rm -f "$tmp"
fi

echo "==> Point SuperCollider at the repo"
"$repo/scripts/install.sh"
INSIDE

echo "==> Add SuperCollider IDE to the app menu, make ghci available on the host"
mkdir -p "$HOME/.local/bin"
distrobox enter "$box" -- distrobox-export --app scide </dev/null
distrobox enter "$box" -- distrobox-export --bin /usr/bin/ghci --export-path "$HOME/.local/bin" </dev/null

echo "==> VS Code: TidalCycles extension + GHCi path"
set_ghci_path() { # settings.json, path (the extension needs the file to be called exactly "ghci")
    mkdir -p "$(dirname "$1")"
    [[ -s "$1" ]] || printf '{\n}\n' > "$1"
    if grep -q '"tidalcycles.ghciPath"' "$1"; then
        echo "tidalcycles.ghciPath is already set in $1, left as it is"
    else
        sed -i "0,/{/s#{#{\n  \"tidalcycles.ghciPath\": \"$2\",#" "$1"
    fi
}
found=
if command -v code >/dev/null; then
    found=1
    code --install-extension tidalcycles.vscode-tidalcycles
    set_ghci_path "$HOME/.config/Code/User/settings.json" "$HOME/.local/bin/ghci"
fi
if flatpak info com.visualstudio.code >/dev/null 2>&1; then
    found=1
    # The Flatpak is sandboxed, so GHCi has to be started through flatpak-spawn
    bridge="$HOME/.local/lib/tidal-flatpak/ghci"
    mkdir -p "$(dirname "$bridge")"
    printf '%s\n' '#!/bin/sh' \
        '# For Flatpak VS Code: run the container'"'"'s GHCi from inside the sandbox.' \
        'exec flatpak-spawn --host --watch-bus "$HOME/.local/bin/ghci" "$@"' > "$bridge"
    chmod +x "$bridge"
    flatpak run com.visualstudio.code --install-extension tidalcycles.vscode-tidalcycles
    set_ghci_path "$HOME/.var/app/com.visualstudio.code/config/Code/User/settings.json" "$bridge"
fi
[[ -n "$found" ]] || echo "VS Code not found: install it, then run this script again."

echo
echo "Done. Start 'SuperCollider IDE (on $box)' from the app menu, then open this repo folder in VS Code."
