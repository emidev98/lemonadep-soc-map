#!/bin/bash
# battery_logger.sh — host-side resilient logger: 25 s cadence, outage-aware
# Output: ./battery.csv; requires ADB_PORT and one connected device
# status legend: 2=Charging 3=Discharging 4=NotCharging 5=Full
OUT="${2:-./battery.csv}"
echo "epoch,capacity,voltage_uV,current_uA,charge_full,charge_full_design,charge_counter,temp_decic,status,chip_soc,fcc_oplus,soh_oplus,rm_oplus,cycle_oplus,cell1_uV,cell2_uV,i2c_volt_str,i2c_soc,i2c_soh,i2c_fcc,i2c_nac,i2c_rm,i2c_ccyc,i2c_flags" > "$OUT"

ROW_PFX='/data/local/tmp/_row.sh'

cat > /tmp/_make_row.sh <<'EOS'
#!/system/bin/sh
# emits one CSV row (no newline safety needed)
PS=/sys/class/power_supply/battery
OC=/sys/class/oplus_chg/battery
T=/system/bin/i2ctransfer
RW(){ $T -f -y 8 w1@0x55 $1 r2 2>/dev/null | tail -n1; }
dec(){ set -- $1; if [ $# -lt 2 ]; then echo "?"; return; fi
  lo=$(echo "$1"|sed 's/^0[xX]//'|tr 'A-F' 'a-f'); hi=$(echo "$2"|sed 's/^0[xX]//'|tr 'A-F' 'a-f')
  case "$lo$hi" in *[!0-9a-f]*) echo "?"; return;; esac
  printf '%d' $(( 0x$lo + 0x$hi*256 ));
}
sgn(){ v=$1; if [ "$v" = "?" ]; then echo "?"; return; fi
  if [ $v -gt 32767 ]; then printf '%d' $(( v - 65536 )); else printf '%d' $v; fi }
g(){ cat "$1" 2>/dev/null || echo "?"; }
EPOCH=$(date +%s)
CAP=$(g $PS/capacity); VOL=$(g $PS/voltage_now); CUR=$(g $PS/current_now)
CFULL=$(g $PS/charge_full); CDES=$(g $PS/charge_full_design); CCN=$(g $PS/charge_counter)
TMP=$(g $PS/temp); STAT=$(g $PS/status)
CS=$(g $OC/chip_soc); FO=$(g $OC/battery_fcc); SH=$(g $OC/battery_soh)
RO=$(g $OC/battery_rm); CY=$(g $OC/cycle_count)
C1=$(g $OC/voltage_now_cell1); C2=$(g $OC/voltage_now_cell2)
IV=$(dec "$(RW 0x08)"); IS=$(dec "$(RW 0x2c)"); IH=$(dec "$(RW 0x2e)")
IF=$(dec "$(RW 0x12)"); IN=$(sgn $(dec "$(RW 0x0c)")); IR=$(dec "$(RW 0x10)")
IC=$(dec "$(RW 0x2a)"); IL=$(dec "$(RW 0x0a)")
echo "$EPOCH,$CAP,$VOL,$CUR,$CFULL,$CDES,$CCN,$TMP,$STAT,$CS,$FO,$SH,$RO,$CY,$C1,$C2,$IV,$IS,$IH,$IF,$IN,$IR,$IC,$IL"
EOS
adb push /tmp/_make_row.sh /data/local/tmp/_row.sh >/dev/null
adb shell su -c 'chmod 755 /data/local/tmp/_row.sh' >/dev/null

FETCH='su -c sh /data/local/tmp/_row.sh'
DOWN=0
while true; do
  if adb get-state 2>/dev/null | grep -q device; then
    ROW=$(adb shell $FETCH 2>/dev/null | tr -d '\r')
    if [ -n "$ROW" ]; then
      echo "$ROW" >> "$OUT"
      DOWN=0
    else
      DOWN=$((DOWN+1)); echo "$(date +%s),LOGGER_GAP($DOWN)" >> "$OUT.gaps" 2>/dev/null
    fi
  else
    DOWN=$((DOWN+1))
    echo "$(date +%s),NO_DEVICE($DOWN)" >> "$OUT.gaps" 2>/dev/null
    sleep 20
    adb connect 192.168.178.48:${ADB_PORT} >/dev/null 2>&1 || true
  fi
  sleep 25
done
