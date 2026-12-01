#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"; T="$(mktemp -d)"; export KOMA_SYS="$T"; run() { sh contents/bin/health.sh; }
[ -z "$(run)" ]
p() { mkdir -p "$T/class/power_supply/$1"; printf '%s\n' "$2" > "$T/class/power_supply/$1/type"; [ -z "${3:-}" ] || echo "$3" > "$T/class/power_supply/$1/capacity"; [ -z "${4:-}" ] || echo "$4" > "$T/class/power_supply/$1/status"; }
p AC Mains; p BAT0 Battery 77 Discharging; p hid Battery 40 Discharging; echo Device > "$T/class/power_supply/hid/scope"; echo "Mouse X" > "$T/class/power_supply/hid/model_name"; p BAT9 Battery
h() { mkdir -p "$T/class/hwmon/$1"; echo "$2" > "$T/class/hwmon/$1/name"; echo "$3" > "$T/class/hwmon/$1/temp1_label"; echo "$4" > "$T/class/hwmon/$1/temp1_input"; }
h hwmon0 nvme Composite 42000; [ "$(run | grep -c ^cpu)" = 0 ] || exit 1
h hwmon1 thinkpad CPU 50000; run | grep -qP '^cpu\t50000$'; h hwmon2 coretemp "Package id 0" 61000; run | grep -qP '^cpu\t61000$'; [ "$(run | grep -c ^cpu)" = 1 ]
[ "$(run | grep -c ^bat)" = 2 ]; run | grep -qP '^bat\tBAT0\t77\tDischarging\tsystem$'; run | grep -qP '^bat\tMouse X\t40\tDischarging\tdevice$'; echo "調子の試験 合格"
