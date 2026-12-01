# Roadmap

- [ ] **Interface arrives**: install its driver, confirm `startup.scd` picks the ASIO device
      (post window shows `*** Audio: ASIO : ...`), set it to 48 kHz, try a lower Tidal latency.
- [ ] **New mic**: set it to 48 kHz in Windows, select it in Discord.
- [ ] **DAW for recording / arranging**: Ableton Live Lite (often bundled with interfaces) or Reaper.
      Use it to record bass + Tidal jams to multitrack and mix them.
- [ ] **VST plugins inside SuperCollider** via the `VSTPlugin` extension: play AIR Hybrid 3 from
      Tidal, run orbits or the live bass through the Native Instruments Mod Pack effects.
- [ ] **Live bass in Tidal**: route interface input into SuperDirt and pattern effects on it.
- [ ] **Own samples**: record bass one-shots and slides into `samples/`.
- [ ] **Hardware control (optional)**: MIDI controller (e.g. nanoKONTROL2) → Tidal `cF` params
      for live mixing.
- [ ] **Headphone EQ (optional, listening only)**: Equalizer APO + an AutoEq HD 560 S profile.
      Applies to WASAPI apps (Discord, browser). ASIO audio bypasses it.
