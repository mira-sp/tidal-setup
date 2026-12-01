# Fresh machine setup (Windows)

Versions this repo is tested with: SuperCollider 3.14.1, sc3-plugins 3.14.1, SuperDirt (quark),
Tidal 1.10.3 on GHC 9.10.3, VS Code + `tidalcycles.vscode-tidalcycles` 2.0.2.

1. **SuperCollider**: install from supercollider.github.io.
2. **SuperDirt**: in the SuperCollider IDE run
   `Quarks.checkForUpdates({ Quarks.install("SuperDirt", "v1.7.4"); thisProcess.recompile() })`
   (use the SuperDirt version matching your Tidal version). This also pulls `Dirt-Samples` and `Vowel`.
3. **sc3-plugins** (extra UGens; some SuperDirt synths need them): download the
   `Windows-64bit` zip of the matching version from github.com/supercollider/sc3-plugins/releases
   and copy its `SC3plugins` folder to `%LOCALAPPDATA%\SuperCollider\Extensions\`.
4. **Haskell + Tidal**: install `ghcup` (haskell.org/ghcup), then
   `cabal update` and `cabal install --lib tidal`.
5. **VS Code**: install the *TidalCycles* extension.
6. **Wire the repo**: `powershell -ExecutionPolicy Bypass -File scripts/install.ps1`

## Windows audio settings

- Set the output device (and mic) to **48000 Hz** in Sound settings → device → Properties → Advanced.
  scsynth boots at 48 kHz, and a mismatch on WASAPI makes the boot fail.
- With an audio interface on **ASIO**, the sample rate is set by the driver/control panel. Keep it at 48 kHz.

## Troubleshooting

| Symptom | Fix |
|---|---|
| `late 0.xxx` messages in the post window | Raise `s.latency` in `startup.scd` (or `oLatency` in `BootTidal.hs`) |
| `Mismatched sample rates` / server won't boot | Set every used Windows device to 48 kHz |
| `sc3plugins are necessary and missing` | Step 3 above |
| No sound but Tidal runs | Check the post window: `*** Audio: ...` shows which device was picked |
| List all audio devices | `ServerOptions.devices.do(_.postln);` |
