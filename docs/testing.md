# Testing

Use the logger in `tools/battery_logger.sh` (25 s, triple-source). The key checks are the
bottom of the curve, not the top.

## Preconditions

- boot hash equals the flashed v5 image;
- `capacity == chip_soc` after reboot; no daemon/app;
- screen behavior and load recorded in the run notes.

## Benchmark acceptance

1. Charge to 100 %, hold >60 s (full debounce).
2. Unplug, screen on, sustained CPU/GPU load ~0.8–0.9 A.
3. At gauge 10 the map must take over (display ~2), then fall to 0 by raw 3.31 V.
4. The phone may reset at 0–2; record the last sample, the reset reason and the cells.
5. Restart on charger; verify no stuck latch/daemon.

Pass: the last displayed value is 0–2, not 34 or 55, and the map engaged at gauge 10.

## Screen-on acceptance

Same at ~0.2 A: the map may show 4→1; the pin may not be reached if the reset comes above
3.31 V, so a 1 % death is acceptable if the map engaged and counted.

## Charge acceptance

From ~5 %, charging must rise monotonically overall, reach 100 %, hold >60 s and set Full.
Expect a pull-down toward the gauge in the first minutes (charger gate).

## Log columns

`epoch, capacity, voltage_uV, current_uA, charge_full, charge_full_design, charge_counter,
temp_decic, status, chip_soc, fcc_oplus, soh_oplus, rm_oplus, cycle_oplus, cell1_uV,
cell2_uV, i2c_volt_str, i2c_soc, i2c_soh, i2c_fcc, i2c_nac, i2c_rm, i2c_ccyc, i2c_flags`.

`voltage_uV` is the max cell; `i2c_volt_str` is the two-cell string; `current_uA` is mA;
`temp_decic` is 0.1 °C.

The 25 s cadence can miss the final 0→reset step; the last row may be 1 while the user saw 0.
