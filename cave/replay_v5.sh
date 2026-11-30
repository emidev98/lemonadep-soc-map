#!/bin/sh
# Rebuild kernel_image_patched.bin (v5) from the stock kernel Image.
# The literals travel inside cave.bin, so only the gate, the store branch and
# the cave payload are written.  Aborts unless every site holds stock bytes.
set -e
cd "$(dirname "$0")"
python3 - <<'EOF'
import hashlib
d = bytearray(open('kernel_image.bin', 'rb').read())
assert d[0xcfbac8:0xcfbacc] == bytes.fromhex('1f050071'), 'gate not stock'
assert d[0xcfbb5c:0xcfbb60] == bytes.fromhex('686e11b9'), 'store not stock'
assert d[0x1479d0c:0x1479d0c + 308] == b'\0' * 308, 'hole not empty'
d[0xcfbac9] = 0x8d          # cmp w8,#99
d[0xcfbaca] = 0x01
d[0xcfbb5c:0xcfbb60] = bytes.fromhex('6cf81d14')
d[0x1479d0c:0x1479d0c + 308] = open('cave.bin', 'rb').read()
open('kernel_image_patched.bin', 'wb').write(d)
print(hashlib.sha256(d).hexdigest())

a = open('kernel_image.bin', 'rb').read()
i, regions = 0, []
while i < len(a):
    if a[i] != d[i]:
        j = i
        while j < len(a) and a[j] != d[j]:
            j += 1
        regions.append((i, j))
        i = j
    else:
        i += 1
outside = [hex(s) for s, e in regions if not (0xcfbac8 <= s < 0xcfbb60)
           and not (0x1479d0c <= s < 0x1479e40)]
assert not outside, outside
assert int.from_bytes(d[0x1479e38:0x1479e3c], 'little') == 3350
print('regions', len(regions), 'literal ok')
EOF
