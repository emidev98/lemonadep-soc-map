# Validation

The v5 code was reviewed independently against the running build and the source patch. Two
files are kept:

- `v5/VALIDATION-code.md` — code/site/parity review.
- `v5/VALIDATION.md` — final state/artifact review, verdict READY.

The review checked the gate (`#99`), the `soc <= 10` entry, the empty literal, the cave
frame, the parity simulator, the live `boot_a` hash, the replay from stock, the source diff,
and the report against the run CSVs.
