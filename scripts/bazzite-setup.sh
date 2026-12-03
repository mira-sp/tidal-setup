#!/usr/bin/env bash
# One-time setup on Bazzite (or any distro with distrobox + PipeWire).
#
# Bazzite's base system is read-only and Fedora only ships SuperCollider 3.13 without
# sc3-plugins, so everything runs in an Arch Linux container ("tidal") that has the same
# versions as the Windows PC: SuperCollider 3.14 + sc3-plugins, GHC 9.10.3 + Tidal 1.10.3,
# VS Code with the TidalCycles extension. The container shares your home folder and talks
# to the host's PipeWire, so audio and this repo work normally.
#
# Run from the repo on the host:   ./scripts/bazzite-setup.sh      (safe to re-run)
set -euo pipefail

box=tidal
repo="$(cd "$(dirname "$0")/.." && pwd)"

if ! distrobox list | grep -qw "$box"; then
    distrobox create --yes --name "$box" --image docker.io/library/archlinux:latest
fi

distrobox enter "$box" -- bash -s "$repo" <<'INSIDE'
set -euo pipefail
repo="$1"

echo "==> System packages"
# pipewire-jack first, so SuperCollider's JACK dependency is PipeWire (not jack2)
sudo pacman -Syu --noconfirm --needed pipewire-jack
sudo pacman -S --noconfirm --needed supercollider sc3-plugins git base-devel gmp ncurses xz curl

echo "==> GHC + Tidal (ghcup)"
if [[ ! -x "$HOME/.ghcup/bin/ghcup" ]]; then
    curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org |
        BOOTSTRAP_HASKELL_NONINTERACTIVE=1 BOOTSTRAP_HASKELL_GHC_VERSION=9.10.3 sh
fi
export PATH="$HOME/.ghcup/bin:$PATH"
for t in ghc ghci ghc-pkg cabal; do sudo ln -sf "$HOME/.ghcup/bin/$t" "/usr/local/bin/$t"; done
cabal update
cabal install --lib tidal-1.10.3

echo "==> SuperDirt"
if [[ ! -d "$HOME/.local/share/SuperCollider/downloaded-quarks/SuperDirt" ]]; then
    tmp="$(mktemp --suffix=.scd)"
    echo 'Quarks.checkForUpdates({ Quarks.install("SuperDirt", "v1.7.4"); 0.exit })' > "$tmp"
    QT_QPA_PLATFORM=offscreen sclang "$tmp"
    rm -f "$tmp"
fi

echo "==> VS Code (AUR: visual-studio-code-bin) + TidalCycles extension"
if ! command -v code >/dev/null; then
    tmp="$(mktemp -d)"
    git clone --depth 1 https://aur.archlinux.org/visual-studio-code-bin.git "$tmp/vscode"
    (cd "$tmp/vscode" && makepkg -si --noconfirm)
    rm -rf "$tmp"
fi
code --install-extension tidalcycles.vscode-tidalcycles

echo "==> Point SuperCollider at the repo"
"$repo/scripts/install.sh"

echo "==> Add SuperCollider IDE + VS Code to the host app menu"
distrobox-export --app scide || echo "(export of scide failed, start it with: distrobox enter tidal -- scide)"
distrobox-export --app code  || echo "(export of code failed, start it with: distrobox enter tidal -- code)"
INSIDE

echo
echo "Done. Start 'SuperCollider IDE (on tidal)' and 'Visual Studio Code (on tidal)' from the app menu,"
echo "then open this repo folder in VS Code."
