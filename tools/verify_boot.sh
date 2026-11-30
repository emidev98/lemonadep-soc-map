#!/bin/sh
# Compare a freshly read-back partition with the image that was supposed to be written.
# Usage: verify_boot.sh expected.img readback.img
set -e
[ "$#" -eq 2 ] || { echo "usage: $0 expected.img readback.img" >&2; exit 2; }
cmp "$1" "$2"
sha256sum "$1" "$2"
echo VERIFY_OK
