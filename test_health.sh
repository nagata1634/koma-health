#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"; T="$(mktemp -d)"; export KOMA_SYS="$T" KOMA_PROC="$T/proc" KOMA_DISK="$T/none"; run() { sh contents/bin/health.sh; }; has() { grep -qP "$1" <<< "$(run)"; }; count() { grep -c "$1" <<< "$(run)" || true; }
[ -z "$(run)" ]
p() { mkdir -p "$T/class/power_supply/$1"; printf '%s\n' "$2" > "$T/class/power_supply/$1/type"; [ -z "${3:-}" ] || echo "$3" > "$T/class/power_supply/$1/capacity"; [ -z "${4:-}" ] || echo "$4" > "$T/class/power_supply/$1/status"; }
p AC Mains; p BAT0 Battery 77 Discharging; p hid Battery 40 Discharging; echo Device > "$T/class/power_supply/hid/scope"; echo "Mouse X" > "$T/class/power_supply/hid/model_name"; p BAT9 Battery
h() { mkdir -p "$T/class/hwmon/$1"; echo "$2" > "$T/class/hwmon/$1/name"; echo "$3" > "$T/class/hwmon/$1/temp1_label"; echo "$4" > "$T/class/hwmon/$1/temp1_input"; }
h hwmon0 nvme Composite 42000; [ "$(count ^cpu)" = 0 ]
h hwmon1 thinkpad CPU 50000; has '^cpu\t50000$'; h hwmon2 coretemp "Package id 0" 61000; has '^cpu\t61000$'; [ "$(count ^cpu)" = 1 ]
[ "$(count ^bat)" = 2 ]; has '^bat\tBAT0\t77\tDischarging\tsystem$'; has '^bat\tMouse X\t40\tDischarging\tdevice$'; 
# CPU の使用率・メモリ・ディスク・ネット（仮の機器は数えない）
mkdir -p "$T/proc"; echo "cpu  100 0 50 800 50 0 0 0 0 0" > "$T/proc/stat"; echo "cpu0 1 2 3 4" >> "$T/proc/stat"; has '^load\t150\t1000$'
printf 'MemTotal:       16000 kB\nMemFree:         1000 kB\nMemAvailable:    4000 kB\n' > "$T/proc/meminfo"; has '^mem\t16000\t4000$'
export KOMA_DISK="$T"; has '^disk\t/\S*\t\d+\t\d+$'
nic() { mkdir -p "$T/$1/statistics"; echo "$2" > "$T/$1/statistics/rx_bytes"; echo "$3" > "$T/$1/statistics/tx_bytes"; ln -s "$T/$1" "$T/class/net/$(basename "$1")"; }
mkdir -p "$T/class/net"; [ "$(count ^net)" = 0 ]
nic devices/virtual/net/lo 99999 99999; [ "$(count ^net)" = 0 ]; nic devices/virtual/net/tap0 7 8; has '^net\t7\t8$'
nic devices/pci/eth0 1000 200; nic devices/pci/wlan0 30 4; has '^net\t1030\t204$'
echo "調子の試験 合格"
