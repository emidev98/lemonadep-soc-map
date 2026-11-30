# Exact-build cave

For the build in `docs/device.md` only.

| Item | Hash |
|---|---|
| stock kernel `Image` | `c60993cc7cfb10cbbee26bc6e07384b11be859006d999f1619ef9cf987547ca6` |
| stock `boot_a` | `16307bf4ba888a9630e75f8b716adcda33b7161fef366620ad6e213960b88ecd` |
| v5 patched kernel | `42ba1b08246cc41d8448e8ef0af84a0f5a0d8c66eedb054fbcdddf06b57e3a34` |
| v5 boot | `7e7fd55a51e48e462c37f678da366059fa4265e91d0428b12a0e03f1d5e544b3` |

The cave is 308 bytes in a 756-byte zero `.text` hole at `0x1479d0c`. It is reached by
replacing `0xcfbb5c` (`str w8,[x19,#4460]`) with `b 0x1479d0c`, and the gate at `0xcfbac8`
becomes `cmp w8,#99`. No runtime switch; rollback is a boot restore.

## Build and replay

Requires `aarch64-linux-gnu-as/objcopy/nm`.

```bash
cd cave
./build_cave.sh                       # produces cave.bin
cp /path/to/stock/kernel_image.bin .
./replay_v5.sh                        # writes kernel_image_patched.bin
sha256sum kernel_image_patched.bin    # 42ba1b08…
```

`replay_v5.sh` asserts the stock gate/store bytes, the empty hole and the 3350 literal, and
refuses to write outside the three regions.

`disasm_v5_sites.txt` and `disasm_v5_cave.txt` are the annotated layout. Any other kernel
build needs the offsets and the `bl` target (`0xcfa36c`) re-derived.
