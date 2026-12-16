import QtQuick

// Jendela data (Rev20) di desktop kedua, terpisah dari DMI.
// Ukuran mengikuti tabel spesifikasi:
//   judul 334 x 24; baris label 164 x 50 dan kolom data 102 x 50 (4 baris, Y 24/74/124/174);
//   keypad 3 x 4 (102 x 40); bawah: X 82 x 50, panah 82 x 50 dua buah, tombol YES/Close 88 x 50.
// Mode "validate" = validasi data (bisa diedit, tombol YES menerapkan);
// mode "view" = entri data (hanya lihat, tombol Close menutup).
Item {
    id: panel
    required property var dmi
    width: 334
    height: 434

    readonly property bool editing: dmi.dataWin === "validate"
    readonly property var labels: [dmi.t("dw_len"), dmi.t("dw_vmax"), dmi.t("dw_weight"), dmi.t("dw_cars")]
    property var values: ["", "", "", ""]
    property int field: 0

    function loadValues() {
        values = [String(dmi.trainLength), String(dmi.trainMaxSpeed), String(dmi.trainWeight), String(dmi.trainCars)]
        field = 0
    }
    Connections {
        target: panel.dmi
        function onDataWinChanged() { if (panel.dmi.dataWin !== "") panel.loadValues() }
    }

    function keyPress(k) {
        if (!editing) return
        let v = values.slice()
        let cur = v[field]
        if (k === "DEL") cur = cur.slice(0, -1)
        else if (k === ".") { if (cur.indexOf(".") < 0) cur = (cur === "" ? "0" : cur) + "." }
        else if (cur.length < 7) cur = (cur === "0" ? k : cur + k)
        v[field] = cur
        values = v
    }
    function applyEntry() {
        for (let i = 0; i < 4; ++i) {
            let n = parseFloat(values[i])
            if (values[i] === "" || isNaN(n) || n <= 0) {
                dmi.logged("Data belum lengkap: " + labels[i])
                field = i
                return
            }
        }
        dmi.trainLength = parseFloat(values[0])
        dmi.trainMaxSpeed = parseFloat(values[1])
        dmi.trainWeight = parseFloat(values[2])
        dmi.trainCars = parseFloat(values[3])
        dmi.logged("Data kereta divalidasi")
        dmi.dataWin = ""
    }

    // Latar
    Rectangle { anchors.fill: parent; color: panel.dmi.cBlack }

    // Judul (334 x 24)
    Rectangle {
        x: 0; y: 0; width: 334; height: 24; color: panel.dmi.cBlack
        border.color: panel.dmi.cGrey; border.width: 1
        Text {
            anchors.right: parent.right; anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            text: panel.dmi.t("dw_title")
            color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(12)
        }
    }

    // Empat baris label (164 x 50) dan data (102 x 50)
    Repeater {
        model: 4
        Item {
            required property int index
            readonly property int rowY: 24 + index * 50
            Rectangle {
                x: 0; y: parent.rowY; width: 164; height: 50
                color: panel.dmi.cBlue; border.color: panel.dmi.cGrey; border.width: 1
                Text {
                    x: 8; width: 148; anchors.verticalCenter: parent.verticalCenter
                    text: panel.labels[index]
                    color: panel.dmi.cGrey; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(11)
                    elide: Text.ElideRight
                }
            }
            Rectangle {
                x: 164; y: parent.rowY; width: 102; height: 50
                color: panel.field === index ? panel.dmi.cShadow : panel.dmi.cBlue
                border.color: panel.dmi.cGrey; border.width: 1
                Text {
                    anchors.right: parent.right; anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: panel.values[index]
                    color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(14)
                }
                MouseArea { anchors.fill: parent; onClicked: { panel.dmi.click(); panel.field = index } }
            }
        }
    }

    // Keypad 3 x 4 (102 x 40), mulai Y 224. Key 1-12: 10 = hapus, 11 = 0, 12 = titik
    Repeater {
        model: 12
        Rectangle {
            required property int index
            readonly property string keyVal: index === 9 ? "DEL" : (index === 10 ? "0" : (index === 11 ? "." : String(index + 1)))
            x: (index % 3) * 102; y: 224 + Math.floor(index / 3) * 40; width: 102; height: 40
            color: keyMouse.pressed && panel.editing ? panel.dmi.cShadow : panel.dmi.cBlue
            border.color: panel.dmi.cGrey; border.width: 1
            opacity: panel.editing ? 1 : 0.5
            Text {
                anchors.centerIn: parent
                text: parent.keyVal === "DEL" ? "⌫" : parent.keyVal
                color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(16)
            }
            MouseArea {
                id: keyMouse
                anchors.fill: parent
                onClicked: { panel.dmi.click(); panel.keyPress(parent.keyVal) }
            }
        }
    }

    // Baris bawah (y 384, tinggi 50): X batal, panah sebelumnya, panah berikutnya, YES/Close
    Rectangle {
        x: 0; y: 384; width: 82; height: 50; color: panel.dmi.cBlue; border.color: panel.dmi.cGrey; border.width: 1
        Text { anchors.centerIn: parent; text: "X"; color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(16) }
        MouseArea { anchors.fill: parent; onClicked: { panel.dmi.click(); panel.dmi.dataWin = ""; panel.dmi.logged("Entri data dibatalkan") } }
    }
    Rectangle {
        x: 82; y: 384; width: 82; height: 50; color: panel.dmi.cBlue; border.color: panel.dmi.cGrey; border.width: 1
        Text { anchors.centerIn: parent; text: "◀"; color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(16) }
        MouseArea { anchors.fill: parent; onClicked: { panel.dmi.click(); panel.field = (panel.field + 3) % 4 } }
    }
    Rectangle {
        x: 164; y: 384; width: 82; height: 50; color: panel.dmi.cBlue; border.color: panel.dmi.cGrey; border.width: 1
        Text { anchors.centerIn: parent; text: "▶"; color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(16) }
        MouseArea { anchors.fill: parent; onClicked: { panel.dmi.click(); panel.field = (panel.field + 1) % 4 } }
    }
    Rectangle {
        x: 246; y: 384; width: 88; height: 50
        color: panel.dmi.cShadow; border.color: panel.dmi.cGrey; border.width: 1
        Text {
            anchors.centerIn: parent
            text: panel.editing ? panel.dmi.t("dw_yes") : panel.dmi.t("close")
            color: panel.dmi.cWhite; font.family: panel.dmi.fontFamily; font.pixelSize: panel.dmi.px(14)
        }
        MouseArea {
            anchors.fill: parent
            onClicked: {
                panel.dmi.click()
                if (panel.editing) panel.applyEntry()
                else panel.dmi.dataWin = ""
            }
        }
    }
}
