# Run measurements

All names/conditions are in `data/README.md`. Short spans are within one sample (25 s).

| Run | Patch | Load | Runtime | Delivered | Peak temp | Gauge 0 | UI at gauge 0 | Death UI | Death cell 2 |
|---|---|---|---|---|---|---|---|---|---|
| pre-fix, 23 Nov | none, FCC 457 | ~0.36 A | 1 h 32 m to 19 % | ~0.55 Ah | 54 °C | 5.5 min at UI 100 | 100 | **19** | 3.815 V |
| post-reset, 24 Nov | none, FCC 1,320 | ~0.5 A | 4 h 19 m to 0 | ~1.3 Ah | — | — | — | **0** | — |
| idle, 28 Nov | none | 15 mA | 83 h 42 m to 1 | ~1.3 Ah | 25 °C | — | — | **1** | 3.291 V |
| v1, 29 Nov | gate <21 | 839 mA | 1 h 39 m | 1.39 Ah | 46.8 °C | UI 55 | 55 | **0** at 2.976 V | 2.976 V |
| v3, 30 Nov | gate <99, empty 3300 | 210 mA | 6 h 11 m | 1.30 Ah | 33.4 °C | UI 8 | 8 | **1** | 3.324 V |
| v4, 30 Nov | gate <99, empty 3350, gauge 0 | 860 mA | 1 h 36 m | 1.26 Ah | 41.3 °C | never (5) | — | **34** | 3.286 V |
| v5, 30 Nov | gate <99, empty 3350, gauge ≤10 | 853 mA | 1 h 31 m | 1.31 Ah | 33.9 °C | never (5) | — | **0 observed, log 1** | 3.384 V |

## Notes

- The pre-fix run delivered only ~0.55 Ah against a 4.44 Ah design; the gauge fiction was the
  limit, not the pack.
- The post-reset run reached 0 but with a 1 h 53 m plateau.
- The idle run shows what the pack can do with low load: 83 h to 1 %, then 6 h 47 m at 1 %.
- v1 held 55 for the entire reserve and only displayed 0 at 2.976 V; it delivered the most
  but showed the least.
- v3 was the first correct low-gauge map but died at 1 % because the reset was above the pin.
- v4 required gauge 0 exactly; the gauge stopped at 5 and the phone died at 34 %.
- v5 takes over at gauge 10, shows 4→1, and the user observed 0 before the reset; the 25 s
  logger's last row is 1 at 3.384 V.

The reset voltage moved with temperature and load (2.976 V at 46.8 °C, 3.286 V at 41.3 °C,
3.384 V at 33.9 °C). The 3.31 V pin is not always reached.
