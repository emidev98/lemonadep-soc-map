# Alternatives explored

Both were researched and independently validated; neither is in this repository as the
shipped fix.

## Gauge DataFlash calibration (blocked)

The gauge accepts a DataFlash write into its buffer and computes the correct checksum, but
nothing persists across a SoC reboot:

- 18 raw write shapes, 3 subcommand triggers, FullAccess/unseal sequences and a clean reboot;
- `0x4400`/`0x4500` remain byte-identical to the pre-images (`00…`, checksums `0xBB/0xBA`);
- `TermVoltage` is `0x0000` at both mirrors; the 0 is FCC exhaustion, not a voltage comparator;
- the only untried lever is unbinding the driver (PMIC watchdog reset, ~40 min hands-on).

A no-op write-back of `0x4500` is the gate for any future attempt. The pre-images and the
full procedure are in the lab artifacts, not here.

## Framework/daemon remap (viable, no flash)

`/sys/class/oplus_chg/battery/capacity` is writable by root and the write latches
(`soc_debug_mode`) until reboot. A root daemon can map the reserve and poke `call_mode` so the
framework follows within 2 s. It is display-only and reversible, but needs a `service.d`
daemon and has no kernel-level integration. It is a reasonable choice if flashing is not
desired.

## Why the driver patch

- no daemon, no app, no framework hook;
- the display mapping lives where `ui_soc` is produced;
- the kernel already owns the pin and shutdown;
- it is a small, auditable diff with a runtime switch in the source variant.

The trade is a boot flash, a stale-offset fallback and per-ROM reapplication.
