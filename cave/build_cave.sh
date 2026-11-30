#!/bin/sh
# Assemble data/cave.S and fix up the return branch to 0xcfbb60.
# The branch is PC-relative and its position depends on the code length, so it is
# assembled as a placeholder and rewritten here from the symbol table.
set -e
cd "$(dirname "$0")"
CAVE_BASE=0x1479d0c
WLS_TARGET=0xcfa36c
RET_TARGET=0xcfbb60

aarch64-linux-gnu-as -o cave.o cave.S
aarch64-linux-gnu-objcopy -O binary cave.o cave.bin

# bl and b are PC-relative and the cave is assembled at address 0, so both are
# emitted as placeholders and resolved here from the symbol table.
for pair in "wls_call:0x94000000:$WLS_TARGET:bl" "ret:0x14000000:$RET_TARGET:b"; do
    lab=${pair%%:*}; rest=${pair#*:}
    opc=${rest%%:*}; rest=${rest#*:}
    tgt=${rest%%:*}; what=${rest##*:}
    off=$(aarch64-linux-gnu-nm cave.o | awk -v l="$lab" '$3==l{print $1}')
    [ -n "$off" ] || { echo "no $lab label" >&2; exit 1; }
    python3 - "$CAVE_BASE" "$tgt" "0x$off" "$opc" "$what" <<'EOF'
import struct, sys
base, tgt, off, opc, what = int(sys.argv[1],16), int(sys.argv[2],16), int(sys.argv[3],16), int(sys.argv[4],16), sys.argv[5]
d = bytearray(open('cave.bin','rb').read())
pc = base + off
delta = tgt - pc
assert delta % 4 == 0 and -0x8000000 <= delta // 4 < 0x8000000, hex(delta)
word = opc | ((delta // 4) & 0x3FFFFFF)
d[off:off+4] = struct.pack('<I', word)
open('cave.bin','wb').write(bytes(d))
print("%s at %#x -> %#x : %#010x" % (what, pc, tgt, word))
EOF
done
sha256sum cave.bin
