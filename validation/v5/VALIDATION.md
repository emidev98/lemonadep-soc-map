# Validation 13 — Path C, final one-line check of M1–M3

Validator: same independent validator. 2026-11-30 11:20 CET. Host-only, no device work.

## Verdict

**READY** — no mismatch remains.

## Check

1. **M1.** Header (`README.md:3-4`) now reads "v5 is flashed, readback-verified and booted …
   live `boot_a` `7e7fd55a…`, saved as `data/boot_a_v5.img`"; §4a (`:370`) repeats the state and
   the boot hash; §8.2 (`:561`) requires the repacked boot to hash to `7e7fd55a…` before writing;
   §13 lists `boot_a_v5.img` as **live** and `boot_a_v4.img` as superseded. The file exists,
   hashes to `7e7fd55a…`, is 201,326,592 B, and is row 3 of `CHECKSUM.txt` (16 rows, all 16
   verify, rc=0). No "not yet flashed" string survives.
2. **M2.** §4a (`:371-373`): "Under light load the map can still rise when it takes over
   (10 → ~18 at idle, 3.70 V) and again on unplug at gauge ≤10 … a one-off per takeover".
   The sim assertion is scoped — `assert lag[1] < lag[0]` now carries "soc 10 at 0.86 A … (at
   idle the OCV is higher and the display can rise)" and the scenario comment names the load.
3. **M3.** §8.3 gained the charge-gate bullet: the map is blocked by `charger_exist`, the
   display falls toward the gauge at ~1 point/40 s (15 → 5 in ~7 min) before climbing, "not a
   fault during the charge test".
4. **Code unchanged.** `cave.bin` `9ca3c542…`, `kernel_image_patched.bin` `42ba1b08…`, gate
   `#99`, literal 3350, cave 308 B, 1 stp/1 ldp/1 reset. A fresh `replay_v5.sh` run reproduces
   `42ba1b08…` byte-identically (42 asserted regions, literal checked). Change-log items 27-29
   record M1-M3.
5. Sim still passes (`source == cave True`, `PASS`), and the v5 values (11 → 9 at soc 10 at
   0.86 A, floor 2, 0 at the pin) are unchanged.

Nothing else outstanding; §8.3/§8.4, the §4 table and §14 all remain consistent with the v5
gate.

## Acceptance test (unchanged)

1. 0.86 A discharge: display leaves the gauge near 10 %, sits at 2 % near 3.35 V, ends at 0 % via
   the pin before the reset.
2. Idle discharge: the documented 10 → ~18 takeover rise, then the countdown to 0 at 3.35 V.
3. Plug in at ~5 %: the documented fall toward the gauge (~7 min), then climb; `Full` at 100 %
   within ~60 s.
4. Rollback: `dd` `/data/local/tmp/boot_a_orig.img`, `sync`, `blockdev --flushbufs`, hash, reboot.
