# Data

Selected discharge-only slices of the three patched runs. Only battery/system data; no
account, contact, message or app-account data.

| File | Patch | Condition |
|---|---|---|
| `v3_screenon.csv` | v3 (gate <99, empty 3300) | screen on, ~210 mA |
| `v4_benchmark.csv` | v4 (empty 3350, entry at gauge 0) | benchmark, ~860 mA |
| `v5_benchmark.csv` | v5 (entry at gauge ≤10) | benchmark, ~853 mA |

`state/` holds one masked state snapshot and the v5 boot verification.

## Columns

`epoch, capacity, voltage_uV, current_uA, charge_full, charge_full_design, charge_counter,
temp_decic, status, chip_soc, fcc_oplus, soh_oplus, rm_oplus, cycle_oplus, cell1_uV,
cell2_uV, i2c_volt_str, i2c_soc, i2c_soh, i2c_fcc, i2c_nac, i2c_rm, i2c_ccyc, i2c_flags`.

- `voltage_uV` is the **max cell**; `i2c_volt_str` is the two-cell string.
- `current_uA` is actually mA in this driver; `temp_decic` is 0.1 °C.
- `fcc/rm/nac` are per-cell; the OPlus fields are the string-doubled values.
- 25 s cadence; the logger can miss a final 0→reset step, so the last row may be 1 while the
  user saw 0.

The columns and thresholds are documented in `docs/testing.md`.
