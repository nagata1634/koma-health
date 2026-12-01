#!/bin/sh
# SPDX-FileCopyrightText: 2026 nagata1634
# SPDX-License-Identifier: MIT
# 電池と CPU 温度を読むだけ。1 行に 1 つ: 「bat 名前 % 状態 種類」「cpu ミリ度」
S="${KOMA_SYS:-/sys}"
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
