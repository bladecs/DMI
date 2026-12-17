import QtQuick
import "gauge.js" as G

Item {
    id: dmi
    width: 640
    height: 480

    // ── ETCS color palette (ERA Table 4 – 24-bit RGB) ──────────────────
    readonly property string cWhite:  "#ffffff"   // nr 1  255,255,255
    readonly property string cGrey:   "#c3c3c3"   // nr 3  195,195,195
    readonly property string cMGrey:  "#969696"   // nr 4  150,150,150
    readonly property string cDGrey:  "#555555"   // nr 5   85, 85, 85
    readonly property string cYellow: "#dfdf00"   // nr 8  223,223,  0
    readonly property string cOrange: "#ea9100"   // nr 9  234,145,  0
    readonly property string cRed:    "#bf0002"   // nr 10 191,  0,  2
    readonly property string fontFamily: "sans-serif"
    function px(n) { return n }

    // ── Speedometer state ──────────────────────────────────────────────
    property real   v:          138
    property real   speedRange: 400
    property string supervisionStatus: "OvS"
    property real   perm:       64
    property real   sbiLimit:   80
    property bool   targetMode: false
    property real   vt:         30
    property var    noMonitor:  []
    property string mode:       "FS"
    property real   targetDistance:    940
    property real   maxTargetDistance: 1000
    property real   vRelease:          2

    property string pointerColor: supervisionStatus === "IntS"                       ? cRed
                                : (supervisionStatus === "WaS" ||
                                   supervisionStatus === "OvS")                      ? cOrange
                                : supervisionStatus === "IndS"                       ? cYellow
                                : cGrey
    property string digitColor: "#000000"

    onVChanged:                 gauge.requestPaint()
    onPermChanged:              gauge.requestPaint()
    onSbiLimitChanged:          gauge.requestPaint()
    onSpeedRangeChanged:        gauge.requestPaint()
    onSupervisionStatusChanged: gauge.requestPaint()
    onTargetModeChanged:        gauge.requestPaint()
    onVtChanged:                gauge.requestPaint()
    onModeChanged:              gauge.requestPaint()
    onPointerColorChanged:      gauge.requestPaint()

    // ── Z (top header bar 640×15) ──────────────────────────────────────
    GridCell { x:0; y:0; width:640; height:15; label:"Z"; labelSize:7 }

    // ── main content (y:15 offset, all coordinates below are unchanged) ─
    Item {
        x: 0; y: 15
        width: 640; height: 450

    // ── A column ───────────────────────────────────────────────────────
    GridCell { x:0; y:0;   width:54; height:54;  label:"A1\n54×54" }
    GridCell { x:0; y:54;  width:54; height:30;  label:"A2\n54×30" }
    // A3: ruler (kiri, sqrt-spacing) + bar (kanan, fill dari bawah), bottom sejajar
    Rectangle {
        x:0; y:84; width:54; height:191
        color: "#081839"
        Rectangle {
            anchors { fill: parent; topMargin: 1; leftMargin: 1 }
            color: "#294a6b"
            Rectangle {
                anchors { fill: parent; bottomMargin: 1; rightMargin: 1 }
                color: "#031122"

                // "940" — pojok kanan atas, tepat di atas bar
                Text {
                    id: a3Label
                    anchors { top: parent.top; topMargin: 2; right: parent.right; rightMargin: 2 }
                    text: dmi.targetDistance > 0 ? Math.round(dmi.targetDistance).toString() : ""
                    color: dmi.cGrey
                    font.pixelSize: 10
                    font.bold: true
                }

                // ruler kiri: tick-only, right-justified, sqrt-spacing, 0/500/1000 bold+panjang
                Item {
                    id: a3Ruler
                    anchors {
                        top: a3Label.bottom; topMargin: 2
                        bottom: parent.bottom; bottomMargin: 3
                        left: parent.left; leftMargin: 3
                    }
                    width: 20

                    Repeater {
                        model: [0, 100, 250, 300, 400, 500, 600, 700, 800, 900, 1000]
                        delegate: Rectangle {
                            readonly property bool major: modelData === 0 || modelData === 500 || modelData === 1000
                            readonly property real frac: modelData / dmi.maxTargetDistance
                            y: Math.max(0, Math.round((a3Ruler.height - 1) * (1 - Math.sqrt(frac))) - (major ? 1 : 0))
                            anchors.right: parent.right
                            width:  major ? 14 : 7
                            height: major ? 2  : 1
                            color: dmi.cGrey
                        }
                    }
                }

                // bar kanan: fill dari bawah, proporsional ke targetDistance
                Item {
                    anchors {
                        top: a3Label.bottom; topMargin: 2
                        bottom: parent.bottom; bottomMargin: 3
                        right: parent.right; rightMargin: 3
                    }
                    width: 14

                    Rectangle {
                        anchors { bottom: parent.bottom; left: parent.left; right: parent.right }
                        height: parent.height * Math.min(dmi.targetDistance / dmi.maxTargetDistance, 1.0)
                        color: dmi.cGrey
                    }
                }
            }
        }
    }
    GridCell { x:0; y:275; width:54; height:25;  label:"A4 54×25"; labelSize:7 }

    // ── B area background (bevel border; Canvas draws speedometer on top) ──
    Rectangle {
        x:54; y:0; width:280; height:300
        color: "#081839"
        Rectangle {
            anchors { fill: parent; topMargin: 1; leftMargin: 1 }
            color: "#294a6b"
            Rectangle { anchors { fill: parent; bottomMargin: 1; rightMargin: 1 } color: "#031122" }
        }
    }

    // ── Speedometer Canvas (full-screen overlay, draws only in B area) ─
        Canvas {
            id: gauge
            x: 0; y: 0; width: 640; height: 480
            readonly property real cx: 194
            readonly property real cy: 165

            // ── PREVIEW UI tanpa backend ────────────────────────────────
            // Isi nilai di bawah untuk ngetes tampilan. -1 / "" = pakai data dmi.
            // Contoh persis seperti gambar target:
            //   previewStatus: "OvS"; previewV: 67; previewPerm: 50; previewVt: 30
            property string previewStatus: ""
            property real   previewV:    -1
            property real   previewPerm: -1
            property real   previewVt:   -1

            readonly property string status: previewStatus !== "" ? previewStatus : dmi.supervisionStatus
            readonly property real   vNow:   previewV    >= 0 ? previewV    : dmi.v
            readonly property real   vPerm:  previewPerm >= 0 ? previewPerm : dmi.perm
            readonly property real   vTgt:   previewVt   >= 0 ? previewVt   : dmi.vt
            readonly property bool   tgtMode: previewVt  >= 0 ? true        : dmi.targetMode

            // Kalau salah satu nilai ini berubah → gambar ulang
            property var deps: [vNow, vPerm, vTgt, tgtMode, status, dmi.speedRange, dmi.mode]
            onDepsChanged: requestPaint()
            Component.onCompleted: requestPaint()

            onPaint: G.draw(getContext("2d"), {
                v:          vNow,
                perm:       vPerm,
                vt:         vTgt,
                maxV:       dmi.speedRange,
                status:     status,
                targetMode: tgtMode,
                noMonitor:  dmi.noMonitor.indexOf(dmi.mode) >= 0,
                fontFamily: dmi.fontFamily,
                px:         function (n) { return dmi.px(n) }
            }, cx, cy)
        }
     // ── B area indicators (after Canvas = rendered on top) ─────────────
    // B6 = B8 target speed display
    Rectangle { x:54;  y:264; width:36; height:36; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text: dmi.vt > 0 ? Math.round(dmi.vt).toString() : ""
               color: dmi.pointerColor; font.pixelSize:16; font.bold:true } }
    Rectangle { x:140; y:264; width:36; height:36; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"B3"; color:"#969696"; font.pixelSize:8 } }
    Rectangle { x:176; y:264; width:36; height:36; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"B4"; color:"#969696"; font.pixelSize:8 } }
    Rectangle { x:212; y:264; width:36; height:36; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"B5"; color:"#969696"; font.pixelSize:8 } }

    // B7: mode symbol — image inset 5px so grid border stays visible
    Rectangle {
        x:298; y:264; width:36; height:36
        color:"#031122"; border.color:"#294a6b"; border.width:1
        Image {
            anchors { fill:parent; margins:1 }
            source: "qrc:/assets/symbols/Mode/MO_11.bmp"
            fillMode: Image.PreserveAspectFit
            smooth: false
        }
    }

    // ── D header ───────────────────────────────────────────────────────
    GridCell { x:334; y:0; width:40;  height:15; label:"D12"; labelSize:7; innerColor:"#081839" }
    GridCell { x:374; y:0; width:166; height:15; label:"D13"; labelSize:7; innerColor:"#081839" }
    GridCell { x:540; y:0; width:40;  height:15; label:"D14"; labelSize:7; innerColor:"#081839" }

    // ── D columns ──────────────────────────────────────────────────────
    GridCell { x:334; y:15; width:40;  height:270; label:"D1" }
    GridCell { x:374; y:15; width:25;  height:270; label:"D2"; labelRotation:-90 }
    GridCell { x:399; y:15; width:25;  height:270; label:"D3"; labelRotation:-90 }
    GridCell { x:424; y:15; width:25;  height:270; label:"D4"; labelRotation:-90 }
    GridCell { x:449; y:15; width:14;  height:270; label:"D5"; labelRotation:-90 }
    GridCell { x:463; y:15; width:24;  height:270; label:"D6"; labelRotation:-90 }
    GridCell { x:487; y:15; width:93;  height:270; label:"D7" }

    // ── D footer ───────────────────────────────────────────────────────
    GridCell { x:334; y:285; width:40;  height:15; label:"D9";  labelSize:7; innerColor:"#081839" }
    GridCell { x:374; y:285; width:166; height:15; label:"D10"; labelSize:7; innerColor:"#081839" }
    GridCell { x:540; y:285; width:40;  height:15; label:"D11"; labelSize:7; innerColor:"#081839" }

    // ── C area ─────────────────────────────────────────────────────────
    GridCell { x:0; y:300; width:54; height:25; label:"" }
    Image {
        x:1; y:302; width:52; height:22
        source: "qrc:/assets/symbols/Level/LE_04.bmp"
        fillMode: Image.PreserveAspectFit
        smooth: false
    }
    GridCell { x:0;   y:325; width:54; height:25; label:"" }
    Image {
        x:1; y:326; width:52; height:23
        source: "qrc:/assets/symbols/Status/ST_01.bmp"
        fillMode: Image.PreserveAspectFit
        smooth: false
    }
    GridCell { x:54;  y:300; width:37; height:50; label:"C2";  labelSize:7 }
    GridCell { x:91;  y:300; width:37; height:50; label:"C3";  labelSize:7 }
    GridCell { x:128; y:300; width:58; height:50; label:"C4";  labelSize:7 }
    GridCell { x:186; y:300; width:37; height:50; label:"C1";  labelSize:7 }
    GridCell { x:223; y:300; width:37; height:50; label:"C5";  labelSize:7 }
    GridCell { x:260; y:300; width:37; height:50; label:"C6";  labelSize:7 }
    GridCell { x:297; y:300; width:37; height:50; label:"C7";  labelSize:7 }

    // ── E area ─────────────────────────────────────────────────────────
    GridCell { x:0; y:350; width:54; height:25; label:"E1"; labelSize:7 }
    GridCell { x:0; y:375; width:54; height:25; label:"E2"; labelSize:7 }
    GridCell { x:0; y:400; width:54; height:25; label:"E3"; labelSize:7 }
    GridCell { x:0; y:425; width:54; height:25; label:"E4"; labelSize:7 }

    GridCell { x:54; y:350; width:234; height:20; label:"E5"; labelSize:7 }
    GridCell { x:54; y:370; width:234; height:20; label:"E6"; labelSize:7 }
    GridCell { x:54; y:390; width:234; height:20; label:"E7"; labelSize:7 }
    GridCell { x:54; y:410; width:234; height:20; label:"E8"; labelSize:7 }
    GridCell { x:54; y:430; width:234; height:20; label:"E9"; labelSize:7 }

    GridCell { x:288; y:350; width:46; height:50; label:"E10"; labelSize:7 }
    Image {
        x:289; y:351; width:44; height:48
        source: "qrc:/assets/symbols/Navigation/NA_13.bmp"
        fillMode: Image.PreserveAspectFit
        smooth: false
    }
    GridCell { x:288; y:400; width:46; height:50; label:"E11"; labelSize:7 }
    Image {
        x:289; y:401; width:44; height:48
        source: "qrc:/assets/symbols/Navigation/NA_14.bmp"
        fillMode: Image.PreserveAspectFit
        smooth: false
    }

    // ── G area ─────────────────────────────────────────────────────────
    GridCell { x:334; y:300; width:49; height:50; label:"G1";  labelSize:7 }
    GridCell { x:383; y:300; width:49; height:50; label:"G2";  labelSize:7 }
    GridCell { x:432; y:300; width:49; height:50; label:"G3";  labelSize:7 }
    GridCell { x:481; y:300; width:49; height:50; label:"G4";  labelSize:7 }
    GridCell { x:530; y:300; width:50; height:50; label:"G5";  labelSize:7 }

    GridCell { x:334; y:350; width:49; height:50; label:"G6";  labelSize:7 }
    GridCell { x:383; y:350; width:49; height:50; label:"G7";  labelSize:7 }
    GridCell { x:432; y:350; width:49; height:50; label:"G8";  labelSize:7 }
    GridCell { x:481; y:350; width:49; height:50; label:"G9";  labelSize:7 }
    GridCell { x:530; y:350; width:50; height:50; label:"G10"; labelSize:7 }

    GridCell { x:334; y:400; width:63;  height:50; label:"G11"; labelSize:7 }
    GridCell { x:397; y:400; width:120; height:50; label:"G12"; labelSize:7 }
    Image {
        x:439; y:406; width:36; height:36
        source: "qrc:/assets/symbols/Driver Request/DR_03.bmp"
        fillMode: Image.PreserveAspectFit
        smooth: false
    }
    GridCell { x:517; y:400; width:63;  height:50; label:"G13"; labelSize:7 }

    // ── F column (right strip, 60×50 per key) ─────────────────────────
    Rectangle { x:580; y:0; width:60; height:50; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"Main"; color:"#969696"; font.pixelSize:15; font.bold:true } }
    Rectangle { x:580; y:50; width:60; height:50; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"Over-\nride"; color:"#969696"; font.pixelSize:15; font.bold:true } }
    Rectangle { x:580; y:100; width:60; height:50; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"Data\nview"; color:"#969696"; font.pixelSize:15; font.bold:true } }
    Rectangle { x:580; y:150; width:60; height:50; color:"#031122"; border.color:"#294a6b"; border.width:1
        Text { anchors.centerIn:parent; text:"Spec"; color:"#969696"; font.pixelSize:15; font.bold:true } }
    GridCell { x:580; y:200; width:60; height:50; label:"F5";  labelSize:7 }
    GridCell { x:580; y:250; width:60; height:50; label:"F6";  labelSize:7 }
    GridCell { x:580; y:300; width:60; height:50; label:"F7";  labelSize:7 }
    GridCell { x:580; y:350; width:60; height:50; label:"F8";  labelSize:7 }
    GridCell { x:580; y:400; width:60; height:50; label:"F9";  labelSize:7 }

    } // end main content Item

    // ── Y (bottom footer bar 640×15) ──────────────────────────────────
    GridCell { x:0; y:465; width:640; height:15; label:"Y"; labelSize:7 }
}
