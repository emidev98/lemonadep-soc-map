# Changelog

## v5 — 2026-11-30
- Entry at gauge SOC ≤10 instead of exactly 0 (`chip->soc <= 10` / `cmp #10`).
- Result: benchmark displayed 4→1→observed 0, no 34/55 cliff. Last log row 1 because the
  reset came above the pin and between samples.
- Gate `#99`, empty 3350, pin 3.31, WLS/charger gates, full debounce unchanged.

## v4 — 2026-11-30
- Empty literal raised from 3300 to 3350 to reach 0 before the reset.
- Failed: entry still required gauge 0; the gauge stopped at 5 during a benchmark and the
  phone died at UI 34.

## v3 — 2026-11-30
- Gate `#99`: map enters below 100 %, 100 % still skips the block so the full-charge debounce
  survives.
- Screen-on cycle: gauge 0 at UI 8, map 8→1, reset at 1 %/3.324 V.

## v2 — 2026-11-29
- Gate `#101` (always enter). Fixed the 55 plateau but zeroed `cnt` at 100 % every call,
  making the 12-sample full-charge debounce unreachable.

## v1 — 2026-11-29
- First applied version: map entry below 21 % UI, empty 3300.
- Benchmark: gauge 0 at UI 55 was missed by the gate; display held 55 for 9 min and only
  showed 0 at 2.976 V. Phone still died at 0.

## Research baseline
- Gauge learned 457 mAh/cell, SoH ~1, UI 100→19 in 92 min, death at 19.
- Reset + IT_ENABLE raised FCC; pre-patch idle cycle showed a 6 h 47 m 1 % plateau.
