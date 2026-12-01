# tidal set up

Live-coding and bass setup on Windows: **TidalCycles** patterns → **SuperDirt / SuperCollider** →
audio interface → headphones, with a bass amp feeding back into the computer.

This repo is the single source of truth for the config. SuperCollider and the Tidal editor
load their files from here.

## Architecture

```mermaid
flowchart LR
    subgraph code["Code (this repo)"]
        P["tidal/sessions/*.tidal<br/>patterns"]
        B["BootTidal.hs"]
        S["supercollider/startup.scd<br/>+ synthdefs/ + samples/"]
    end

    subgraph pc["PC"]
        VS["VS Code<br/>Tidal extension"] --> GH["GHCi + Tidal 1.10"]
        GH -- "OSC 127.0.0.1:57120" --> SD["SuperDirt<br/>(sclang)"]
        SD -- "OSC :57110" --> SC["scsynth<br/>synths · samples · FX"]
    end

    P --> VS
    B --> GH
    S --> SD

    SC -- "ASIO (interface)<br/>or WASAPI (onboard)" --> IF["Audio interface"]
    IF --> HP["Sennheiser HD 560 S"]

    BASS["Bass"] --> AMP["BOSS Katana-110 Bass"]
    AMP -- "balanced XLR out<br/>DIRECT / PRE" --> IF
    IF -- "inputs 1–2" --> SC
```

**How a sound gets made**

1. You evaluate a line like `d1 $ s "bd*4"` in VS Code.
2. Tidal (running in GHCi) turns the pattern into timed **OSC messages** and sends them to
   SuperDirt on port **57120**. The messages go out ahead of time (`s.latency`, Tidal's
   `oLatency`) so every event plays on the beat.
3. **SuperDirt** (SuperCollider language side) maps each event to a synth or sample and tells
   the **scsynth** audio server to play it on one of 12 *orbits* (`d1`…`d12`). Each orbit has
   its own effects (reverb, delay, filters…).
4. scsynth renders the audio and sends it to the device that `startup.scd` picked: an **ASIO**
   interface if one is connected, otherwise the onboard output via **WASAPI**.
5. Live input (bass through the amp's XLR out) comes back into scsynth through the interface's
   inputs, so you can record or process it.

## Quick start

1. One-time: `powershell -ExecutionPolicy Bypass -File scripts/install.ps1`
   (points SuperCollider at this repo; see [docs/setup.md](docs/setup.md) for a fresh machine).
2. Start **SuperCollider IDE**. SuperDirt boots on its own; wait for
   `*** SuperDirt ready for Tidal on port 57120 ***`.
3. Open **this folder** in VS Code. The Tidal extension picks up `BootTidal.hs` from the root.
4. Open a `.tidal` file, put the cursor on a line, press `Shift+Enter`.

## Layout

| Path | What |
|---|---|
| `BootTidal.hs` | Tidal startup: connection to SuperDirt, latency, Link, own aliases |
| `supercollider/startup.scd` | Audio device auto-detect, server options, SuperDirt boot |
| `supercollider/synthdefs/` | Own synths, loaded at boot (example: `superbass`) |
| `samples/` | Own samples, one folder per sound name (audio is git-ignored) |
| `tidal/sessions/` | Pattern files / sets |
| `scripts/install.ps1` | Wires the repo into SuperCollider on this machine |
| `docs/` | [setup](docs/setup.md) · [hardware & cabling](docs/hardware.md) · [roadmap](docs/roadmap.md) |
