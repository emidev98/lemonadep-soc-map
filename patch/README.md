# Source patch

`0001-oplus-chg-reserve-soc-map.patch` applies to
`LineageOS/android_kernel_oneplus_sm8350` at commit
`c156e7c9a5149ba1d6007c4fabc4584afc49cf78`.

```bash
git fetch --depth 1 origin c156e7c9a5149ba1d6007c4fabc4584afc49cf78
git checkout FETCH_HEAD
git am 0001-oplus-chg-reserve-soc-map.patch
patch -p1 --dry-run < 0001-oplus-chg-reserve-soc-map.patch   # alternative check
```

It touches only `drivers/power/oplus_chg/oplus_charger.c` and adds three module parameters:
`soc_map_enable` (default 1), `soc_map_vfull` (3720), `soc_map_ptop` (20). `SOC_MAP_VEMPTY`
(3350), `SOC_MAP_R_MOHM` (150) and `SOC_MAP_SLACK` (2) are compile-time defines.

For a different pack, tune the parameters or set `soc_map_enable=0`. `SOC_MAP_VEMPTY` is not a
parameter yet; that is the obvious next cleanup.

Build: `docs/build.md`.
