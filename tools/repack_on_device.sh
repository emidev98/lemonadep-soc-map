#!/system/bin/sh
# Run on the phone with su. Replace the kernel member of the current boot_a and repack.
# Usage: repack_on_device.sh /data/local/tmp/newkernel [workdir]
set -e
B=/data/adb/magisk/magiskboot
NEW=${1:-/data/local/tmp/newkernel}
W=${2:-/data/local/tmp/rp}
rm -rf "$W"; mkdir -p "$W"; cd "$W"
dd if=/dev/block/by-name/boot_a of=boot.img bs=1M 2>/dev/null
$B unpack boot.img
cp "$NEW" kernel
$B repack boot.img new-boot.img
sha256sum new-boot.img
ls -l boot.img new-boot.img
