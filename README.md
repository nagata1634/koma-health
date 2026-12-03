# Koma Health

**Made for [koma](https://github.com/nagata1634/koma)** — a grid desktop for KDE Plasma 6 — and also works on its own
as an ordinary Plasma widget.

Battery level and CPU temperature, read from the PC itself. Nothing is sent anywhere.

![Koma Health](store/gallery.png)

Sizes on the koma grid: 1×1, 2×2, 4×2, 6×2, 2×4 (columns × rows). On a normal desktop, resize it freely.

- CPU temperature from `coretemp`, `k10temp`, `zenpower`, `cpu_thermal` or `thinkpad` (first found).
- Settings: when to warn — hot (default 85 °C) and low battery (default 20 %).

日本語は下にあります（[日本語](#日本語)）

## Install

KDE Store: right-click the desktop → Add or Manage Widgets… → Get New Widgets… → search “Koma Health”.
Or download the `.plasmoid` from [Releases](../../releases): `kpackagetool6 -t Plasma/Applet -i koma-health-1.0.plasmoid`.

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

バッテリーの残りと CPU の温度。PC の中から読むだけで、どこにも送りません。

koma のマス目での大きさ: 1×1, 2×2, 4×2, 6×2, 2×4（列×行）。普通のデスクトップでは自由な大きさで使えます。

- CPU の温度は `coretemp`・`k10temp`・`zenpower`・`cpu_thermal`・`thinkpad` の最初に見つかったもの
- 設定: 知らせる境目（熱い＝はじめ 85℃、電池が少ない＝はじめ 20%）

入れ方: デスクトップを右クリック →「ウィジェットを追加・管理」→「新しいウィジェットを入手」で「Koma Health」を探す。
[リリース](../../releases)の `.plasmoid` を `kpackagetool6 -t Plasma/Applet -i` で入れても同じです。

作る・試す: 隣に koma を置き（`git clone https://github.com/nagata1634/koma ../koma`）、`./build.sh` → `../koma/koma try .`。試験は `bash test_health.sh`。

許諾: MIT。個人の趣味なので、返事は遅いことがあります。
