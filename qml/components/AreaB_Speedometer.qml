import QtQuick
import QtQuick.Shapes

Item {
    property var modelState
    readonly property real displaySpeed: modelState.currentSpeed * 0.621371
    readonly property real gaugeAngle: -130 + Math.min(displaySpeed, 110) / 110 * 260

    Rectangle {
        anchors.fill: parent
        color: "#020711"
        border.color: "#101b2c"
    }

    Shape {
        id: gaugeArc
        anchors.fill: parent

        ShapePath {
            fillColor: "transparent"
            strokeColor: "#56606a"
            strokeWidth: 6
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: parent.width / 2
                centerY: parent.height / 2
                radiusX: Math.min(parent.width, parent.height) * 0.39
                radiusY: radiusX
                startAngle: 140
                sweepAngle: 260
            }
        }
    }

    Repeater {
        model: 12

        Item {
            required property int index
            readonly property real angle: (140 + index * (260 / 11)) * Math.PI / 180
            readonly property real radius: Math.min(parent.width, parent.height) * 0.39
            readonly property real cx: parent.width / 2
            readonly property real cy: parent.height / 2
            width: parent.width
            height: parent.height

            Rectangle {
                width: 2
                height: 14
                x: cx + Math.cos(angle) * radius - width / 2
                y: cy + Math.sin(angle) * radius - height / 2
                color: "#e5e9ec"
                transformOrigin: Item.Center
                rotation: index * (260 / 11) + 50
            }

            Text {
                x: cx + Math.cos(angle) * (radius - 35) - width / 2
                y: cy + Math.sin(angle) * (radius - 35) - height / 2
                text: index * 10
                color: "#f0f1f2"
                font.pixelSize: Math.max(12, Math.min(parent.width, parent.height) * 0.055)
                font.bold: true
            }
        }
    }

    Rectangle {
        id: needle
        width: 5
        height: Math.min(parent.width, parent.height) * 0.34
        radius: 2
        color: "#d8dadd"
        x: parent.width / 2 - width / 2
        y: parent.height / 2 - height
        transformOrigin: Item.Bottom
        rotation: gaugeAngle
        Behavior on rotation { NumberAnimation { duration: 70 } }
    }

    Rectangle {
        width: Math.min(parent.width, parent.height) * 0.16
        height: width
        radius: width / 2
        anchors.centerIn: parent
        color: "#d2d3d5"

        Text {
            anchors.centerIn: parent
            text: Math.round(displaySpeed)
            color: "#080b10"
            font.pixelSize: parent.width * 0.48
            font.bold: true
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: parent.height * 0.22
        text: "mph"
        color: "#f2f2f2"
        font.pixelSize: Math.max(13, parent.width * 0.055)
        font.bold: true
    }

    Image {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 10
        width: Math.min(parent.width * 0.11, 34)
        height: width
        source: modeAsset(modelState.activeMode)
        visible: false
    }

    function modeAsset(code) {
        if (code === "TR") return "qrc:/assets/symbols/Mode/MO_18.bmp"
        return "qrc:/assets/symbols/Mode/MO_11.bmp"
    }
}
