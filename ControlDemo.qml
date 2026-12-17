import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts

Window {
    id: ctrl
    title: "ETCS DMI — Control Demo"
    width: 440
    height: 640
    color: "#1e1e1e"
    flags: Qt.Window
    visible: true

    property var dmiRef

    function dset(prop, val) { if (dmiRef) dmiRef[prop] = val }

    TabBar {
        id: tabs
        width: parent.width
        TabButton { text: "Speed" }
        TabButton { text: "Mode" }
        TabButton { text: "Planning" }
        TabButton { text: "Track" }
        TabButton { text: "Messages" }
        TabButton { text: "ATO" }
    }

    StackLayout {
        anchors.top: tabs.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        currentIndex: tabs.currentIndex

        // ── Tab 1: Speed ──────────────────────────────────────────────────
        ColumnLayout {
            spacing: 6
            Item { implicitHeight: 10 }

            Text { text: "SPEED (km/h)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }

            Repeater {
                model: [
                    { lbl: "vTrain",   key: "v",        max: 400, hi: true  },
                    { lbl: "vPerm",    key: "perm",      max: 400, hi: false },
                    { lbl: "vTarget",  key: "vt",        max: 400, hi: false },
                    { lbl: "vSbi",     key: "vsbi",      max: 400, hi: false },
                    { lbl: "vRelease", key: "vRelease",  max:  50, hi: false }
                ]
                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: 12
                    Layout.rightMargin: 12
                    Label { text: modelData.lbl; color: "white"; font.pixelSize: 13; Layout.preferredWidth: 70; Layout.maximumWidth: 70 }
                    Slider {
                        id: sl
                        Layout.fillWidth: true
                        from: 0; to: modelData.max; stepSize: 1
                        Component.onCompleted: { if (ctrl.dmiRef) value = ctrl.dmiRef[modelData.key] }
                        onMoved: ctrl.dset(modelData.key, value)
                    }
                    Label {
                        text: Math.round(sl.value)
                        color: modelData.hi ? "#dfdf00" : "#c3c3c3"
                        font.pixelSize: 13
                        Layout.preferredWidth: 32
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }

            CheckBox {
                text: "Target Mode"
                Layout.leftMargin: 12
                contentItem: Text {
                    text: parent.text; color: "white"; font.pixelSize: 13
                    leftPadding: parent.indicator.width + 4
                    verticalAlignment: Text.AlignVCenter
                }
                Component.onCompleted: { if (ctrl.dmiRef) checked = ctrl.dmiRef.targetMode }
                onCheckedChanged: ctrl.dset("targetMode", checked)
            }

            Text { text: "MONITORING"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12; Layout.topMargin: 4 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 6
                Repeater {
                    model: ["CSM", "TSM", "RSM"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.monitoring === modelData
                        onClicked: ctrl.dset("monitoring", modelData)
                    }
                }
            }

            Text { text: "SUPERVISION STATUS"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12; Layout.topMargin: 4 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 4
                Repeater {
                    model: ["NoS", "IndS", "OvS", "WaS", "IntS"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.supervisionStatus === modelData
                        onClicked: ctrl.dset("supervisionStatus", modelData)
                    }
                }
            }

            Text { text: "QUICK PRESETS"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12; Layout.topMargin: 4 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 4
                Button { text: "Normal";  font.pixelSize: 12; onClicked: { ctrl.dset("supervisionStatus","NoS");  ctrl.dset("monitoring","CSM") } }
                Button { text: "Warn";    font.pixelSize: 12; onClicked: { ctrl.dset("supervisionStatus","WaS");  ctrl.dset("monitoring","TSM") } }
                Button { text: "Overspd"; font.pixelSize: 12; onClicked: { ctrl.dset("supervisionStatus","OvS");  ctrl.dset("monitoring","CSM") } }
                Button { text: "Interv";  font.pixelSize: 12; onClicked: { ctrl.dset("supervisionStatus","IntS"); ctrl.dset("monitoring","CSM") } }
            }

            Item { Layout.fillHeight: true }
        }

        // ── Tab 2: Mode ───────────────────────────────────────────────────
        ColumnLayout {
            spacing: 8
            Item { implicitHeight: 8 }

            Text { text: "ETCS MODE (B7)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                spacing: 4
                Repeater {
                    model: ["FS","OS","SR","SH","UN","SB","TR","PT","SF","IS","NL","LS","SN","RV","SM","AD"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.mode === modelData
                        onClicked: ctrl.dset("mode", modelData)
                    }
                }
            }

            Text { text: "LEVEL (C8)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 6
                Repeater {
                    model: ["L0", "L1", "L2", "L3", "NTC"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.level === modelData
                        onClicked: ctrl.dset("level", modelData)
                    }
                }
            }

            Text { text: "LEVEL ANNOUNCEMENT (C1)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12; spacing: 4
                Repeater {
                    model: ["None", "L0", "NTC", "L1", "L2"]
                    Button {
                        text: modelData; font.pixelSize: 11
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.levelAnnouncement === ""
                                                 : ctrl.dmiRef.levelAnnouncement === modelData)
                        onClicked: ctrl.dset("levelAnnouncement", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "MODE ACK REQUEST (C1, overrides ann.)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None", "SH", "TR", "OS", "SR", "RV", "UN", "SN", "LS"]
                    Button {
                        text: modelData; font.pixelSize: 11
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.modeAckRequest === ""
                                                 : ctrl.dmiRef.modeAckRequest === modelData)
                        onClicked: ctrl.dset("modeAckRequest", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "SPEEDOMETER SCALE"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 6
                Repeater {
                    model: [200, 400]
                    Button {
                        text: String(modelData) + " km/h"; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.speedRange === modelData
                        onClicked: ctrl.dset("speedRange", modelData)
                    }
                }
            }

            Text { text: "DRIVER REQUESTS"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            CheckBox {
                text: "Geo Position Request (G12)"
                Layout.leftMargin: 12
                contentItem: Text {
                    text: parent.text; color: "white"; font.pixelSize: 13
                    leftPadding: parent.indicator.width + 4
                    verticalAlignment: Text.AlignVCenter
                }
                Component.onCompleted: { if (ctrl.dmiRef) checked = ctrl.dmiRef.geoPositionRequest }
                onCheckedChanged: ctrl.dset("geoPositionRequest", checked)
            }

            Item { Layout.fillHeight: true }
        }

        // ── Tab 3: Planning ───────────────────────────────────────────────
        ColumnLayout {
            spacing: 10
            Item { implicitHeight: 10 }

            Text { text: "PLAN RANGE (m)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12
                spacing: 4
                Repeater {
                    model: [1000, 2000, 4000, 8000, 16000, 32000]
                    Button {
                        text: String(modelData); font.pixelSize: 11
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.planRange === modelData
                        onClicked: ctrl.dset("planRange", modelData)
                    }
                }
            }

            Text { text: "TARGET DISTANCE (m)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: 12
                Layout.rightMargin: 12
                Slider {
                    id: sTargetDist
                    Layout.fillWidth: true
                    from: 0; to: 5000; stepSize: 10
                    Component.onCompleted: { if (ctrl.dmiRef) value = ctrl.dmiRef.targetDistance }
                    onMoved: ctrl.dset("targetDistance", value)
                }
                Label {
                    text: Math.round(sTargetDist.value) + " m"
                    color: "#dfdf00"; font.pixelSize: 13; Layout.preferredWidth: 60
                }
            }

            Item { Layout.fillHeight: true }
        }

        // ── Tab 4: Track & Status ─────────────────────────────────────────
        ColumnLayout {
            spacing: 8
            Item { implicitHeight: 8 }

            Text { text: "RADIO STATUS (E1)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12; spacing: 6
                Repeater {
                    model: ["Up", "None", "Lost"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.radioStatus === modelData
                        onClicked: ctrl.dset("radioStatus", modelData)
                    }
                }
            }

            Text { text: "STATUS FLAGS"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            CheckBox {
                text: "Adhesion Slippery (A4 → ST02)"
                Layout.leftMargin: 12
                contentItem: Text {
                    text: parent.text; color: "white"; font.pixelSize: 13
                    leftPadding: parent.indicator.width + 4; verticalAlignment: Text.AlignVCenter
                }
                Component.onCompleted: { if (ctrl.dmiRef) checked = ctrl.dmiRef.adhesionSlippery }
                onCheckedChanged: ctrl.dset("adhesionSlippery", checked)
            }
            CheckBox {
                text: "Override Active (C7 → MO03)"
                Layout.leftMargin: 12
                contentItem: Text {
                    text: parent.text; color: "white"; font.pixelSize: 13
                    leftPadding: parent.indicator.width + 4; verticalAlignment: Text.AlignVCenter
                }
                Component.onCompleted: { if (ctrl.dmiRef) checked = ctrl.dmiRef.overrideActive }
                onCheckedChanged: ctrl.dset("overrideActive", checked)
            }
            CheckBox {
                text: "Reversing Permitted (C6 → ST06)"
                Layout.leftMargin: 12
                contentItem: Text {
                    text: parent.text; color: "white"; font.pixelSize: 13
                    leftPadding: parent.indicator.width + 4; verticalAlignment: Text.AlignVCenter
                }
                Component.onCompleted: { if (ctrl.dmiRef) checked = ctrl.dmiRef.reversingPermitted }
                onCheckedChanged: ctrl.dset("reversingPermitted", checked)
            }

            Text { text: "TRACK CONDITIONS (B3–B5, max 3)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Text {
                text: ctrl.dmiRef ? JSON.stringify(ctrl.dmiRef.trackConditions) : "[]"
                color: "#dfdf00"; font.pixelSize: 11; Layout.leftMargin: 12
            }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["TC_01","TC_02","TC_03","TC_04","TC_05","TC_06",
                            "TC_11","TC_12","TC_13","TC_14","TC_15","TC_20",
                            "TC_32","TC_35","LX_01"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && ctrl.dmiRef.trackConditions.indexOf(modelData) >= 0
                        onClicked: {
                            if (!ctrl.dmiRef) return
                            var tc = ctrl.dmiRef.trackConditions.slice()
                            var idx = tc.indexOf(modelData)
                            if (idx >= 0) tc.splice(idx, 1)
                            else if (tc.length < 3) tc.push(modelData)
                            ctrl.dset("trackConditions", tc)
                        }
                    }
                }
            }
            Button {
                text: "Clear All TC"; font.pixelSize: 11; Layout.leftMargin: 12
                onClicked: ctrl.dset("trackConditions", [])
            }

            Text { text: "SM DIRECTION (B8, only in SM mode)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.leftMargin: 12; spacing: 6
                Repeater {
                    model: ["None", "FWD", "BWD"]
                    Button {
                        text: modelData; font.pixelSize: 12
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.smDirection === ""
                                                 : ctrl.dmiRef.smDirection === modelData)
                        onClicked: ctrl.dset("smDirection", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }

        // ── Tab 5: Messages ───────────────────────────────────────────────
        ColumnLayout {
            spacing: 8
            Item { implicitHeight: 8 }

            Text { text: "ERA FIXED-TEXT PRESETS"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: [
                        "Acknowledge",
                        "Override confirmed",
                        "Train data entry required",
                        "SR speed/distance monitoring",
                        "Brake intervention",
                        "ETCS isolated",
                        "Emergency stop",
                        "No ETCS level available",
                        "Contact with RBC lost"
                    ]
                    Button {
                        text: modelData; font.pixelSize: 10
                        onClicked: {
                            if (!ctrl.dmiRef) return
                            var msgs = ctrl.dmiRef.messages.slice()
                            msgs.unshift({ text: modelData, important: false })
                            ctrl.dset("messages", msgs)
                            ctrl.dset("messageOffset", 0)
                        }
                    }
                }
            }

            Text { text: "CUSTOM MESSAGE"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 6
                TextField {
                    id: msgField
                    Layout.fillWidth: true
                    placeholderText: "Type message..."
                    color: "white"
                    background: Rectangle { color: "#2a2a2a"; border.color: "#555" }
                }
                Button {
                    text: "Add"; font.pixelSize: 11
                    onClicked: {
                        if (!ctrl.dmiRef || msgField.text.trim() === "") return
                        var msgs = ctrl.dmiRef.messages.slice()
                        msgs.unshift({ text: msgField.text.trim(), important: false })
                        ctrl.dset("messages", msgs)
                        ctrl.dset("messageOffset", 0)
                        msgField.text = ""
                    }
                }
                Button {
                    text: "Important"; font.pixelSize: 10
                    onClicked: {
                        if (!ctrl.dmiRef || msgField.text.trim() === "") return
                        var msgs = ctrl.dmiRef.messages.slice()
                        msgs.unshift({ text: msgField.text.trim(), important: true })
                        ctrl.dset("messages", msgs)
                        ctrl.dset("messageOffset", 0)
                        msgField.text = ""
                    }
                }
            }

            Text {
                text: "MESSAGES (" + (ctrl.dmiRef ? ctrl.dmiRef.messages.length : 0) + ")"
                color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12
            }
            ListView {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12
                Layout.preferredHeight: 120
                clip: true
                model: ctrl.dmiRef ? ctrl.dmiRef.messages : []
                delegate: Text {
                    required property var modelData
                    required property int index
                    width: ListView.view.width
                    text: (index + 1) + ".  " + modelData.text
                    color: modelData.important ? "#dfdf00" : "#c3c3c3"
                    font.pixelSize: 11
                    elide: Text.ElideRight
                    leftPadding: 4
                }
            }

            Button {
                text: "Clear All Messages"; font.pixelSize: 11; Layout.leftMargin: 12
                onClicked: { ctrl.dset("messages", []); ctrl.dset("messageOffset", 0) }
            }

            Item { Layout.fillHeight: true }
        }

        // ── Tab 6: ATO ────────────────────────────────────────────────────
        ColumnLayout {
            spacing: 8
            Item { implicitHeight: 8 }

            Text { text: "G1 — ATO SYMBOL"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None","ATO_01","ATO_02","ATO_03","ATO_04","ATO_05",
                                   "ATO_06","ATO_07","ATO_08","ATO_09","ATO_10"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.atoG1 === ""
                                                 : ctrl.dmiRef.atoG1 === modelData)
                        onClicked: ctrl.dset("atoG1", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "G2–G4 MERGED TEXT (kosong = tampil individual)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            RowLayout {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 6
                TextField {
                    id: g2g4Field
                    Layout.fillWidth: true
                    placeholderText: "Teks untuk G2–G4 merged..."
                    color: "white"
                    text: ctrl.dmiRef ? ctrl.dmiRef.g2g4Text : ""
                    background: Rectangle { color: "#2a2a2a"; border.color: "#555" }
                    onTextChanged: ctrl.dset("g2g4Text", text)
                }
                Button {
                    text: "Clear"; font.pixelSize: 11
                    onClicked: { g2g4Field.text = ""; ctrl.dset("g2g4Text", "") }
                }
            }
            Text { text: "Contoh: \"Train data\", \"SR 100 km/h\", \"ATO hold\""; color: "#555"; font.pixelSize: 10; Layout.leftMargin: 12 }

            Text { text: "G2 SYMBOL (individual, aktif jika teks kosong)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None","ATO_11","ATO_12","ATO_13","ATO_14","ATO_15"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.atoG2 === ""
                                                 : ctrl.dmiRef.atoG2 === modelData)
                        onClicked: ctrl.dset("atoG2", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "G3 SYMBOL (individual)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None","ATO_16","ATO_17","ATO_18","ATO_19","ATO_20"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.atoG3 === ""
                                                 : ctrl.dmiRef.atoG3 === modelData)
                        onClicked: ctrl.dset("atoG3", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "G4 SYMBOL (individual)"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None","ATO_01","ATO_02","ATO_03","ATO_21"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.atoG4 === ""
                                                 : ctrl.dmiRef.atoG4 === modelData)
                        onClicked: ctrl.dset("atoG4", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Text { text: "G5 — ATO SYMBOL"; color: "#888"; font.pixelSize: 11; Layout.leftMargin: 12 }
            Flow {
                Layout.fillWidth: true; Layout.leftMargin: 12; Layout.rightMargin: 12; spacing: 4
                Repeater {
                    model: ["None","ATO_01","ATO_02","ATO_03","ATO_04","ATO_05"]
                    Button {
                        text: modelData; font.pixelSize: 10
                        highlighted: ctrl.dmiRef && (
                            modelData === "None" ? ctrl.dmiRef.atoG5 === ""
                                                 : ctrl.dmiRef.atoG5 === modelData)
                        onClicked: ctrl.dset("atoG5", modelData === "None" ? "" : modelData)
                    }
                }
            }

            Item { Layout.fillHeight: true }
        }
    }
}
