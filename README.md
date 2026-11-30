# lemonadep-soc-map

A small kernel patch for the OnePlus 9 Pro (`lemonadep`, LE2123) on LineageOS 24 that makes
the battery percentage show the last reserve instead of collapsing or stalling at 1 %.

**Status:** v5, applied on 2026-11-30 to a LineageOS 24 build, kernel
`5.4.302-qgki-gc156e7c9a514`. This is a **display mapping** fix, not a capacity increase.

> Flashing `boot` carries bootloop risk. Back up `boot_a` and have USB fastboot available
> before installing. See `docs/install.md` and `docs/rollback.md`.

## Why this exists

The phone has an aftermarket BLP827 pack with a clone fuel gauge and ~300–590 mV cell
imbalance. The gauge learned only ~1.23 Ah of the real ~1.4 Ah and reports 0 % at
3.70–3.47 V, while the phone really resets at ~3.3 V. The stock vendor driver pins the UI at
1 % for that unseen reserve, for minutes to hours.

Observed before the patch: 100→19 % in 92 min, then death at 19 %; later 100→1 % in minutes,
then a multi-hour 1 % plateau. This repository maps the unseen reserve over the bottom of the
UI and lets the existing 3.31 V pin end it at 0.

## What the patch changes

Only `drivers/power/oplus_chg/oplus_charger.c`, function `oplus_chg_update_ui_soc()`:

- when discharging at gauge SOC ≤10, the displayed level follows cell-2 **OCV**
  (IR-compensated) over 20 % → 0 %, instead of the gauge;
- the raw cell voltage caps the result so load sag cannot hold the number high;
- a monotonic anchor prevents the value from rising during the countdown;
- the existing 3.31 V pin remains the hard 0 % trigger;
- 100 % still skips the block, so the full-charge debounce is untouched;
- wireless charging and wired charging keep the original path.

The source diff is primary (`patch/`). A byte-exact `Image` cave is included for this build
only (`cave/`), because the driver is built into the boot image.

## Device and build

| Item | Value |
|---|---|
| Device | OnePlus 9 Pro LE2123 / `lemonadep` |
| ROM | LineageOS 24.0, Android 17, build `CP2A.260605.016` |
| Kernel | `5.4.302-qgki-gc156e7c9a514` |
| Source commit | `c156e7c9a5149ba1d6007c4fabc4584afc49cf78` |
| Slot | `_a` (A/B) |
| Root | Magisk Alpha, ramdisk preserved by the repack |
| vbmeta | verification + hashtree disabled (Flags 3) |

`docs/device.md` has the details.

## Install

Read `docs/build.md` to build the `Image`, `docs/install.md` to repack and flash,
`docs/rollback.md` before writing. The short form:

```bash
# build the source patch, Magisk-patch the boot, or use the exact-build cave
# verify readback, then reboot
```

The [v5 Release](https://github.com/emidev98/lemonadep-soc-map/releases/tag/v5) holds the images; hashes are in `artifacts/`. They are not in git.

## Limitations

- On some loads the phone resets **above** the 3.31 V pin and the display dies at **1 %**;
  the 25 s sampler may miss the final 0→reset step.
- At idle the map reaches 0 about **35–50 min** before the reset.
- The map can **rise** on takeover at idle (10→~18) and again on unplug at gauge ≤10.
- Plugging in at gauge ≤10 pulls the display toward the gauge for a few minutes.
- The 20 % reserve is tuned to this ~1.4 Ah clone. A healthy 4.44 Ah pack needs different
  parameters or the map disabled.
- The binary cave has **no runtime switch**; rollback is a boot restore.
- A ROM OTA overwrites the patch; offsets and the `bl` to `oplus_chg_is_wls_present` must be re-derived.

Full text: `docs/limitations.md`.

## Evidence

`docs/measurements.md` compares the runs, including the failed v1 (55 % plateau), v2 (full
debounce broken), and v4 (death at 34 %). `data/` has selected masked CSVs;
`validation/v5/` is the independent review of the shipped code.

## Version history

| Version | Change | Result |
|---|---|---|
| v1 | map entry below 21 % UI | died at 0 but held 55 for 9 min |
| v2 | entry always | fixed 55, broke the 100 % full debounce |
| v3 | entry below 99 % | full debounce fixed; died at 1 % |
| v4 | empty 3350 mV | gauge stopped at 5; died at 34 % |
| **v5** | entry at gauge ≤10 | map 4→1→0, observed 0; died at 1 % in the log |

## Repository map

| Path | Content |
|---|---|
| `docs/` | problem, design, device, pack, build, install, rollback, limits, tests |
| `patch/` | GPL source diff against the pinned commit |
| `cave/` | exact-build cave, builder, replay, disassembly |
| `tools/` | verify/repack wrapper, logger, mDNS port helper |
| `data/` | selected masked run CSVs and state |
| `validation/` | independent validation of v5 |
| `artifacts/` | Release asset list and SHA256SUMS |

Start with `docs/design.md` if you only want to understand the mechanism.

## License

Everything in this repository is **GPL-2.0** (`LICENSE`). Attribution in `NOTICE`.
