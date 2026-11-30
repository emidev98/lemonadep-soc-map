# Install

Two routes: source build (`docs/build.md`) or the exact-build cave (`cave/`). Both replace
the kernel member of `boot_a`; the ramdisk must be preserved so Magisk survives.

> Before writing: back up `boot_a` to the host and to `/data/local/tmp`, verify its hash, and
> have USB fastboot available. A bad kernel needs fastboot.

## Preflight

```bash
S=192.168.178.48:<port>
adb -s $S shell 'su -c id; getprop ro.boot.slot_suffix; dumpsys battery \
  | grep -E "level|status"; df -h /data'
adb -s $S exec-out su -c 'dd if=/dev/block/by-name/boot_a bs=1M 2>/dev/null' \
  > boot_a_orig.img
sha256sum boot_a_orig.img     # expect 16307bf4… on this build
adb -s $S push boot_a_orig.img /data/local/tmp/boot_a_orig.img
```

Confirm the current boot hash matches `docs/device.md`; if not, the patch/cave offsets are for
another build.

## Repack (cave route)

```bash
adb -s $S push kernel_image_patched.bin /data/local/tmp/newkernel
adb -s $S shell 'su -c "set -e
  cd /data/local/tmp && rm -rf rp && mkdir rp && cd rp
  dd if=/dev/block/by-name/boot_a of=boot.img bs=1M
  /data/adb/magisk/magiskboot unpack boot.img
  cp ../newkernel kernel
  /data/adb/magisk/magiskboot repack boot.img new-boot.img
  sha256sum new-boot.img"'
```

Re-unpack `new-boot.img` in a second directory and compare:

- `kernel` hash equals the patched `Image`;
- `ramdisk.cpio` hash equals the original ramdisk;
- header sizes match the original.

## Write and verify

```bash
adb -s $S shell 'su -c "set -e
  cd /data/local/tmp/rp
  dd if=new-boot.img of=/dev/block/by-name/boot_a bs=1M
  sync
  blockdev --flushbufs /dev/block/by-name/boot_a
  dd if=/dev/block/by-name/boot_a bs=1M of=readback.img
  sync
  cmp new-boot.img readback.img && echo OK"'
```

Only then reboot. Watch the first boot over USB if possible.

## Source route

If you built `Image`: Magisk-patch the new boot image or replace the kernel member of your
Magisk-patched boot, then follow the same write/verify steps. Do not flash the stock
LineageOS boot raw — you would lose root unless you re-apply Magisk.

## First boot and acceptance

- `uname -r` unchanged; `su -c id` works; slot `_a`;
- live `boot_a` readback equals the flashed image;
- at gauge 0 and ~3.70 V the display must be ~18–20 and count down; the 3.31 V pin gives 0;
- charge from ~5 % must rise normally and reach 100 % with a >60 s hold.

If the device does not boot, use `docs/rollback.md`.
