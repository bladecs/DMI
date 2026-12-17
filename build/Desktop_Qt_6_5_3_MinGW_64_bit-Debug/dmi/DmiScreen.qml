import QtQuick
import QtQuick.Controls
import "gauge.js" as G

Item {
    id: dmi
    width: 640
    height: 480

    // ── ETCS color palette (ERA Table 4) ───────────────────────────────
    readonly property string cWhite:  "#ffffff"
    readonly property string cGrey:   "#c3c3c3"
    readonly property string cMGrey:  "#969696"
    readonly property string cDGrey:  "#555555"
    readonly property string cYellow: "#dfdf00"
    readonly property string cOrange: "#ea9100"
    readonly property string cRed:    "#bf0002"
    readonly property string fontFamily: "sans-serif"
    function px(n) { return n }

    // ── Mode → symbol asset for B7 (ERA Table A.1) ──────────────────
    function modeSymbol(m) {
        if (m === "SH") return "qrc:/assets/symbols/Mode/MO_01.bmp"
        if (m === "TR") return "qrc:/assets/symbols/Mode/MO_04.bmp"
        if (m === "PT") return "qrc:/assets/symbols/Mode/MO_06.bmp"
        if (m === "OS") return "qrc:/assets/symbols/Mode/MO_07.bmp"
        if (m === "SR") return "qrc:/assets/symbols/Mode/MO_09.bmp"
        if (m === "FS") return "qrc:/assets/symbols/Mode/MO_11.bmp"
        if (m === "NL") return "qrc:/assets/symbols/Mode/MO_12.bmp"
        if (m === "SB") return "qrc:/assets/symbols/Mode/MO_13.bmp"
        if (m === "RV") return "qrc:/assets/symbols/Mode/MO_14.bmp"
        if (m === "UN") return "qrc:/assets/symbols/Mode/MO_16.bmp"
        if (m === "SF") return "qrc:/assets/symbols/Mode/MO_18.bmp"
        if (m === "SN") return "qrc:/assets/symbols/Mode/MO_19.bmp"
        if (m === "LS") return "qrc:/assets/symbols/Mode/MO_21.bmp"
        if (m === "AD") return "qrc:/assets/symbols/Mode/MO_23.bmp"
        if (m === "SM") return "qrc:/assets/symbols/Mode/MO_24.bmp"
        return ""  // IS: shown other way, no B7 symbol
    }

    // ── Level → symbol asset for C8 (ERA Table A.2) ─────────────────
    function levelSymbol(l) {
        if (l === "L0")  return "qrc:/assets/symbols/Level/LE_01.bmp"
        if (l === "NTC") return "qrc:/assets/symbols/Level/LE_02.bmp"
        if (l === "L1")  return "qrc:/assets/symbols/Level/LE_03.bmp"
        if (l === "L2")  return "qrc:/assets/symbols/Level/LE_04.bmp"
        if (l === "L3")  return "qrc:/assets/symbols/Level/LE_05.bmp"
        return "qrc:/assets/symbols/Level/LE_04.bmp"
    }
    // ── Mode ack → symbol for C1 (MO02/05/08/10/15/17/20/22) ────────
    function modeAckSymbol(m) {
        if (m === "SH") return "qrc:/assets/symbols/Mode/MO_02.bmp"
        if (m === "TR") return "qrc:/assets/symbols/Mode/MO_05.bmp"
        if (m === "OS") return "qrc:/assets/symbols/Mode/MO_08.bmp"
        if (m === "SR") return "qrc:/assets/symbols/Mode/MO_10.bmp"
        if (m === "RV") return "qrc:/assets/symbols/Mode/MO_15.bmp"
        if (m === "UN") return "qrc:/assets/symbols/Mode/MO_17.bmp"
        if (m === "SN") return "qrc:/assets/symbols/Mode/MO_20.bmp"
        if (m === "LS") return "qrc:/assets/symbols/Mode/MO_22.bmp"
        return ""
    }
    // ── Level announcement → symbol for C1 (LE06/08/10/12) ──────────
    function levelAnnouncementSymbol(l) {
        if (l === "L0")  return "qrc:/assets/symbols/Level/LE_06.bmp"
        if (l === "NTC") return "qrc:/assets/symbols/Level/LE_08.bmp"
        if (l === "L1")  return "qrc:/assets/symbols/Level/LE_10.bmp"
        if (l === "L2")  return "qrc:/assets/symbols/Level/LE_12.bmp"
        return ""
    }
    // ── Track condition symbol path (TC or LX) ───────────────────────
    function tcPath(tc) {
        if (!tc || tc === "") return ""
        if (tc.startsWith("LX"))
            return "qrc:/assets/symbols/Level Crossing/" + tc + ".bmp"
        return "qrc:/assets/symbols/Track Conditions/" + tc + ".bmp"
    }

    // ── DMI state (driven by EVC / demo) ──────────────────────────────
    property real   v:          138
    property real   speedRange: 400
    property string supervisionStatus: "OvS"
    property real   perm:       64
    property real   sbiLimit:   80
    property bool   targetMode: false
    property real   vt:         30
    property string mode:       "FS"
    property string level:      "L2"
    property string monitoring: "TSM"
    property real   vsbi:       90
    property real   targetDistance:    940
    property real   maxTargetDistance: 1000
    property real   vRelease:          2
    property int    planRange:  4000
    property bool   geoPositionRequest: false
    property string radioStatus:        "Up"   // "Up" / "None" / "Lost"
    property bool   adhesionSlippery:   false
    property bool   overrideActive:     false
    property bool   reversingPermitted: false
    property string modeAckRequest:     ""     // mode code: "SH"/"TR"/"OS"/"SR"/"RV"/"UN"/"SN"/"LS"
    property string levelAnnouncement:  ""     // "L0" / "NTC" / "L1" / "L2"
    property var    trackConditions:    []     // up to 3 items, e.g. ["TC_06","TC_14"]
    property string smDirection:        ""     // "FWD" or "BWD" (Supervised Manoeuvre)
    property string atoG1:    ""    // ATO symbol name for G1, e.g. "ATO_01"
    property string atoG2:    ""    // ATO symbol for G2 (individual, only when g2g4Text is "")
    property string atoG3:    ""    // ATO symbol for G3 (individual)
    property string atoG4:    ""    // ATO symbol for G4 (individual)
    property string g2g4Text: ""    // merged G2–G4 text; "" means show individual cells
    property string atoG5:    ""    // ATO symbol name for G5
    property var    messages:           []     // array of {text, important} — newest first
    property int    messageOffset:      0      // scroll position (0 = top/newest)

    onMessagesChanged: { if (messageOffset >= messages.length) messageOffset = 0 }

    property string pointerColor: supervisionStatus === "IntS"                 ? cRed
                                : (supervisionStatus === "WaS" ||
                                   supervisionStatus === "OvS")                ? cOrange
                                : supervisionStatus === "IndS"                 ? cYellow
                                : cGrey

    // ── Z (top bar 640×15, layer 0) ───────────────────────────────────
    Rectangle {
        x: 0; y: 0; width: 640; height: 15
        color: "#031122"
    }

    // ── main content (y:15 offset) ────────────────────────────────────
    Item {
        x: 0; y: 15
        width: 640; height: 450

        // ── A1 (54×54): TTI / LSSMA placeholder ──────────────────────
        GridCell { x: 0; y: 0; width: 54; height: 54; label: "" }

        // ── A2 (54×30): distance-to-target digital ───────────────────
        Rectangle {
            x: 0; y: 54; width: 54; height: 30
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                    Text {
                        anchors.right: parent.right
                        anchors.rightMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: dmi.targetDistance > 0
                              ? (Math.round(dmi.targetDistance / 10) * 10).toString()
                              : ""
                        color: dmi.cGrey
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignRight
                    }
                }
            }
        }

        // ── A3 (54×191): distance bar + scale ─────────────────────────
        Rectangle {
            x: 0; y: 84; width: 54; height: 191
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    id: a3Content
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"

                    function specY(d) {
                        if (d <= 0)   return 185
                        if (d <= 100) return 185 - 33 * d / 100
                        return 152 - 153 * Math.log(d / 100) / Math.LN10
                    }
                    function innerY(d) {
                        return Math.max(0, Math.min(height - 1, specY(d) - 2))
                    }

                    Repeater {
                        model: [0, 100, 200, 300, 400, 500, 600, 700, 800, 900, 1000]
                        delegate: Rectangle {
                            readonly property bool major: (modelData === 0 ||
                                                           modelData === 500 ||
                                                           modelData === 1000)
                            y: a3Content.innerY(modelData) - (major ? 1 : 0)
                            x: major ? 10 : 14
                            width: major ? 13 : 9
                            height: major ? 2 : 1
                            color: dmi.cGrey
                        }
                    }

                    Rectangle {
                        x: 27
                        y: a3Content.innerY(Math.min(dmi.targetDistance, 1000))
                        width: 10
                        height: a3Content.innerY(0) -
                                a3Content.innerY(Math.min(dmi.targetDistance, 1000))
                        color: dmi.cGrey
                    }
                }
            }
        }

        // ── A4 (54×25): adhesion slippery — ST02 when active ─────────
        Rectangle {
            x: 0; y: 275; width: 54; height: 25
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 52; height: 21; smooth: false
                        visible: dmi.adhesionSlippery
                        source: "qrc:/assets/symbols/Status/ST_02.bmp"
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }

        // ── B area background ─────────────────────────────────────────
        Rectangle {
            x: 54; y: 0; width: 280; height: 300
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                }
            }
        }

        // ── Speedometer Canvas ────────────────────────────────────────
        Canvas {
            id: gauge
            x: 0; y: 0; width: 640; height: 480
            readonly property real cx: 194
            readonly property real cy: 150
            property var deps: [dmi.v, dmi.perm, dmi.vt, dmi.targetMode,
                                 dmi.supervisionStatus, dmi.speedRange, dmi.mode,
                                 dmi.monitoring, dmi.vRelease, dmi.vsbi]
            onDepsChanged: requestPaint()
            Component.onCompleted: requestPaint()

            onPaint: G.draw(getContext("2d"), {
                v:          dmi.v,
                perm:       dmi.perm,
                vt:         dmi.vt,
                vRelease:   dmi.vRelease,
                vsbi:       dmi.vsbi,
                maxV:       dmi.speedRange,
                mode:       dmi.mode,
                monitoring: dmi.monitoring,
                status:     dmi.supervisionStatus,
                targetMode: dmi.targetMode,
                fontFamily: dmi.fontFamily,
                px:         function(n) { return dmi.px(n) }
            }, cx, cy)
        }

        // ── B sub-indicators (layer -2) ───────────────────────────────
        // B6 release speed
        Rectangle {
            x: 62; y: 256; width: 36; height: 36
            color: "#031122"
            border.color: "#081839"
            border.width: 1
            Text {
                anchors.centerIn: parent
                text: dmi.vt > 0 ? Math.round(dmi.vt).toString() : ""
                color: dmi.pointerColor
                font.pixelSize: 16
                font.bold: true
            }
        }
        // B3/B4/B5: track conditions queue — TC01–TC37, LX01
        Repeater {
            model: 3
            Rectangle {
                x: 140 + index * 36; y: 256; width: 36; height: 36
                color: "#031122"; border.color: "#081839"; border.width: 1
                Image {
                    anchors.fill: parent; anchors.margins: 2; smooth: false
                    visible: dmi.trackConditions.length > index
                    source: dmi.trackConditions.length > index
                            ? dmi.tcPath(dmi.trackConditions[index]) : ""
                    fillMode: Image.PreserveAspectFit
                }
            }
        }
        // B8: SM direction (SM01/SM02) or LS indicator (LS_01)
        Rectangle {
            x: 176; y: 198; width: 36; height: 36
            color: "#031122"; border.color: "#081839"; border.width: 1
            Image {
                anchors.fill: parent; anchors.margins: 2; smooth: false
                fillMode: Image.PreserveAspectFit
                visible: source !== ""
                source: {
                    if (dmi.mode === "SM") {
                        if (dmi.smDirection === "FWD")
                            return "qrc:/assets/symbols/Supervised Manoeuvre/SM01.bmp"
                        if (dmi.smDirection === "BWD")
                            return "qrc:/assets/symbols/Supervised Manoeuvre/SM02.bmp"
                    }
                    if (dmi.mode === "LS")
                        return "qrc:/assets/symbols/Limited Supervision/LS_01.bmp"
                    return ""
                }
            }
        }
        // B7 mode symbol — dynamic per ERA Table A.1
        Rectangle {
            x: 290; y: 256; width: 36; height: 36
            color: "#031122"; border.color: "#081839"; border.width: 1
            Image {
                anchors.fill: parent
                anchors.margins: 1
                source: dmi.modeSymbol(dmi.mode)
                fillMode: Image.PreserveAspectFit
                smooth: false
                visible: source !== ""
            }
        }

        // ── D area (planning, layer -1) ───────────────────────────────
        Rectangle {
            x: 334; y: 0; width: 246; height: 300
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"

                    PlanningView {
                        x: 1; y: 16
                        width: 244; height: 269
                        clip: true
                        planRange: dmi.planRange
                        mode: dmi.mode
                    }
                }
            }
        }

        // D9 zoom up [Scale Up] — NA03/NA05, 40×30
        Rectangle {
            x: 334; y: 285; width: 40; height: 30
            color: "#031122"
            Image {
                anchors.centerIn: parent
                width: 12; height: 12
                smooth: false
                source: dmi.planRange > 1000
                        ? "qrc:/assets/symbols/Navigation/NA_03.bmp"
                        : "qrc:/assets/symbols/Navigation/NA_05.bmp"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    var ranges = [1000, 2000, 4000, 8000, 16000, 32000]
                    var idx = ranges.indexOf(dmi.planRange)
                    if (idx > 0) dmi.planRange = ranges[idx - 1]
                }
            }
        }

        // D12 zoom down [Scale Down] — NA04/NA06, 40×30
        Rectangle {
            x: 334; y: 0; width: 40; height: 30
            color: "#031122"
            Image {
                anchors.centerIn: parent
                width: 12; height: 12
                smooth: false
                source: dmi.planRange < 32000
                        ? "qrc:/assets/symbols/Navigation/NA_04.bmp"
                        : "qrc:/assets/symbols/Navigation/NA_06.bmp"
            }
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    var ranges = [1000, 2000, 4000, 8000, 16000, 32000]
                    var idx = ranges.indexOf(dmi.planRange)
                    if (idx < ranges.length - 1) dmi.planRange = ranges[idx + 1]
                }
            }
        }

        // ── C area ────────────────────────────────────────────────────
        // C8 (0,300,54,25): level
        Rectangle {
            x: 0; y: 300; width: 54; height: 25
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent
                        width: 52; height: 21
                        smooth: false
                        source: dmi.levelSymbol(dmi.level)
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
        // C9 (0,325,54,25): brake intervention — only visible in IntS (ERA §4.6.3)
        Rectangle {
            x: 0; y: 325; width: 54; height: 25
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent
                        width: 52; height: 21
                        smooth: false
                        visible: dmi.supervisionStatus === "IntS"
                        source: "qrc:/assets/symbols/Status/ST_01.bmp"
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
        GridCell { x: 54;  y: 300; width: 37; height: 50; label: "" }
        GridCell { x: 91;  y: 300; width: 37; height: 50; label: "" }
        GridCell { x: 128; y: 300; width: 37; height: 50; label: "" }
        // C1 (165,300,58,50): mode ack (priority) or level announcement
        Rectangle {
            x: 165; y: 300; width: 58; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 46; height: 46; smooth: false
                        visible: dmi.modeAckRequest !== "" || dmi.levelAnnouncement !== ""
                        source: dmi.modeAckRequest !== ""
                                ? dmi.modeAckSymbol(dmi.modeAckRequest)
                                : dmi.levelAnnouncementSymbol(dmi.levelAnnouncement)
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
        GridCell { x: 223; y: 300; width: 37; height: 50; label: "" }
        // C6 (260,300,37,50): reversing permitted — ST06
        Rectangle {
            x: 260; y: 300; width: 37; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 32; height: 32; smooth: false
                        visible: dmi.reversingPermitted
                        source: "qrc:/assets/symbols/Status/ST_06.bmp"
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
        // C7 (297,300,37,50): override active — MO03
        Rectangle {
            x: 297; y: 300; width: 37; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 32; height: 32; smooth: false
                        visible: dmi.overrideActive
                        source: "qrc:/assets/symbols/Mode/MO_03.bmp"
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }

        // ── E area ────────────────────────────────────────────────────
        // E1 (0,350,54,25): radio status — ST03 (safe connection up) / ST04 (lost)
        Rectangle {
            x: 0; y: 350; width: 54; height: 25
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 52; height: 21; smooth: false
                        visible: dmi.radioStatus !== "None"
                        source: dmi.radioStatus === "Up"
                                ? "qrc:/assets/symbols/Status/ST_03.bmp"
                                : dmi.radioStatus === "Lost"
                                ? "qrc:/assets/symbols/Status/ST_04.bmp"
                                : ""
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }
        GridCell { x: 0; y: 375; width: 54; height: 25; label: "" }
        GridCell { x: 0; y: 400; width: 54; height: 25; label: "" }
        GridCell { x: 0; y: 425; width: 54; height: 25; label: "" }

        // E5–E9: text message rows (5 visible, newest first)
        Rectangle {
            x: 54; y: 350; width: 234; height: 100
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Column {
                        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top
                        Repeater {
                            model: 5
                            Item {
                                width: parent.width; height: 20
                                property int    mi:  dmi.messageOffset + index
                                property var    msg: mi < dmi.messages.length ? dmi.messages[mi] : null
                                Rectangle {
                                    anchors.fill: parent
                                    color: index % 2 === 1 ? "#07183a" : "transparent"
                                    visible: parent.msg !== null
                                }
                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.left: parent.left; anchors.leftMargin: 6
                                    anchors.right: parent.right; anchors.rightMargin: 4
                                    visible: parent.msg !== null
                                    text: parent.msg ? parent.msg.text : ""
                                    color: parent.msg && parent.msg.important ? dmi.cYellow : dmi.cGrey
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                        }
                    }
                }
            }
        }

        // E10 scroll up: NA13 active / NA15 disabled
        Rectangle {
            x: 288; y: 350; width: 46; height: 50
            color: "#031122"
            Image {
                anchors.centerIn: parent; width: 32; height: 32; smooth: false
                fillMode: Image.PreserveAspectFit
                source: dmi.messageOffset > 0
                        ? "qrc:/assets/symbols/Navigation/NA_13.bmp"
                        : "qrc:/assets/symbols/Navigation/NA_15.bmp"
            }
            MouseArea {
                anchors.fill: parent
                enabled: dmi.messageOffset > 0
                onClicked: dmi.messageOffset = Math.max(0, dmi.messageOffset - 1)
            }
        }
        // E11 scroll down: NA14 active / NA16 disabled
        Rectangle {
            x: 288; y: 400; width: 46; height: 50
            color: "#031122"
            Image {
                anchors.centerIn: parent; width: 32; height: 32; smooth: false
                fillMode: Image.PreserveAspectFit
                source: (dmi.messageOffset + 5) < dmi.messages.length
                        ? "qrc:/assets/symbols/Navigation/NA_14.bmp"
                        : "qrc:/assets/symbols/Navigation/NA_16.bmp"
            }
            MouseArea {
                anchors.fill: parent
                enabled: (dmi.messageOffset + 5) < dmi.messages.length
                onClicked: dmi.messageOffset = Math.min(dmi.messages.length - 5, dmi.messageOffset + 1)
            }
        }

        // ── G area ────────────────────────────────────────────────────
        // G1: ATO symbol
        Rectangle {
            x: 334; y: 300; width: 49; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 36; height: 36; smooth: false
                        fillMode: Image.PreserveAspectFit
                        visible: dmi.atoG1 !== ""
                        source: dmi.atoG1 !== ""
                                ? "qrc:/assets/symbols/ATO/" + dmi.atoG1 + ".bmp" : ""
                    }
                }
            }
        }
        // G2 individual (hidden when merged text is active)
        Rectangle {
            x: 383; y: 300; width: 49; height: 50
            visible: dmi.g2g4Text === ""
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 36; height: 36; smooth: false
                        fillMode: Image.PreserveAspectFit
                        visible: dmi.atoG2 !== ""
                        source: dmi.atoG2 !== ""
                                ? "qrc:/assets/symbols/ATO/" + dmi.atoG2 + ".bmp" : ""
                    }
                }
            }
        }
        // G3 individual
        Rectangle {
            x: 432; y: 300; width: 49; height: 50
            visible: dmi.g2g4Text === ""
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 36; height: 36; smooth: false
                        fillMode: Image.PreserveAspectFit
                        visible: dmi.atoG3 !== ""
                        source: dmi.atoG3 !== ""
                                ? "qrc:/assets/symbols/ATO/" + dmi.atoG3 + ".bmp" : ""
                    }
                }
            }
        }
        // G4 individual
        Rectangle {
            x: 481; y: 300; width: 49; height: 50
            visible: dmi.g2g4Text === ""
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 36; height: 36; smooth: false
                        fillMode: Image.PreserveAspectFit
                        visible: dmi.atoG4 !== ""
                        source: dmi.atoG4 !== ""
                                ? "qrc:/assets/symbols/ATO/" + dmi.atoG4 + ".bmp" : ""
                    }
                }
            }
        }
        // G2–G4 merged: shown when g2g4Text is set, spans all three cells
        Rectangle {
            x: 383; y: 300; width: 147; height: 50
            visible: dmi.g2g4Text !== ""
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Text {
                        anchors.centerIn: parent
                        anchors.left: parent.left; anchors.leftMargin: 8
                        anchors.right: parent.right; anchors.rightMargin: 8
                        text: dmi.g2g4Text
                        color: dmi.cGrey
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }
            }
        }
        // G5: ATO symbol
        Rectangle {
            x: 530; y: 300; width: 50; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent; anchors.topMargin: 1; anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent; anchors.bottomMargin: 1; anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent; width: 36; height: 36; smooth: false
                        fillMode: Image.PreserveAspectFit
                        visible: dmi.atoG5 !== ""
                        source: dmi.atoG5 !== ""
                                ? "qrc:/assets/symbols/ATO/" + dmi.atoG5 + ".bmp" : ""
                    }
                }
            }
        }

        // G6–G10 layer 0 (no border)
        Rectangle { x: 334; y: 350; width: 49; height: 50; color: "#031122" }
        Rectangle { x: 383; y: 350; width: 49; height: 50; color: "#031122" }
        Rectangle { x: 432; y: 350; width: 49; height: 50; color: "#031122" }
        Rectangle { x: 481; y: 350; width: 49; height: 50; color: "#031122" }
        Rectangle { x: 530; y: 350; width: 50; height: 50; color: "#031122" }

        GridCell { x: 334; y: 400; width: 63;  height: 50; label: "" }

        // G12: geo position request (DR03) — only on active driver request
        Rectangle {
            x: 397; y: 400; width: 120; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                    Image {
                        anchors.centerIn: parent
                        width: 32; height: 32
                        smooth: false
                        visible: dmi.geoPositionRequest
                        source: "qrc:/assets/symbols/Driver Request/DR_03.bmp"
                        fillMode: Image.PreserveAspectFit
                    }
                }
            }
        }

        // G13: local time hh:mm:ss (§8.4.3)
        Rectangle {
            x: 517; y: 400; width: 63; height: 50
            color: "#000000"
            Rectangle {
                anchors.fill: parent
                anchors.topMargin: 1
                anchors.leftMargin: 1
                color: "#081839"
                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 1
                    anchors.rightMargin: 1
                    color: "#031122"
                    Text {
                        id: clockText
                        anchors.centerIn: parent
                        color: dmi.cGrey
                        font.pixelSize: 11
                        text: Qt.formatTime(new Date(), "hh:mm:ss")
                    }
                }
            }
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            onTriggered: clockText.text = Qt.formatTime(new Date(), "hh:mm:ss")
        }

        // ── F column buttons ──────────────────────────────────────────
        component FBtn: Item {
            property string label: ""
            property string symbolSource: ""
            Rectangle {
                anchors.fill: parent
                color: "#000000"
                Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: 1
                    anchors.leftMargin: 1
                    color: "#081839"
                    Rectangle {
                        anchors.fill: parent
                        anchors.bottomMargin: 1
                        anchors.rightMargin: 1
                        color: "#031122"
                        Rectangle {
                            anchors.fill: parent
                            anchors.bottomMargin: 1
                            anchors.rightMargin: 1
                            color: "#000000"
                        }
                    }
                }
            }
            Text {
                visible: parent.symbolSource === ""
                anchors.centerIn: parent
                text: parent.label
                color: "#c3c3c3"
                font.pixelSize: 14
                horizontalAlignment: Text.AlignHCenter
            }
            Image {
                visible: parent.symbolSource !== ""
                anchors.centerIn: parent
                width: 32; height: 32
                smooth: false
                source: parent.symbolSource
                fillMode: Image.PreserveAspectFit
            }
        }

        FBtn { x: 580; y: 0;   width: 60; height: 50; label: "Main" }
        FBtn { x: 580; y: 50;  width: 60; height: 50; label: "Over-\nride" }
        FBtn { x: 580; y: 100; width: 60; height: 50; label: "Data\nview" }
        FBtn { x: 580; y: 150; width: 60; height: 50; label: "Spec" }
        FBtn {
            x: 580; y: 200; width: 60; height: 50
            symbolSource: "qrc:/assets/symbols/Setting/SE_04.bmp"
        }
        Rectangle { x: 580; y: 250; width: 60; height: 50; color: "#031122" }
        Rectangle { x: 580; y: 300; width: 60; height: 50; color: "#031122" }
        Rectangle { x: 580; y: 350; width: 60; height: 50; color: "#031122" }
        Rectangle { x: 580; y: 400; width: 60; height: 50; color: "#031122" }

    } // end main content Item

    // ── Y (bottom bar 640×15) ─────────────────────────────────────────
    Rectangle {
        x: 0; y: 465; width: 640; height: 15
        color: "#031122"
    }
}
