# Validation 12 — Path C v5 (map entry at gauge ≤10)

Validator: same independent validator. 2026-11-30 10:55–11:15 CET. Device
`192.168.178.48:38345`, root, read-only (one `boot_a` sha256; kptr left at 2; 38–45 %
charging). No reboot.

## Verdict

**READY-WITH-CORRECTIONS** — the code change is correct, but the report still says v5 is
"not yet flashed" while it is the live kernel, and the v5 boot copy is missing from `data/`.

## Results

1. **Code — PASS.** Source predicate `chip->soc <= 10 && chip->batt_volt_min > 2500`
   (`patch:99-102`); cave `0x1479d38: 7100287f cmp w3,#0xa` + `0x1479d3c: 540006cc b.gt keep`
   (skips to `keep`), replacing `cbnz w3,keep`. Gate `#99` (`1f 8d 01 71`), literal `3350`
   (`0x1479e38: 16 0d 00 00`), `>2500 mV` guard and the 3310 mV pin path unchanged.
2. **Sim — PASS.** `parity_sim.py` now models the entry (`soc > 10` → keep) and passes:
   `lag outputs [11, 9, 6, 4, 2, 2, 0, 0]`, soc 11 keeps, soc 10 maps, floor 2, pin 0,
   `source == cave True`. v4 benchmark facts verified from the log/analysis: last row UI 34,
   chip 5, cell 2 3.286 V at 0.908 A, gauge never reached 0, `PMIC_WD` reset — and the pin was
   indeed discarded by the `soc > 0` keep.
3. **Charging safety — PASS.** `!charger_exist` and the WLS guard still gate the map, so the
   10 % entry cannot fire on a charger or a pad. Two unexplored side effects: M2, M3.
4. **Identity — PASS with one gap (M1).** `replay_v5.sh` reproduces
   `kernel_image_patched.bin` `42ba1b08246cc41d8448e8ef0af84a0f5a0d8c66eedb054fbcdddf06b57e3a34`
   byte-identically (42 assertion-checked regions, literal verified). Cave 308 B in the 756 B
   hole, one `stp` (word 0), one `ldp` (word 70), one reset store (`0x1479e20`), anchor store
   `0x1479dec`. Live `boot_a` = `7e7fd55a…` (v5 is flashed). `CHECKSUM.txt` 15/15 OK.
   §4 diff table, §3, §8.2 and §14 all carry v5.
5. **Report accuracy — see M1–M3.**

## Mismatches

1. **MEDIUM — v5 is flashed but the report says it is not, and its boot copy is missing.**
   Header (`README.md:3`) and §4a (`:368`) both say "generated here, not yet flashed"; the live
   slot has read `7e7fd55a…` since 10:40 (`battery-logs/phase5/c_flash_v5.sh`,
   `PHASE5_C_APPLICATION.md` records the write and the readback), and §13 (`:8`) still calls
   `boot_a_v4.img` the "live" boot. `data/boot_a_v5.img` does not exist and there is no
   `7e7fd55a` anywhere in the README or `CHECKSUM.txt`, so the flashed build cannot be compared
   or restored from the artifact set. Correction: status → "v5 flashed, readback-verified,
   booted", §4a likewise, add `boot_a_v5.img` (`7e7fd55a…`) to `data/` and `CHECKSUM.txt`, mark
   `boot_a_v4.img` superseded, and reference the boot hash in §8.2 next to the kernel hash.
2. **LOW — the light-load rise at gauge 10 is undocumented and the sim's "no jump up" is
   load-specific.** At 3.70 V idle and gauge 10 the map yields 18 (cap 20) against a previous
   display of 11, i.e. a +7 rise when the map takes over (and again on unplug at gauge ≤10).
   The `lag[1] < lag[0]` assertion only holds at 0.86 A. §4a's "the 1→8 rise at gauge 0
   disappears" is true but reads as if no rise remains. Correction: one sentence in §4a —
   "under light load the display can rise to the OCV value when the map takes over (10→~18 at
   idle); it then counts down" — and scope the sim comment to the benchmark load.
3. **LOW — a plug-in at gauge ≤10 makes the display fall while charging.** With the map blocked
   by `charger_exist`, the ordinary charge branch decrements `ui_soc` toward `smooth_soc` at
   `SOC_SYNC_DOWN_RATE_40S` (one point per ~40 s), e.g. 15 → 5 over ~7 min after plugging in at
   gauge 5. Amplified by v5 (the map can leave a higher `ui_soc`), not new. Correction: one
   sentence in §8.3 so the behaviour is not read as a fault during the charge test.

## Acceptance test

1. 0.86 A discharge: the display must leave the gauge around 10 %, sit at 2 % near 3.35 V, and
   end at 0 % via the pin at raw < 3.31 V before the reset (the v4 failure case).
2. Idle discharge: expect the 10→~18 rise at gauge 10, then the countdown to 0 at 3.35 V.
3. Plug in at ~5 %: expect the display to fall toward the gauge for several minutes, then climb;
   `Full` at 100 % within ~60 s (gate check).
4. Rollback unchanged: `dd` `/data/local/tmp/boot_a_orig.img`, `sync`, `blockdev --flushbufs`,
   hash, reboot.

## Coverage

Re-read: README (header, §3, §4, §4a, §8.2-§8.4, §13, §14, change log), patch predicate, cave
bytes and disassembly, `replay_v5.sh`, `parity_sim.py`, v4 benchmark CSV/analysis, phase-5
application note, CHECKSUM. Re-ran: replay + hash compare, structural counts, sim, live
partition hash. Not run: a discharge.
