import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: window
    width: 1280
    height: 820
    visible: true
    title: "ETCS / ATP Speed Profile Analyzer (V-s)"
    color: "#020617" // bg-slate-950

    property bool showCivil: true
    property bool showAtp: true
    property bool showActual: true

    // Trigger repaint canvas setiap kali state C++ berubah
    Connections {
        target: simController
        function onStateChanged() {
            vsCanvas.requestPaint()
            trackCanvas.requestPaint()
        }
    }

    onShowCivilChanged: vsCanvas.requestPaint()
    onShowAtpChanged: vsCanvas.requestPaint()
    onShowActualChanged: vsCanvas.requestPaint()

    // =========================================================================
    // TOP HEADER BAR
    // =========================================================================
    header: Rectangle {
        height: 64
        color: "#0f172a" // bg-slate-900
        border.color: "#1e293b"
        border.width: 1

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 24
            anchors.rightMargin: 24
            spacing: 16

            // Logo Box
            Rectangle {
                width: 36
                height: 36
                radius: 8
                color: "#1a38bdf8"
                border.color: "#4d38bdf8"
                Text {
                    anchors.centerIn: parent
                    text: "⚑"
                    color: "#38bdf8"
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                spacing: 2
                RowLayout {
                    spacing: 8
                    Text {
                        text: "ETCS / ATP Speed Profile Analyzer"
                        color: "#ffffff"
                        font.pixelSize: 17
                        font.bold: true
                    }
                    Rectangle {
                        Layout.preferredWidth: badgeText.implicitWidth + 14
                        Layout.preferredHeight: 20
                        radius: 4
                        color: "#1a10b981"
                        border.color: "#3310b981"
                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: "V-s SUPERVISION"
                            color: "#34d399"
                            font.pixelSize: 10
                            font.family: "Consolas"
                            font.bold: true
                        }
                    }
                }
                Text {
                    text: "Corridor: Station Alpha (KM 0+000) → Terminal Bravo (KM 5+000)"
                    color: "#94a3b8"
                    font.pixelSize: 12
                }
            }

            Item { Layout.fillWidth: true }

            // Driver Profile Selector
            Rectangle {
                Layout.preferredWidth: 270
                Layout.preferredHeight: 36
                radius: 8
                color: "#020617"
                border.color: "#1e293b"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 6
                    Text {
                        text: "Driver Profile:"
                        color: "#94a3b8"
                        font.pixelSize: 12
                    }
                    ComboBox {
                        id: modeCombo
                        Layout.fillWidth: true
                        model: ["Eco / Smooth ATO", "Late Braking (Near ATP)"]
                        onActivated: {
                            simController.drivingMode = (currentIndex === 0) ? "normal" : "aggressive"
                        }
                        background: Rectangle { color: "transparent" }
                        contentItem: Text {
                            text: modeCombo.displayText
                            color: "#e2e8f0"
                            font.pixelSize: 12
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // MAIN WORKSPACE
    // =========================================================================
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 16

        // ---------------------------------------------------------------------
        // 1. REAL-TIME TELEMETRY CARDS (5 Kolom)
        // ---------------------------------------------------------------------
        GridLayout {
            Layout.fillWidth: true
            columns: 5
            columnSpacing: 12

            // Card 1: Chainage / Position
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 12
                color: "#0f172a"
                border.color: "#1e293b"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    RowLayout {
                        Text {
                            text: "CHAINAGE / POSITION"
                            color: "#94a3b8"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            Layout.preferredWidth: kmLabel.implicitWidth + 10
                            Layout.preferredHeight: 20
                            radius: 4
                            color: "#1a38bdf8"
                            border.color: "#3338bdf8"
                            Text {
                                id: kmLabel
                                anchors.centerIn: parent
                                text: simController.chainageText
                                color: "#38bdf8"
                                font.family: "Consolas"
                                font.pixelSize: 11
                            }
                        }
                    }
                    RowLayout {
                        spacing: 4
                        Text {
                            text: Math.round(simController.positionM).toLocaleString()
                            color: "#ffffff"
                            font.family: "Consolas"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Text {
                            text: "m"
                            color: "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 12
                        }
                    }
                    Text {
                        text: "● " + simController.currentFeature
                        color: "#cbd5e1"
                        font.pixelSize: 11
                        elide: Text.ElideRight
                        Layout.fillWidth: true
                    }
                }
            }

            // Card 2: Civil Speed Limit
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 12
                color: "#0f172a"
                border.color: "#1e293b"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    RowLayout {
                        Text {
                            text: "CIVIL SPEED LIMIT"
                            color: "#94a3b8"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle { width: 12; height: 4; radius: 2; color: "#f43f5e" }
                    }
                    RowLayout {
                        spacing: 4
                        Text {
                            text: Math.round(simController.currentCivilSpeed)
                            color: "#fb7185"
                            font.family: "Consolas"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Text {
                            text: "km/h"
                            color: "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 12
                        }
                    }
                    RowLayout {
                        Text { text: "Static Limit"; color: "#94a3b8"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text { text: simController.nextLimitHint; color: "#cbd5e1"; font.family: "Consolas"; font.pixelSize: 10 }
                    }
                }
            }

            // Card 3: ATP Ceiling Speed
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 12
                color: "#0f172a"
                border.color: "#1e293b"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    RowLayout {
                        Text {
                            text: "ATP CEILING SPEED"
                            color: "#94a3b8"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle { width: 12; height: 4; radius: 2; color: "#fbbf24" }
                    }
                    RowLayout {
                        spacing: 4
                        Text {
                            text: simController.currentAtpSpeed.toFixed(1)
                            color: "#fbbf24"
                            font.family: "Consolas"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Text {
                            text: "km/h"
                            color: "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 12
                        }
                    }
                    RowLayout {
                        Text { text: "Supervision"; color: "#94a3b8"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: simController.atpModeTag
                            color: simController.atpModeTag === "BRAKING CURVE" ? "#fbbf24" : "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }
            }

            // Card 4: Actual Train Speed
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 12
                color: "#0f172a"
                border.color: "#1e293b"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    RowLayout {
                        Text {
                            text: "ACTUAL TRAIN SPEED"
                            color: "#94a3b8"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle { width: 12; height: 4; radius: 2; color: "#34d399" }
                    }
                    RowLayout {
                        spacing: 4
                        Text {
                            text: simController.currentActualSpeed.toFixed(1)
                            color: "#34d399"
                            font.family: "Consolas"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Text {
                            text: "km/h"
                            color: "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 12
                        }
                    }
                    // Progress bar kecepatan
                    Rectangle {
                        Layout.fillWidth: true
                        height: 6
                        radius: 3
                        color: "#1e293b"
                        Rectangle {
                            width: parent.width * Math.min(1.0, simController.currentActualSpeed / simController.maxYSpeed)
                            height: parent.height
                            radius: 3
                            color: "#34d399"
                        }
                    }
                }
            }

            // Card 5: ATP Safety Margin
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 104
                radius: 12
                color: "#0f172a"
                border.color: "#1e293b"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    RowLayout {
                        Text {
                            text: "ATP SAFETY MARGIN"
                            color: "#94a3b8"
                            font.pixelSize: 10
                            font.bold: true
                        }
                        Item { Layout.fillWidth: true }
                        Rectangle {
                            Layout.preferredWidth: statusLbl.implicitWidth + 12
                            Layout.preferredHeight: 18
                            radius: 4
                            color: simController.statusText === "ATP WARNING" ? "#33f59e0b" : "#2610b981"
                            Text {
                                id: statusLbl
                                anchors.centerIn: parent
                                text: simController.statusText
                                color: simController.statusText === "ATP WARNING" ? "#fcd34d" : "#34d399"
                                font.family: "Consolas"
                                font.pixelSize: 9
                                font.bold: true
                            }
                        }
                    }
                    RowLayout {
                        spacing: 4
                        Text {
                            text: "+" + simController.safetyMargin.toFixed(1)
                            color: "#f1f5f9"
                            font.family: "Consolas"
                            font.pixelSize: 26
                            font.bold: true
                        }
                        Text {
                            text: "km/h"
                            color: "#94a3b8"
                            font.family: "Consolas"
                            font.pixelSize: 12
                        }
                    }
                    RowLayout {
                        Text { text: "State:"; color: "#94a3b8"; font.pixelSize: 10 }
                        Item { Layout.fillWidth: true }
                        Text {
                            text: simController.tractionState
                            color: "#e2e8f0"
                            font.family: "Consolas"
                            font.pixelSize: 10
                            font.bold: true
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // 2. MAIN V-s DIAGRAM & SCHEMATIC CONTAINER
        // ---------------------------------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 16
            color: "#0f172a"
            border.color: "#1e293b"

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12

                // Graph Header & Curve Toggles
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        text: "Velocity vs. Distance (V-s) Speed Profile"
                        color: "#ffffff"
                        font.pixelSize: 15
                        font.bold: true
                    }
                    Text {
                        text: "(Click or drag on chart to inspect position)"
                        color: "#64748b"
                        font.pixelSize: 12
                    }
                    Item { Layout.fillWidth: true }

                    CheckBox {
                        checked: window.showCivil
                        text: "Civil Limit (SSP)"
                        onToggled: window.showCivil = checked
                        contentItem: Text {
                            text: parent.text; color: "#fda4af"; font.pixelSize: 12
                            leftPadding: parent.indicator.width + 6; verticalAlignment: Text.AlignVCenter
                        }
                    }
                    CheckBox {
                        checked: window.showAtp
                        text: "ATP Braking Curve"
                        onToggled: window.showAtp = checked
                        contentItem: Text {
                            text: parent.text; color: "#fcd34d"; font.pixelSize: 12
                            leftPadding: parent.indicator.width + 6; verticalAlignment: Text.AlignVCenter
                        }
                    }
                    CheckBox {
                        checked: window.showActual
                        text: "Actual Train Speed"
                        onToggled: window.showActual = checked
                        contentItem: Text {
                            text: parent.text; color: "#6ee7b7"; font.pixelSize: 12
                            leftPadding: parent.indicator.width + 6; verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                // Canvas Utama V-s Diagram
                Canvas {
                    id: vsCanvas
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    property int padLeft: 54
                    property int padRight: 26
                    property int padTop: 26
                    property int padBottom: 42

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.CrossCursor
                        function scrub(mouseX) {
                            simController.setPlaying(false)
                            var plotW = vsCanvas.width - vsCanvas.padLeft - vsCanvas.padRight
                            var ratio = Math.max(0.0, Math.min(1.0, (mouseX - vsCanvas.padLeft) / plotW))
                            simController.positionM = ratio * simController.totalDistance
                        }
                        onPressed: (mouse) => scrub(mouse.x)
                        onPositionChanged: (mouse) => { if (pressed) scrub(mouse.x) }
                    }

                    onPaint: {
                        var ctx = getContext("2d")
                        var w = width
                        var h = height
                        if (w <= 0 || h <= 0) return

                        var plotX = padLeft
                        var plotY = padTop
                        var plotW = w - padLeft - padRight
                        var plotH = h - padTop - padBottom

                        var totalDist = simController.totalDistance
                        var maxV = simController.maxYSpeed

                        function xToPx(s) { return plotX + (s / totalDist) * plotW }
                        function yToPx(v) { return plotY + plotH - (v / maxV) * plotH }

                        // Background
                        ctx.fillStyle = "#090d16"
                        ctx.fillRect(0, 0, w, h)
                        ctx.fillStyle = "#0f172a"
                        ctx.fillRect(plotX, plotY, plotW, plotH)

                        // Zone Highlighting
                        var segs = simController.segmentsData
                        for (var k = 0; k < segs.length; k++) {
                            var seg = segs[k]
                            if (seg.type === "curve" || seg.type === "station") {
                                ctx.fillStyle = seg.type === "curve" ? "rgba(244,63,94,0.08)" : "rgba(56,189,248,0.05)"
                                ctx.fillRect(xToPx(seg.start), plotY, xToPx(seg.end) - xToPx(seg.start), plotH)
                            }
                        }

                        // Horizontal Gridlines (Speed)
                        ctx.font = "11px Consolas"
                        ctx.textAlign = "right"
                        ctx.textBaseline = "middle"
                        for (var v = 0; v <= maxV; v += 20) {
                            var y = Math.round(yToPx(v)) + 0.5
                            ctx.strokeStyle = v === 0 ? "#334155" : "rgba(51,65,85,0.45)"
                            ctx.lineWidth = v === 0 ? 1.5 : 1
                            ctx.beginPath()
                            ctx.moveTo(plotX, y)
                            ctx.lineTo(plotX + plotW, y)
                            ctx.stroke()

                            ctx.fillStyle = "#94a3b8"
                            ctx.fillText(v.toString(), plotX - 10, y)
                        }

                        // Vertical Gridlines (Distance)
                        ctx.textAlign = "center"
                        ctx.textBaseline = "top"
                        for (var s = 0; s <= totalDist; s += 500) {
                            var x = Math.round(xToPx(s)) + 0.5
                            var isMajor = (s % 1000 === 0)
                            ctx.strokeStyle = isMajor ? "rgba(71,85,105,0.6)" : "rgba(51,65,85,0.3)"
                            ctx.beginPath()
                            ctx.moveTo(x, plotY)
                            ctx.lineTo(x, plotY + plotH)
                            ctx.stroke()

                            ctx.fillStyle = isMajor ? "#cbd5e1" : "#64748b"
                            ctx.fillText(s + "m", x, plotY + plotH + 8)
                        }

                        // Landmarks Top Labels
                        var lms = simController.landmarksData
                        ctx.textBaseline = "bottom"
                        ctx.fillStyle = "#64748b"
                        for (var l = 0; l < lms.length; l++) {
                            var lx = xToPx(lms[l].s)
                            ctx.textAlign = (l === 0) ? "left" : (l === lms.length - 1 ? "right" : "center")
                            ctx.fillText(lms[l].label, lx, plotY - 6)
                        }

                        // 1. Civil Speed Curve
                        if (window.showCivil) {
                            var civPts = simController.civilCurvePoints
                            ctx.strokeStyle = "#f43f5e"
                            ctx.lineWidth = 2.5
                            ctx.beginPath()
                            for (var i = 0; i < civPts.length; i++) {
                                var cx = xToPx(civPts[i].s)
                                var cy = yToPx(civPts[i].v)
                                if (i === 0) ctx.moveTo(cx, cy)
                                else {
                                    ctx.lineTo(cx, yToPx(civPts[i - 1].v))
                                    ctx.lineTo(cx, cy)
                                }
                            }
                            ctx.stroke()
                        }

                        // 2. ATP Braking Curve
                        if (window.showAtp) {
                            var atpPts = simController.atpCurvePoints
                            ctx.strokeStyle = "#fbbf24"
                            ctx.lineWidth = 2.5
                            ctx.setLineDash([7, 5])
                            ctx.beginPath()
                            for (var j = 0; j < atpPts.length; j++) {
                                var ax = xToPx(atpPts[j].s)
                                var ay = yToPx(atpPts[j].v)
                                if (j === 0) ctx.moveTo(ax, ay)
                                else ctx.lineTo(ax, ay)
                            }
                            ctx.stroke()
                            ctx.setLineDash([])
                        }

                        // 3. Actual Speed Curve (Progressive)
                        if (window.showActual && simController.positionM > 0) {
                            var actPts = simController.getActualCurvePointsUpToCurrent()
                            ctx.strokeStyle = "#34d399"
                            ctx.lineWidth = 3
                            ctx.beginPath()
                            for (var m = 0; m < actPts.length; m++) {
                                var px = xToPx(actPts[m].s)
                                var py = yToPx(actPts[m].v)
                                if (m === 0) ctx.moveTo(px, py)
                                else ctx.lineTo(px, py)
                            }
                            ctx.stroke()
                        }

                        // 4. Vertical Cursor & Dots
                        var curX = xToPx(simController.positionM)
                        ctx.strokeStyle = "#38bdf8"
                        ctx.lineWidth = 1.75
                        ctx.beginPath()
                        ctx.moveTo(curX, plotY)
                        ctx.lineTo(curX, plotY + plotH)
                        ctx.stroke()

                        function drawDot(val, color) {
                            ctx.beginPath()
                            ctx.arc(curX, yToPx(val), 4.5, 0, Math.PI * 2)
                            ctx.fillStyle = color
                            ctx.fill()
                        }
                        if (window.showCivil) drawDot(simController.currentCivilSpeed, "#f43f5e")
                        if (window.showAtp) drawDot(simController.currentAtpSpeed, "#fbbf24")
                        if (window.showActual) drawDot(simController.currentActualSpeed, "#34d399")

                        // Border Frame
                        ctx.strokeStyle = "#334155"
                        ctx.lineWidth = 1
                        ctx.strokeRect(plotX, plotY, plotW, plotH)
                    }
                }

                // Track Schematic Canvas
                Canvas {
                    id: trackCanvas
                    Layout.fillWidth: true
                    Layout.preferredHeight: 68

                    onPaint: {
                        var ctx = getContext("2d")
                        var w = width
                        var h = height
                        if (w <= 0 || h <= 0) return

                        var plotX = vsCanvas.padLeft
                        var plotW = w - vsCanvas.padLeft - vsCanvas.padRight
                        var totalDist = simController.totalDistance
                        function xToPx(s) { return plotX + (s / totalDist) * plotW }

                        ctx.fillStyle = "#090d16"
                        ctx.fillRect(0, 0, w, h)

                        var railY = 40
                        var segs = simController.segmentsData
                        for (var i = 0; i < segs.length; i++) {
                            var seg = segs[i]
                            var x1 = xToPx(seg.start)
                            var x2 = xToPx(seg.end)
                            var segW = x2 - x1

                            var col = "#334155"
                            if (seg.type === "straight") col = "#0284c7"
                            else if (seg.type === "curve") col = "#e11d48"
                            else if (seg.type === "tunnel") col = "#6366f1"
                            else col = "#0d9488"

                            ctx.fillStyle = col
                            ctx.fillRect(x1 + 1, railY - 3, Math.max(1, segW - 2), 6)

                            // Speed board circle
                            var signX = Math.min(x1 + 14, x2 - 14)
                            if (segW > 28) {
                                ctx.fillStyle = "#1e293b"
                                ctx.strokeStyle = "#f43f5e"
                                ctx.lineWidth = 1.5
                                ctx.beginPath()
                                ctx.arc(signX, 16, 10, 0, Math.PI * 2)
                                ctx.fill()
                                ctx.stroke()

                                ctx.fillStyle = "#f8fafc"
                                ctx.font = "bold 9px Consolas"
                                ctx.textAlign = "center"
                                ctx.textBaseline = "middle"
                                ctx.fillText(seg.speed.toString(), signX, 16)
                            }
                        }

                        // EoA Buffer Stop
                        ctx.fillStyle = "#ef4444"
                        ctx.fillRect(xToPx(totalDist) - 3, railY - 10, 6, 20)

                        // Train Marker
                        var trainX = xToPx(simController.positionM)
                        ctx.fillStyle = "#38bdf8"
                        ctx.fillRect(trainX - 13, railY - 6, 26, 12)
                        ctx.fillStyle = "#0f172a"
                        ctx.fillRect(trainX + 7, railY - 3, 4, 6)
                    }
                }

                // -------------------------------------------------------------
                // 3. PLAYBACK CONTROLS & DISTANCE SLIDER
                // -------------------------------------------------------------
                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 96
                    radius: 12
                    color: "#020617"
                    border.color: "#1e293b"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Button {
                                text: simController.isPlaying ? "❚❚ Pause Sim" : "▶ Simulate Run"
                                onClicked: simController.togglePlayPause()
                                background: Rectangle {
                                    color: "#38bdf8"
                                    radius: 6
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: "#020617"
                                    font.bold: true
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 12; rightPadding: 12
                                }
                            }

                            Button {
                                text: "↺ Reset"
                                onClicked: simController.resetSimulation()
                                background: Rectangle {
                                    color: "#1e293b"
                                    border.color: "#334155"
                                    radius: 6
                                }
                                contentItem: Text {
                                    text: parent.text
                                    color: "#e2e8f0"
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 10; rightPadding: 10
                                }
                            }

                            Item { Layout.fillWidth: true }

                            // Sim Speed Multiplier Buttons (1x, 2x, 5x)
                            Repeater {
                                model: [1, 2, 5]
                                Button {
                                    required property real modelData
                                    text: modelData + "x"
                                    onClicked: simController.simSpeedMultiplier = modelData
                                    background: Rectangle {
                                        radius: 6
                                        color: simController.simSpeedMultiplier === modelData ? "#3338bdf8" : "#0f172a"
                                        border.color: simController.simSpeedMultiplier === modelData ? "#38bdf8" : "#1e293b"
                                    }
                                    contentItem: Text {
                                        text: parent.text
                                        color: simController.simSpeedMultiplier === modelData ? "#38bdf8" : "#94a3b8"
                                        font.family: "Consolas"
                                        font.bold: true
                                        font.pixelSize: 12
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 10; rightPadding: 10
                                    }
                                }
                            }
                        }

                        // Distance Scrubber Slider
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 12
                            Text {
                                text: "Train Position (s):"
                                color: "#cbd5e1"
                                font.pixelSize: 12
                            }
                            Slider {
                                id: posSlider
                                Layout.fillWidth: true
                                from: 0
                                to: simController.totalDistance
                                stepSize: 5
                                value: simController.positionM
                                onMoved: {
                                    simController.setPlaying(false)
                                    simController.positionM = value
                                }
                            }
                            Text {
                                text: Math.round(simController.positionM) + " m / 5,000 m"
                                color: "#38bdf8"
                                font.family: "Consolas"
                                font.bold: true
                                font.pixelSize: 12
                            }
                        }
                    }
                }
            }
        }
    }
}
