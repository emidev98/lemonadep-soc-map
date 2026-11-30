# Limitations and honest edges

This is a pack-specific display correction for one build. Read before installing.

## The 0 % is a policy point, not a chemical empty

The map reaches 0 at 3350 mV OCV and the stock pin forces 0 at 3.31 V raw. The phone resets
around 3.28–3.38 V depending on load and temperature. On cool or moderate runs the reset can
arrive **above** the pin: the display then dies at **1 %**, not 0. The last 0→reset step can
also fall between the 25 s samples.

## Idle runtime cost

At true idle the map reaches 0 up to **35–50 min** before the reset. The phone then shuts at
0 % (the framework shutdown is immediate, <25 s observed) instead of using that reserve. At
0.86 A the cost is seconds to a minute.

## Non-monotonic takeover

At idle the map can jump **up** at takeover (10→~18 %) because the gauge zeroes high in
voltage while the UI is already lower. At gauge ≤10 an unplug can repeat it. It is a one-off
per takeover, not a repeating step.

## Charging from ≤10 %

The charger gate keeps the map off while plugged in. The normal charge path pulls the display
toward the gauge at ~1 point/40 s (15→5 in ~7 min at gauge 5) before it climbs. Amplified by
v5, not new, not a fault.

## The 20 % reserve is a compilation target

The 3720/3350/20 values fit a ~1.4 Ah clone with ~300–590 mV imbalance. A healthy 4.44 Ah
pack zeroes higher and may prefer `soc_map_enable=0` or different parameters. The binary cave
has fixed values and **no runtime switch**.

## Binary cave

- Valid only for kernel `Image` `c60993cc…` and boot `16307bf4…`.
- Any ROM/kernel update changes offsets, the cave return target and the `bl` to
  `oplus_chg_is_wls_present`; re-derive from the new image.
- No sysfs kill switch; rollback is `dd`/fastboot.
- The cave calls a cross-function address (`0xcfa36c`); a wrong target crashes or gates
  garbage.

## Build

- clang `r596125` is not publicly available; a source build is behaviour-equivalent, not
  byte-identical.
- The source patch changes `SOC_MAP_VEMPTY` at compile time; making it a module parameter is
  an obvious future improvement.
- `LOCALVERSION` must be pinned for vendor module loading.

## Pack

- The patch does not increase capacity; the pack is ~30 % of design.
- Cell 2 remains weak and hot under load; a genuine pack is the only runtime fix.
- The `battery_soh` fields disagree (chip ~61 vs OPlus ~30); neither is used by the map.

## What is not covered

- Other OnePlus models, other kernels, other packs.
- Charging behavior under VOOC, wireless charging, long-term reliability.
- Framework UI/daemon alternatives.
