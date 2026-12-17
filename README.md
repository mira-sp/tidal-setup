# tidal set up

Live-coding and bass setup on Windows: **TidalCycles** → **SuperDirt / SuperCollider** →
audio interface → headphones, with the bass amp feeding back into the computer.
This repo is the single source of truth: SuperCollider and the Tidal editor load their config from here.

```mermaid
flowchart LR
    VS["VS Code<br/>.tidal files"] --> GH["GHCi + Tidal<br/>(BootTidal.hs)"]
    GH -- "OSC :57120" --> SD["SuperDirt<br/>(startup.scd)"]
    SD --> SC["scsynth<br/>synths · samples · FX"]
    SC -- "ASIO / WASAPI" --> IF["Audio interface"] --> HP["HD 560 S"]
    BASS["Bass"] --> AMP["Katana-110 Bass"] -- "XLR out" --> IF
    IF -- "inputs 1–2" --> SC
```

Tidal turns patterns into timed OSC messages. SuperDirt maps them to synths and samples on 12 orbits
(`d1`…`d12`, each with its own effects), and scsynth renders the audio. `startup.scd` uses an ASIO
interface if one is connected, otherwise the onboard output.

## Session

1. Start the **SuperCollider IDE** and wait for `*** SuperDirt ready for Tidal on port 57120 ***`.
2. Open **this folder** in VS Code. The Tidal extension picks up `BootTidal.hs` from the root.
3. Write patterns in `tidal/sessions/*.tidal`: `Shift+Enter` runs a line, `Ctrl+Enter` runs a block, `hush` stops everything.
4. Record: `s.record;` / `s.stopRecording;` in SuperCollider.
5. Commit and push what you want to keep.

## Layout

| Path | What |
|---|---|
| `BootTidal.hs` | Tidal startup: latency, Ableton Link, own aliases |
| `supercollider/startup.scd` | Device auto-detect, server options, SuperDirt boot |
| `supercollider/synthdefs/` | Own synths, loaded at boot (e.g. `s "superbass"`) |
| `samples/` | Own samples, one folder per sound name: `samples/<name>/*.wav` → `s "<name>"` (audio is git-ignored) |
| `scripts/install.ps1` / `install.sh` | Points SuperCollider's startup file at this repo (Windows / Linux) |
| `scripts/fedora-setup.sh` | One-time Linux setup in a Fedora container (see below) |
| `SOUNDS.md` | Every installed sample and synth with its parameters; rebuild with `bash scripts/gen-sounds.sh` after adding sounds |

## Hardware notes

- **Katana balanced XLR out → interface input**: switch on `PRE` (amp tone) or `DIRECT` (clean bass).
  Phantom power (**48V**) **off**, gain low at first.
- Interface on a **rear** USB port. With ASIO, SuperCollider runs at **48 kHz** (the driver switches).
  The WASAPI fallback uses whatever rate the onboard device is set to in Windows.
- Bluetooth to the Katana is only for the Tone Studio app and playback, not for recording.

## Fresh machine: Windows

1. Install SuperCollider 3.14.1, then in the IDE: `Quarks.install("SuperDirt", "v1.7.4"); thisProcess.recompile;`
2. Copy `SC3plugins` from the sc3-plugins 3.14.1 `Windows-64bit` release zip into `%LOCALAPPDATA%\SuperCollider\Extensions\`.
3. Install ghcup, then `cabal update && cabal install --lib tidal`, plus the VS Code *TidalCycles* extension.
4. `powershell -ExecutionPolicy Bypass -File scripts/install.ps1`

## Fresh machine: Linux (Bazzite)

Bazzite's system is read-only, so everything except VS Code runs in a **Fedora 44 container** (Distrobox,
preinstalled on Bazzite) with the same versions as on Windows. Fedora 44 doesn't package SuperCollider,
so the script builds it and sc3-plugins from source. The container shares your home folder and uses the
host's PipeWire for audio.

```bash
git clone https://github.com/mira-sp/tidal-setup.git ~/tidal-setup
cd ~/tidal-setup && ./scripts/fedora-setup.sh        # container "music", or pass another name
```

Then start **SuperCollider IDE (on music)** from the app menu and open the repo folder in your normal VS Code.
The script installs the Tidal extension and sets `tidalcycles.ghciPath` for both the regular and the Flatpak
VS Code. If VS Code was open, run *Developer: Reload Window* once.

On Linux, scsynth is a JACK client on PipeWire. If there's no
sound, connect SuperCollider's outputs to your device in **qpwgraph** (Flathub). A USB interface
like the MOTU M4 is class-compliant and works without a driver.

**Troubleshooting:** `late` messages → raise `s.latency`. Server won't boot on WASAPI → set input and output devices to the same rate in Windows.
The post window line `*** Audio: ...` shows which device was picked.
