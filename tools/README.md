# Tools

- `verify_boot.sh expected.img readback.img` — host compare/checksum, prints `VERIFY_OK`.
- `repack_on_device.sh /data/local/tmp/newkernel [workdir]` — phone-side `magiskboot` repack,
  preserving the current ramdisk. Run with `su`.
- `battery_logger.sh` — 25 s triple-source logger. Needs `ADB_PORT` and a single connected
  device; output to `./battery.csv` or the second argument. It pushes `/data/local/tmp/_row.sh`.
- `mdns_adb_port.py <ip>` — unicast mDNS query that returns the current wireless-debugging
  connect port when the usual scan fails.

The logger reads the OPlus sysfs and gauge registers over root; `current_now` is mA,
`voltage_uV` is the max cell, `i2c_volt_str` is the two-cell string.

Stop it with `pkill -f '[b]attery-logger.sh'`; the bracket avoids killing the parent shell.
