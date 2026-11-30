# Rollback

The source patch has a runtime switch: `echo 0 > /sys/module/oplus_chg/parameters/soc_map_enable`.
The binary cave has **no** switch; rollback is a boot restore.

## From Android

```bash
adb push boot_a_orig.img /data/local/tmp/boot_a_orig.img
adb shell su -c 'dd if=/data/local/tmp/boot_a_orig.img of=/dev/block/by-name/boot_a bs=1M; sync'
adb reboot
```

Verify the backup hash first (`16307bf4…` on this build).

## From fastboot

```bash
fastboot getvar current-slot        # must be a
fastboot flash boot_a boot_a_orig.img
fastboot reboot
```

Slot `_b` also holds the same stock kernel; `fastboot --set-active=b` is an alternative if
`getvar unlocked` says the bootloader is unlocked. Do not re-lock.

## Bootloop

1. Hold Volume-Down through the splash for Magisk safe mode; if ADB returns, write the backup
   or `soc_map_enable=0` (source build).
2. USB fastboot: flash `boot_a_orig.img`.
3. Last resort: dirty-flash the matching LineageOS boot image, then re-apply Magisk.

Keep `boot_a_orig.img` on the host and on `/data/local/tmp` until the next release is tested.
A ROM OTA replaces the boot image; the old backup is only valid for the old build.
