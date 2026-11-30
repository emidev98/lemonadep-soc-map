# Device / build

| Item | Value |
|---|---|
| Device | OnePlus 9 Pro `LE2123` / `lemonadep` |
| Build | LineageOS 24.0, Android 17, `CP2A.260605.016`, patch 2026-11 |
| Kernel | `5.4.302-qgki-gc156e7c9a514` |
| Source | `LineageOS/android_kernel_oneplus_sm8350` @ `c156e7c9a5149ba1d6007c4fabc4584afc49cf78` |
| Config | vendor `lahaina-qgki_defconfig`, device `/proc/config.gz` sha256 `b3d7639a…` |
| Slot | `_a` (A/B), `boot_b` holds an identical kernel with a different ramdisk |
| Root | Magisk Alpha 31.1-alpha, `su` = `/product/bin/su`, context `u:r:magisk:s0` |
| Bootloader | unlocked; `ro.boot.flash.locked=1`, `verifiedbootstate=green`, cmdline `orange` |
| vbmeta | `vbmeta_a/b` Flags 3 (verification + hashtree disabled) |
| Stock kernel | `Image` sha256 `c60993cc7cfb10cbbee26bc6e07384b11be859006d999f1619ef9cf987547ca6` |

The build fingerprint deliberately looks OxygenOS-flavoured; that is the usual
PlayIntegrityFork/TrickyStore fingerprint spoof, not a different ROM.

## Serial

The runtime kernel cmdline (supplied by the bootloader) contains
`androidboot.serialno=<SERIAL>`. The boot image header cmdline is empty and the kernel
`Image` contains no serial, so the Release boot/kernel assets do not carry the serial.

## Gauge

- `i2c-8 @0x55`, driver `bq27541-battery` (oplus), chip answers a bq28z610-style MAC.
- DataFlash identifies `BLP827`, `LION`, `Sinowealth`; the chip is a ZY0603-class clone.
- It is unsealed; the Security block is overwritten by the vendor.
- The vendor driver is built into the kernel (`CONFIG_OPLUS_CHG=y`), not a module.

## Research environment

- Network ADB only; the port rotates on reboot.
- The 25 s logger and the analysis scripts are in `tools/` and `data/`.
- The phone carried a cloned pack, not a genuine BLP827.
