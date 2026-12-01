# Hardware & cabling

| Gear | Role | Connection |
|---|---|---|
| PC (Ryzen 7 5700X3D, 32 GB, ASUS ROG STRIX B550-A) | Runs everything | — |
| Audio interface (planned: MOTU M4) | Low-latency in/out via ASIO | USB to a **rear** port (front USB-C on the case is not wired) |
| Sennheiser HD 560 S | Monitoring (open-back, 120 Ω) | Interface headphone out (6.35 mm) |
| BOSS Katana-110 Bass | Bass amp + tone | Bass → amp input, **XLR out → interface input 1/2** |
| USB mic | Discord / calls / voice | USB |

## Signal chain

```
Bass ──jack──▶ Katana-110 Bass ──XLR (balanced out)──▶ Interface in 1/2 ──▶ scsynth / DAW
                    │
                    └── speaker (stays on)

scsynth / DAW ──▶ Interface ──▶ HD 560 S
```

## Settings that matter

- **Katana balanced out switch**: `DIRECT` = clean bass signal, `PRE` = the amp's tone and effects
  (not affected by the master volume), `POST` = after the master volume.
- **Interface input for the amp**: phantom power (**48V**) **off**. Start with the gain low;
  the amp's line-level output is much hotter than a mic.
- **Monitoring while playing**: use the interface's direct monitoring / blend so you hear the bass
  with no delay, and Tidal through the computer.
- **Katana Bluetooth** (BT-DUAL) is fine for the BOSS Tone Studio app and for streaming backing audio.
  It is *not* used for the recording path (it's compressed and laggy, and it only sends audio to the amp).
- **Katana USB (USB-B)**: needs the BOSS Katana Bass driver. Only needed for BOSS Tone Studio on the PC
  or for recording directly from the amp.

## Cables

| Cable | For |
|---|---|
| XLR female → male (e.g. sssnake SK233 / SM6BK) | Katana balanced out → interface |
| 6.35 mm instrument cable | Bass → Katana |
| USB (included with the interface) | Interface → PC |
| *(optional)* USB-A → USB-B | Katana → PC (Tone Studio) |
