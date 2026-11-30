# The pack this was tuned on

- Aftermarket “BLP827”, 2S, design 4.44 Ah, real usable ~1.4 Ah.
- Clone Sinowealth/ZY0603 gauge, unsealed, vendor-default constants.
- Chip SoH ~61 %, OPlus health ~30 %, gauge full capacity ~1.23 Ah/cell.
- Rest imbalance 291–304 mV; loaded 300–590 mV; cell 2 weak.
- Pack resistance ~120–300 mΩ; peak benchmark 1.1–1.2 A, 41–47 °C.
- The charger is cell-1-limited; the reset is cell-2-limited.

The 20 % reserve and 3350 mV empty are calibrated to this window. A healthy 4.44 Ah pack
will zero at a higher voltage and show a different reserve; set `soc_map_enable=0` or retune
`soc_map_vfull`/`soc_map_ptop` (source build) for it.

The binary cave has fixed 3720/3350/20 values and no switch.

## What this pack is not

- It is not a genuine BLP827; its DataFlash and Security block are vendor-programmed.
- The cycle count (91–97) is the gauge’s stored value, not proof of cell cycles.
- The measured usable capacity is ~30 % of design; the gauge is not the only limit, the
  imbalance is.

Replacing the pack with a genuine one is the only way to gain runtime; the patch only makes
the remaining percentage honest.
