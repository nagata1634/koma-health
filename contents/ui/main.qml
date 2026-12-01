// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 調子の駒: バッテリーと CPU の温度。手元の値を読むだけ（外へは何も送らない）
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property var batteries: [] // [{name, percent, status, kind}]
    property real cpu: -1
    property var history: []   // 最近 30 分の温度（開いている間だけ）
    readonly property var main: batteries.find(b => b.kind === "system") ?? null
    readonly property var devices: batteries.filter(b => b.kind === "device")
    readonly property bool hot: cpu >= Plasmoid.configuration.hot
    function low(b) { return b && b.percent <= Plasmoid.configuration.low && b.status !== "Charging" }
    function statusText(s) { return ({ Charging: i18n("充電中"), Discharging: i18n("電池で使用中"), Full: i18n("満充電"), "Not charging": i18n("電源につないでいる") })[s] ?? "" }
    function batteryIcon(b) { return "battery-" + ("00" + Math.round(b.percent / 10) * 10).slice(-3) + (b.status === "Charging" ? "-charging" : "") }

    readonly property string command: "sh '" + Qt.resolvedUrl("../bin/health.sh").toString().replace("file://", "").replace(/'/g, "'\\''") + "'"
    P5Support.DataSource {
        engine: "executable"
        interval: 15000
        connectedSources: [root.command]
        onNewData: (source, result) => {
            const bats = []
            let t = -1
            for (const line of String(result.stdout).split("\n")) {
                const p = line.split("\t")
                if (p[0] === "bat" && /^\d+$/.test(p[2])) bats.push({ name: p[1], percent: Number(p[2]), status: p[3], kind: p[4] })
                if (p[0] === "cpu" && /^-?\d+$/.test(p[1])) t = Math.round(Number(p[1]) / 1000)
            }
            root.batteries = bats
            root.cpu = t
            if (t >= 0) root.history = root.history.concat([t]).slice(-120)
        }
    }

    component Gauge: Item {
        id: gauge
        property string icon
        property string value
        property string note
        property bool warn: false
        readonly property bool narrow: width < Kirigami.Units.gridUnit * 8
        RowLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon { source: gauge.icon; Layout.fillHeight: true; Layout.preferredWidth: Math.min(gauge.height, gauge.width * (gauge.narrow ? 0.28 : 0.35)); Layout.maximumHeight: Kirigami.Units.gridUnit * 4; color: gauge.warn ? Kirigami.Theme.negativeTextColor : "transparent" }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                PC.Label { Layout.fillWidth: true; Layout.fillHeight: true; text: gauge.value; font.pixelSize: 36; minimumPixelSize: 13; fontSizeMode: Text.Fit; font.weight: Font.DemiBold; verticalAlignment: gauge.note && !gauge.narrow ? Text.AlignBottom : Text.AlignVCenter; color: gauge.warn ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.textColor }
                PC.Label { Layout.fillWidth: true; visible: gauge.note !== "" && !gauge.narrow && gauge.height > Kirigami.Units.gridUnit * 3; text: gauge.note; elide: Text.ElideRight; font: Kirigami.Theme.smallFont; opacity: 0.75 }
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
        readonly property bool big: height >= gu * 8
        PC.Label { anchors.centerIn: parent; visible: !root.main && root.cpu < 0; text: i18n("読める値がありません") }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            spacing: Kirigami.Units.smallSpacing
            GridLayout {
                Layout.fillWidth: true; Layout.fillHeight: true
                columns: 2
                Gauge {
                    visible: !!root.main
                    Layout.fillWidth: true; Layout.fillHeight: true
                    icon: root.main ? root.batteryIcon(root.main) : ""
                    value: root.main ? root.main.percent + "%" : ""
                    note: root.main ? root.statusText(root.main.status) : ""
                    warn: root.low(root.main)
                }
                Gauge {
                    visible: root.cpu >= 0
                    Layout.fillWidth: true; Layout.fillHeight: true
                    icon: "cpu"
                    value: root.cpu + "°"
                    note: i18n("CPU の温度")
                    warn: root.hot
                }
            }
            Canvas {
                id: graph
                visible: full.big && root.history.length > 1
                Layout.fillWidth: true
                Layout.preferredHeight: full.height * 0.28
                property var line: root.history
                property color ink: root.hot ? Kirigami.Theme.negativeTextColor : Kirigami.Theme.highlightColor
                onLineChanged: requestPaint()
                onInkChanged: requestPaint()
                onWidthChanged: requestPaint()
                onPaint: {
                    const c = getContext("2d")
                    c.reset()
                    if (line.length < 2) return
                    const lo = Math.min(30, ...line), hi = Math.max(90, ...line)
                    c.strokeStyle = ink; c.lineWidth = 2; c.lineJoin = "round"; c.beginPath()
                    line.forEach((v, i) => { const x = width * (i + 120 - line.length) / 119, y = height * (1 - (v - lo) / (hi - lo)); i ? c.lineTo(x, y) : c.moveTo(x, y) })
                    c.stroke()
                }
            }
            PC.Label {
                visible: full.big && root.devices.length > 0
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
