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
| `scripts/install.ps1` | Points SuperCollider's startup file at this repo |

## Hardware notes

- **Katana balanced XLR out → interface input**: switch on `PRE` (amp tone) or `DIRECT` (clean bass).
  Phantom power (**48V**) **off**, gain low at first.
- Interface on a **rear** USB port. Every Windows audio device set to **48 kHz**.
- Bluetooth to the Katana is only for the Tone Studio app and playback, not for recording.

## Fresh machine

1. Install SuperCollider 3.14.1, then in the IDE: `Quarks.install("SuperDirt", "v1.7.4"); thisProcess.recompile;`
2. Copy `SC3plugins` from the sc3-plugins 3.14.1 `Windows-64bit` release zip into `%LOCALAPPDATA%\SuperCollider\Extensions\`.
3. Install ghcup, then `cabal update && cabal install --lib tidal`, plus the VS Code *TidalCycles* extension.
4. `powershell -ExecutionPolicy Bypass -File scripts/install.ps1`

**Troubleshooting:** `late` messages → raise `s.latency`. Server won't boot → a device isn't at 48 kHz.
The post window line `*** Audio: ...` shows which device was picked.
