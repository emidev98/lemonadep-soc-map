# Problem

## Original symptom

After a DIY battery swap, the percentage fell from 100 % to 1 % in roughly 20–30 minutes,
then stayed at 1 % for hours while the phone remained usable. The behavior survived a ROM
reinstall, so the UI/app layer was not the cause.

## Captured before the patch

- Gauge design full capacity 4,440 mAh; learned full capacity **457 mAh/cell** (914 mAh string, ~10 % of design).
- SoH register ~1 %; `NAC` −17 mAh; `charge_full` 914,000 µAh.
- At full: cell 1 4.37 V, cell 2 4.09 V (280 mV imbalance).
- On discharge the gauge collapsed from 76 % to 0 in **5.5 minutes** at UI 100, then the UI
  fell at ~1 %/minute to 19 % and the phone died there. Cells at death: 4.03 / 3.82 V.
- A later idle cycle reached 1 % after 83 h 42 m and then held 1 % for **6 h 47 m** before
  shutdown at 3.291 V cell 2.

## Mechanism

The pack is an aftermarket BLP827 with a Sinowealth clone gauge and a weak, high-resistance
cell 2. The gauge only learns the top ~1.23 Ah of the ~1.4 Ah usable window and declares 0 %
while cell 2 is still around 3.7 V. The vendor driver then clamps the UI at 1 % from the
gauge zero down to its 3.31 V pin, which for this pack is most of the reserve.

The pack is not faulty enough to replace immediately, but the gauge cannot see the bottom.
The fix is to make the UI count that bottom reserve instead of hiding it at 1 %.

## Numbers that matter

| Quantity | Value |
|---|---|
| Design capacity | 4.44 Ah |
| Gauge learned capacity | ~1.23 Ah/cell |
| Delivered per full benchmark | 1.26–1.39 Ah |
| Pack usable | ~1.4 Ah |
| Rest imbalance | 291–304 mV |
| Peak loaded imbalance | 593 mV |
| PMIC reset | ~3.28–3.38 V cell 2, load/temperature dependent |

A genuine pack would still be the only way to increase runtime; this patch only fixes what
the phone reports while the pack is being used.
