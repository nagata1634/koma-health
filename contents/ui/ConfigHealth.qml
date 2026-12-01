// SPDX-License-Identifier: MIT
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
KCM.SimpleKCM {
    property alias cfg_hot: hot.value
    property alias cfg_low: low.value
    Kirigami.FormLayout {
        QQC2.SpinBox { id: hot; Kirigami.FormData.label: i18n("CPU が熱い（℃以上で赤）:"); from: 50; to: 110 }
        QQC2.SpinBox { id: low; Kirigami.FormData.label: i18n("電池が少ない（%以下で赤）:"); from: 5; to: 60 }
    }
}
