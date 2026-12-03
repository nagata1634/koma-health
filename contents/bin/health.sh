#!/bin/sh
# SPDX-FileCopyrightText: 2026 nagata1634
# SPDX-License-Identifier: MIT
# 手元の値を読むだけ。1 行に 1 つ:
#   bat 名前 % 状態 種類 / cpu ミリ度 / load 忙しい合計 全体合計 / mem 全体kB 使えるkB / disk 場所 全体kB 空きkB / net 受信B 送信B
# load と net は起動からの累計。差分（使用率・速さ）は駒の側で前回との差をとる
S="${KOMA_SYS:-/sys}"
P="${KOMA_PROC:-/proc}"
# CPU の使用率の元: 1 行目 cpu の合計と、休み（idle + iowait）を除いた分
awk '$1 == "cpu" { t = 0; for (i = 2; i <= NF; i++) t += $i; printf "load\t%d\t%d\n", t - $5 - $6, t; exit }' "$P/stat" 2>/dev/null
awk '/^MemTotal:/ { t = $2 } /^MemAvailable:/ { a = $2 } END { if (t) printf "mem\t%d\t%d\n", t, a }' "$P/meminfo" 2>/dev/null
# ディスク: 自分のファイルの置き場（Fedora Atomic などは / が読み取り専用で常に 100% なので見ない）
df -P -k "${KOMA_DISK:-$HOME}" 2>/dev/null | awk 'NR == 2 { printf "disk\t%s\t%d\t%d\n", $6, $2, $4 }'
# ネット: 実際の機器だけ（コンテナ・VPN などの仮の機器は /virtual/ の下にあり、同じ通信を二重に数えてしまう）を足す。
# 実際の機器が 1 つも無い（コンテナや仮想機の中）ときだけ、lo 以外の仮の機器を足す
net() {
  rx=0; tx=0; nets=0
  for n in "$S"/class/net/*; do
    [ -e "$n/statistics/rx_bytes" ] && [ "${n##*/}" != lo ] || continue
    case "$(readlink -f "$n")" in */virtual/*) [ "$1" = virtual ] || continue ;; *) [ "$1" = real ] || continue ;; esac
    rx=$((rx + $(cat "$n/statistics/rx_bytes"))); tx=$((tx + $(cat "$n/statistics/tx_bytes"))); nets=1
  done
  [ $nets = 1 ] && printf 'net\t%s\t%s\n' "$rx" "$tx"
}
net real || net virtual
for p in "$S"/class/power_supply/*; do
  [ "$(cat "$p/type" 2>/dev/null)" = Battery ] || continue
  c=$(cat "$p/capacity" 2>/dev/null) || continue
  k=system; [ "$(cat "$p/scope" 2>/dev/null)" = Device ] && k=device
  n=$(basename "$p"); [ $k = device ] && n=$(cat "$p/model_name" 2>/dev/null || echo "$n")
  printf 'bat\t%s\t%s\t%s\t%s\n' "$n" "$c" "$(cat "$p/status" 2>/dev/null)" "$k"
done
# CPU: よくある部品を順に探し、無ければ何も出さない
for want in coretemp:Package k10temp:Tctl zenpower:Tdie cpu_thermal: thinkpad:CPU; do
  for h in "$S"/class/hwmon/hwmon*; do
    [ "$(cat "$h/name" 2>/dev/null)" = "${want%%:*}" ] || continue
    for t in "$h"/temp*_input; do
      case "$(cat "${t%_input}_label" 2>/dev/null)" in "${want#*:}"*) v=$(cat "$t" 2>/dev/null) && [ -n "$v" ] && { printf 'cpu\t%s\n' "$v"; exit 0; } ;; esac
    done
  done
done
exit 0
