# Building the source patch

The patch applies to the exact commit in `docs/device.md`. A build is not byte-reproducible:
clang `r596125` (the build compiler) is not in current AOSP prebuilts; use the closest or the
LineageOS-pinned clang. Behaviour is compiler-independent, bytes are not.

```bash
git clone --filter=blob:none --no-checkout \
  https://github.com/LineageOS/android_kernel_oneplus_sm8350
cd android_kernel_oneplus_sm8350
git fetch --depth 1 origin c156e7c9a5149ba1d6007c4fabc4584afc49cf78
git checkout FETCH_HEAD
git am /path/to/0001-oplus-chg-reserve-soc-map.patch

export ARCH=arm64 LLVM=1 LLVM_IAS=1
export PATH="$CLANG/bin:$PATH"
mkdir out
make O=out vendor/lahaina-qgki_defconfig
zcat /path/to/device-config.gz > out/.config
make O=out olddefconfig
# pin the release string used by module loading
scripts/config --file out/.config -d LOCALVERSION_AUTO
scripts/config --file out/.config --set-str LOCALVERSION -gc156e7c9a514
make -j"$(nproc)" O=out Image
```

Get `device-config.gz` from `/proc/config.gz` on the running build (sha256 `b3d7639a…`).

Verify before repacking:

```bash
nm out/vmlinux | grep -w oplus_chg_reserve_ui_soc
make O=out kernelrelease        # must end in -gc156e7c9a514
aarch64-linux-gnu-objdump -d out/vmlinux \
  --disassemble=oplus_chg_update_ui_soc | grep -c 'cmp.*#0x63\|reserve ui_soc'
ls -l out/arch/arm64/boot/Image   # ~41 MB
```

The source patch adds `soc_map_enable`, `soc_map_vfull` (3720) and `soc_map_ptop` (20).
`SOC_MAP_VEMPTY` (3350) is compile-time. For a different pack, change the defaults or the
define.

## Exact-build cave route

If the toolchain cannot be reproduced, use `cave/`. It produces a patched `Image` for the
stock sha `c60993cc…` only. Offsets change with every kernel build.
