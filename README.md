# Koma Health

**Made for [koma](https://github.com/nagata1634/koma)** — a grid desktop for KDE Plasma 6 — and also works on its own
as an ordinary Plasma widget.

Battery, CPU temperature and load, memory use, free disk space and network speed, read from the PC itself. Nothing is sent anywhere.

![Koma Health](store/gallery.png)

Every size (columns × rows on the koma grid):

![Every size](store/sizes/sizes.png)

Sizes on the koma grid: 1×1, 2×2, 4×2, 6×2, 2×4, 4×4 (columns × rows). Small sizes show battery and temperature,
4×2 four values, 6×2 and 2×4 all six, 4×4 all six plus a graph of temperature and load over the last 15 minutes. On a normal desktop, resize it freely.

- CPU temperature from `coretemp`, `k10temp`, `zenpower`, `cpu_thermal` or `thinkpad` (first found).
- Disk: the file system of your home folder (on Fedora Atomic and similar, `/` is read-only and always full).
- Network: real network devices only (VPNs and container bridges would count the same traffic twice).
- Settings: when to warn — hot (default 85 °C) and low battery (default 20 %).

日本語は下にあります（[日本語](#日本語)）

## Install

KDE Store: right-click the desktop → Add or Manage Widgets… → Get New Widgets… → search “Koma Health”.
Or download the `.plasmoid` from [Releases](../../releases): `kpackagetool6 -t Plasma/Applet -i koma-health-1.1.plasmoid`.

## Develop

```sh
git clone https://github.com/nagata1634/koma ../koma   # once: koma's tools and grid math
./build.sh                      # refresh the copies (core.js)
../koma/koma try .              # try it in a window
../koma/koma check .            # lint
../koma/koma pack . dist        # make the .plasmoid
```
Tests: `bash test_health.sh`. The rules every piece follows: [PIECES.md](https://github.com/nagata1634/koma/blob/main/PIECES.md).

License: MIT. A hobby project; replies may be slow.

---

## 日本語

# コマの調子

**[koma](https://github.com/nagata1634/koma)（KDE Plasma 6 のマス目のデスクトップ）のための駒**です。koma が無くても、普通の Plasma のウィジェットとして動きます。

電池・CPU の温度と使用率・メモリの使用・ディスクの空き・ネットの速さ。PC の中から読むだけで、どこにも送りません。

koma のマス目での大きさ: 1×1, 2×2, 4×2, 6×2, 2×4, 4×4（列×行）。小さい大きさは電池と温度、4×2 は 4 つ、6×2・2×4 は 6 つ全部、4×4 は 6 つと、この 15 分の温度と使用率の線。普通のデスクトップでは自由な大きさで使えます。

![大きさごとの見え方](store/sizes/sizes.png)

- CPU の温度は `coretemp`・`k10temp`・`zenpower`・`cpu_thermal`・`thinkpad` の最初に見つかったもの
- ディスク: 自分のフォルダ（ホーム）のある場所（Fedora Atomic などでは / が読み取り専用で常に満杯のため）
- ネット: 実際の機器だけ（VPN やコンテナの仮の機器は同じ通信を二重に数えるため）
- 設定: 知らせる境目（熱い＝はじめ 85℃、電池が少ない＝はじめ 20%）

入れ方: デスクトップを右クリック →「ウィジェットを追加・管理」→「新しいウィジェットを入手」で「Koma Health」を探す。
[リリース](../../releases)の `.plasmoid` を `kpackagetool6 -t Plasma/Applet -i` で入れても同じです。

作る・試す: 隣に koma を置き（`git clone https://github.com/nagata1634/koma ../koma`）、`./build.sh` → `../koma/koma try .`。試験は `bash test_health.sh`。

許諾: MIT。個人の趣味なので、返事は遅いことがあります。
