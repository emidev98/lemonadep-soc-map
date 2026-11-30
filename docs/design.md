# Design

The patch changes only the discharge display path of `oplus_chg_update_ui_soc()`.

## Conditions

The map runs only when **all** of these hold:

- discharging: `batt_exist`, no `charger_exist`, no wireless charging;
- gauge SOC `chip->soc <= 10`;
- cell-min `batt_volt_min > 2500` mV (dead-gauge guard).

On wired or wireless charging the original path runs. At 100 % the patch block is skipped
entirely, so `cnt`/batt-full debounce is untouched.

## Mapping

Let `R = 150 mΩ` (measured 120–300 mΩ):

```
ocv     = batt_volt_min + icharging * R / 1_000_000     // icharging µA, + on discharge
pct     = (ocv - 3350) * 20 / (3720 - 3350)             // 20 % at 3720 mV, 0 at 3350
raw_pct = (batt_volt_min - 3350) * 20 / 370
pct     = min(pct, raw_pct + 2)                          // raw cap, 2-point slack
```

The IR term removes most load sag; the raw cap ensures the number cannot stay high if the
cell is already low. The 2-point slack keeps a small display above the true cut.

## Monotonic anchor

`chip->soc_load` (offset 4472) is otherwise written once per boot. It is reused as
`0x10000 | (last + 1)`: bit 16 is a valid flag, the low half stores the last value.
A stale RTC percentage has no bit 16 and is ignored. The anchor is cleared when the map is
left, so a later takeover can start from the current reserve instead of a stale low value.

## Final 0

The stock pin `oplus_chg_soc_reduce_slow_when_1()` at 3.31 V is kept as the hard 0 trigger.
When it fires, the output is forced to 0 even if the map still has 1–2 points. The 3350 mV
empty normally reaches 0 first; the pin is the backstop.

## Gate at 99 %

The stock code only runs the 1 % block when `ui_soc < 2`; its first instruction is `cnt = 0`.
Running it always would kill the 12-sample full-charge debounce. The gate is therefore
`ui_soc < 99` (skip exactly 100). At 99 and below the block runs; the cave `keep`s the old
value above gauge 10.

## Binary cave

The driver is built into `boot.img`, so the shipped build replaces one store with a branch
to a 308-byte cave in a zero `.text` hole:

| site | stock | v5 |
|---|---|---|
| `0xcfbac8` gate | `1f 05 00 71` | `1f 8d 01 71` (`cmp w8,#99`) |
| `0xcfbb5c` store | `68 6e 11 b9` | `6c f8 1d 14` (`b 0x1479d0c`) |
| `0x1479d0c` | 756 zero bytes | 308-byte cave |

The cave saves `x29/x30`, parks the pin result in `w29`, calls
`oplus_chg_is_wls_present()` at `0xcfa36c`, performs the checks/map above, restores the frame,
stores the new `ui_soc` and branches back to `0xcfbb60`. The empty literal (3350) lives in
the cave.

The cave is exact-build only. The source patch has a runtime `soc_map_enable`; the binary
does not.

## Source patch

`patch/0001-oplus-chg-reserve-soc-map.patch` implements the same logic in C, with module
parameters `soc_map_enable`, `soc_map_vfull` (3720), `soc_map_ptop` (20), and defines
`SOC_MAP_VEMPTY` 3350, `SOC_MAP_R_MOHM` 150, `SOC_MAP_SLACK` 2. It uses a file-static anchor
instead of `soc_load`.

The two implementations are kept behaviourally identical and covered by a parity simulator in
`cave/`.
