#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"; T="$(mktemp -d)"; export KOMA_SYS="$T"; run() { sh contents/bin/health.sh; }; has() { grep -qP "$1" <<< "$(run)"; }; count() { grep -c "$1" <<< "$(run)" || true; }
[ -z "$(run)" ]
p() { mkdir -p "$T/class/power_supply/$1"; printf '%s\n' "$2" > "$T/class/power_supply/$1/type"; [ -z "${3:-}" ] || echo "$3" > "$T/class/power_supply/$1/capacity"; [ -z "${4:-}" ] || echo "$4" > "$T/class/power_supply/$1/status"; }
p AC Mains; p BAT0 Battery 77 Discharging; p hid Battery 40 Discharging; echo Device > "$T/class/power_supply/hid/scope"; echo "Mouse X" > "$T/class/power_supply/hid/model_name"; p BAT9 Battery
h() { mkdir -p "$T/class/hwmon/$1"; echo "$2" > "$T/class/hwmon/$1/name"; echo "$3" > "$T/class/hwmon/$1/temp1_label"; echo "$4" > "$T/class/hwmon/$1/temp1_input"; }
h hwmon0 nvme Composite 42000; [ "$(count ^cpu)" = 0 ]
h hwmon1 thinkpad CPU 50000; has '^cpu\t50000$'; h hwmon2 coretemp "Package id 0" 61000; has '^cpu\t61000$'; [ "$(count ^cpu)" = 1 ]
[ "$(count ^bat)" = 2 ]; has '^bat\tBAT0\t77\tDischarging\tsystem$'; has '^bat\tMouse X\t40\tDischarging\tdevice$'; echo "調子の試験 合格"
