# Artifacts

Binaries are **not** in git. They are attached to the [v5 Release](https://github.com/emidev98/lemonadep-soc-map/releases/tag/v5):

| Asset | sha256 |
|---|---|
| `boot_a_stock.img` | `16307bf4ba888a9630e75f8b716adcda33b7161fef366620ad6e213960b88ecd` |
| `boot_a_v5.img` | `7e7fd55a51e48e462c37f678da366059fa4265e91d0428b12a0e03f1d5e544b3` |
| `kernel_image_stock.bin` | `c60993cc7cfb10cbbee26bc6e07384b11be859006d999f1619ef9cf987547ca6` |
| `kernel_image_patched_v5.bin` | `42ba1b08246cc41d8448e8ef0af84a0f5a0d8c66eedb054fbcdddf06b57e3a34` |
| `cave.bin` | `9ca3c542…` (reproducible) |

`SHA256SUMS` has the exact lines. Verify before use:

```bash
sha256sum -c SHA256SUMS
```

The stock files are for the build in `docs/device.md`. `boot_a_stock.img` is the rollback for
that build, not for an OTA.
