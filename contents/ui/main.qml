// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 調子の駒: 電池・CPU の温度と使用率・メモリ・ディスクの空き・ネットの速さ。手元の値を読むだけ（外へは何も送らない）
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "code/core.js" as Core

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property var batteries: [] // [{name, percent, status, kind}]
    property real cpu: -1      // 温度 ℃
    property real load: -1     // 使用率 %
    property var mem: null     // {total, avail} kB
    property var disk: null    // {mount, total, free} kB
    property real down: -1     // 受信 B/s
    property real up: -1       // 送信 B/s
    property var history: []     // 温度（開いている間だけ、5 秒ごと 15 分）
    property var loadHistory: [] // 使用率（同じ）
    property var last: null      // 前回の累計 {load, total, rx, tx, at}
    readonly property int keep: 180
    readonly property var main: batteries.find(b => b.kind === "system") ?? null
    readonly property var devices: batteries.filter(b => b.kind === "device")
    readonly property bool hot: cpu >= Plasmoid.configuration.hot
    function low(b) { return b && b.percent <= Plasmoid.configuration.low && b.status !== "Charging" }
    function statusText(s) { return ({ Charging: i18n("充電中"), Discharging: i18n("電池で使用中"), Full: i18n("満充電"), "Not charging": i18n("電源につないでいる") })[s] ?? "" }
    function batteryIcon(b) { return "battery-" + ("00" + Math.round(b.percent / 10) * 10).slice(-3) + (b.status === "Charging" ? "-charging" : "") }
    function size(kb) { const g = kb / 1048576; return g >= 10 ? Math.round(g) + " GB" : g.toFixed(1) + " GB" }
    function rate(b) { return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : Math.round(b / 1024) + " KB/s" }

    // 出せる値を大事な順に（読めない物は出さない）
    readonly property var gauges: {
        const g = []
        if (main) g.push({ icon: batteryIcon(main), value: main.percent + "%", note: statusText(main.status), warn: low(main) })
        if (cpu >= 0) g.push({ icon: hot ? "temperature-warm" : "temperature-normal", value: cpu + "°", note: i18n("CPU の温度"), warn: hot })
        if (load >= 0) g.push({ icon: "cpu", value: Math.round(load) + "%", note: i18n("CPU の使用率"), warn: false })
        if (mem) g.push({ icon: "memory", value: Math.round(100 * (1 - mem.avail / mem.total)) + "%", note: i18n("メモリの使用"), warn: mem.avail / mem.total < 0.1 })
        if (disk) g.push({ icon: "drive-harddisk", value: size(disk.free), note: i18n("ディスクの空き"), warn: disk.free / disk.total < 0.1 })
        if (down >= 0) g.push({ icon: "network-connect", value: "↓" + rate(down), note: i18n("↑%1 送信", rate(up)), warn: false })
        return g
    }

    readonly property string command: "sh '" + Qt.resolvedUrl("../bin/health.sh").toString().replace("file://", "").replace(/'/g, "'\\''") + "'"
    P5Support.DataSource {
        engine: "executable"
        interval: 5000
        connectedSources: [root.command]
        onNewData: (source, result) => {
            const bats = []
            let t = -1, now = { at: Date.now() }, mem = null, disk = null
            for (const line of String(result.stdout).split("\n")) {
                const p = line.split("\t")
                if (p[0] === "bat" && /^\d+$/.test(p[2])) bats.push({ name: p[1], percent: Number(p[2]), status: p[3], kind: p[4] })
                if (p[0] === "cpu" && /^-?\d+$/.test(p[1])) t = Math.round(Number(p[1]) / 1000)
                if (p[0] === "load") { now.load = Number(p[1]); now.total = Number(p[2]) }
                if (p[0] === "mem" && Number(p[1]) > 0) mem = { total: Number(p[1]), avail: Number(p[2]) }
                if (p[0] === "disk" && Number(p[2]) > 0) disk = { mount: p[1], total: Number(p[2]), free: Number(p[3]) }
                if (p[0] === "net") { now.rx = Number(p[1]); now.tx = Number(p[2]) }
            }
            const was = root.last
            if (was && now.total > was.total) root.load = Math.max(0, Math.min(100, 100 * (now.load - was.load) / (now.total - was.total)))
            if (was && now.rx >= was.rx && now.tx >= was.tx && now.at > was.at) { root.down = (now.rx - was.rx) * 1000 / (now.at - was.at); root.up = (now.tx - was.tx) * 1000 / (now.at - was.at) }
            if (now.rx === undefined) root.down = root.up = -1
            root.last = now
            root.batteries = bats
            root.cpu = t
            root.mem = mem
            root.disk = disk
            if (t >= 0) root.history = root.history.concat([t]).slice(-root.keep)
            if (root.load >= 0) root.loadHistory = root.loadHistory.concat([root.load]).slice(-root.keep)
        }
    }

    // 絵と数字を横に並べ、上下の真ん中にそろえる。数字が入りきらなければ字を小さくする
    component Gauge: Item {
        id: gauge
        property string icon
        property string value
        property string note
        property bool warn: false
        readonly property real side: Math.max(Kirigami.Units.iconSizes.small, Math.min(height * 0.7, width * 0.3, Kirigami.Units.gridUnit * 3.5))
        readonly property real gap: Kirigami.Units.smallSpacing * 2
        TextMetrics { id: metrics; font.pixelSize: 100; font.weight: Font.DemiBold; text: gauge.value }
        readonly property real px: Math.max(8, Math.min(Math.round(side * 0.8), Math.floor(100 * (width - side - gap) / Math.max(1, metrics.advanceWidth))))
        RowLayout {
            anchors.centerIn: parent
            width: Math.min(parent.width, implicitWidth)
            spacing: gauge.gap
            Kirigami.Icon { source: gauge.icon; Layout.preferredWidth: gauge.side; Layout.preferredHeight: gauge.side; Layout.alignment: Qt.AlignVCenter }
            ColumnLayout {
                Layout.alignment: Qt.AlignVCenter
                Layout.maximumWidth: gauge.width - gauge.side - gauge.gap
                spacing: 0
                PC.Label { text: gauge.value; font.pixelSize: gauge.px; font.weight: Font.DemiBold; color: gauge.warn ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor }
                PC.Label { visible: gauge.note !== "" && gauge.height > Kirigami.Units.gridUnit * 3; Layout.maximumWidth: gauge.width - gauge.side - gauge.gap; elide: Text.ElideRight; text: gauge.note; font: Kirigami.Theme.smallFont; opacity: 0.75 }
            }
        }
    }

    fullRepresentation: Item {
        id: full
        readonly property real gu: Kirigami.Units.gridUnit
        Layout.preferredWidth: gu * 12
        Layout.preferredHeight: gu * 6
        Layout.minimumWidth: gu * 6
        Layout.minimumHeight: gu * 3
        // 大きさは 6 種（最大は無し）。最小・小=電池と温度 / 中=4 つ / 横長・縦長=6 つ（縦長は 1 列） / 大=6 つと、温度と使用率の線・機器の電池
        readonly property string size: Core.sizeName(width, height)
        readonly property int count: ({ tiny: 2, small: 2, medium: 4 })[size] ?? 6
        readonly property int columns: ({ tiny: 1, small: 1, medium: 2, tall: 1 })[size] ?? 3
        PC.Label { anchors.centerIn: parent; visible: root.gauges.length === 0; text: i18n("読める値がありません") }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            spacing: Kirigami.Units.smallSpacing
            GridLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                Layout.preferredHeight: 3
                columns: full.columns
                rowSpacing: 0
                columnSpacing: Kirigami.Units.largeSpacing
                Repeater {
                    model: root.gauges.slice(0, full.count)
                    Gauge {
                        required property var modelData
                        Layout.fillWidth: true; Layout.fillHeight: true
                        Layout.preferredWidth: 1; Layout.preferredHeight: 1
                        icon: modelData.icon; value: modelData.value; note: modelData.note; warn: modelData.warn
                    }
                }
            }
            // 大だけ: 開いてからの温度（℃）と使用率（%）、最長 15 分。どちらも 0〜100 の目盛りで重ねる。たまった分を幅いっぱいに描く
            RowLayout {
                visible: full.size === "large"
                spacing: Kirigami.Units.largeSpacing
                Repeater {
                    model: [{ text: i18n("温度"), color: graph.hotInk }, { text: i18n("使用率"), color: graph.loadInk }]
                    RowLayout {
                        required property var modelData
                        spacing: Kirigami.Units.smallSpacing
                        Rectangle { Layout.preferredWidth: Kirigami.Units.gridUnit; Layout.preferredHeight: 2; color: modelData.color }
                        PC.Label { text: modelData.text; font: Kirigami.Theme.smallFont; opacity: 0.75 }
                    }
                }
                Item { Layout.fillWidth: true }
                PC.Label { readonly property int sec: (Math.max(root.history.length, root.loadHistory.length) - 1) * 5; text: sec < 60 ? i18n("この %1 秒", Math.max(0, sec)) : i18n("この %1 分", Math.round(sec / 60)); font: Kirigami.Theme.smallFont; opacity: 0.6 }
            }
            Canvas {
                id: graph
                visible: full.size === "large"
                Layout.fillWidth: true; Layout.fillHeight: true
                Layout.preferredHeight: 2
                readonly property color hotInk: root.hot ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.highlightColor
                readonly property color loadInk: Kirigami.Theme.positiveTextColor
                readonly property color rule: Kirigami.Theme.textColor
                property var lines: [root.history, root.loadHistory]
                onLinesChanged: requestPaint()
                onHotInkChanged: requestPaint()
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    c.globalAlpha = 0.15; c.strokeStyle = rule; c.lineWidth = 1
                    for (const f of [0, 0.5, 1]) { const y = Math.round(f * (height - 1)) + 0.5; c.beginPath(); c.moveTo(0, y); c.lineTo(width, y); c.stroke() }
                    c.globalAlpha = 1; c.lineWidth = 2; c.lineJoin = "round"
                    ;[[lines[0], hotInk], [lines[1], loadInk]].forEach(([line, ink]) => {
                        if (line.length < 2) return
                        c.strokeStyle = ink; c.beginPath()
                        line.forEach((v, i) => { const x = width * i / (line.length - 1), y = 1 + (height - 2) * (1 - Math.max(0, Math.min(100, v)) / 100); i ? c.lineTo(x, y) : c.moveTo(x, y) })
                        c.stroke()
                    })
                }
                PC.Label { anchors.centerIn: parent; visible: root.history.length < 2 && root.loadHistory.length < 2; text: i18n("記録を始めました"); font: Kirigami.Theme.smallFont; opacity: 0.6 }
            }
            PC.Label {
                visible: (full.size === "large" || full.size === "tall") && root.devices.length > 0
                Layout.fillWidth: true
                elide: Text.ElideRight
                textFormat: Text.PlainText
                font: Kirigami.Theme.smallFont
                color: root.devices.some(d => root.low(d)) ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor
                text: root.devices.map(d => d.name + " " + d.percent + "%").join("　")
            }
        }
    }
}
