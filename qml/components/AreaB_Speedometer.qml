import QtQuick
import QtQuick.Shapes

Item {
    property var modelState
    function modeAsset(code) {
        if (code === "FS") return "qrc:/assets/symbols/Mode/MO_11.bmp"
        if (code === "OS") return "qrc:/assets/symbols/Mode/MO_03.bmp"
        if (code === "SR") return "qrc:/assets/symbols/Mode/MO_14.bmp"
        if (code === "SH") return "qrc:/assets/symbols/Mode/MO_02.bmp"
        if (code === "SB") return "qrc:/assets/symbols/Mode/MO_03.bmp"
        if (code === "TR") return "qrc:/assets/symbols/Mode/MO_18.bmp"
        if (code === "PT") return "qrc:/assets/symbols/Mode/MO_19.bmp"
        return "qrc:/assets/symbols/Mode/MO_11.bmp"
    }
    readonly property real gaugeAngle: -130 + (Math.min(modelState.currentSpeed, 400) / 400) * 260
    readonly property color speedColor:
        modelState.supervisionStatus === "IntS" ? "#bf0002" :
        (modelState.supervisionStatus === "WaS" || modelState.supervisionStatus === "OvS") ? "#ea9100" :
        modelState.supervisionStatus === "IndS" ? "#dfdf00" : "#c3c3c3"

    Rectangle {
        anchors.fill: parent
        radius: 8
        color: "#071a2d"
        border.color: "#1f4668"
    }

    Shape {
        anchors.fill: parent

        ShapePath {
            fillColor: "transparent"
            strokeColor: "#1c3550"
            strokeWidth: 16
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: parent.width / 2
                centerY: parent.height / 2 + 12
                radiusX: Math.min(parent.width, parent.height) * 0.38
                radiusY: radiusX
                startAngle: -130
                sweepAngle: 260
            }
        }

        ShapePath {
            fillColor: "transparent"
            strokeColor: speedColor
            strokeWidth: 16
            capStyle: ShapePath.RoundCap
            PathAngleArc {
                centerX: parent.width / 2
                centerY: parent.height / 2 + 12
                radiusX: Math.min(parent.width, parent.height) * 0.38
                radiusY: radiusX
                startAngle: -130
                sweepAngle: (Math.min(modelState.permittedSpeed, 400) / 400) * 260
            }
        }
    }

    Repeater {
        model: 17
        Rectangle {
            required property int index
            readonly property real angle: (-130 + index * 16.25) * Math.PI / 180
            readonly property real radius: Math.min(parent.width, parent.height) * 0.44
            width: index % 4 === 0 ? 3 : 2
            height: index % 4 === 0 ? 14 : 8
            x: parent.width / 2 + Math.sin(angle) * radius - width / 2
            y: parent.height / 2 + 12 - Math.cos(angle) * radius - height / 2
            color: "#d8e3ec"
            transformOrigin: Item.Bottom
            rotation: index * 16.25
        }
    }

    Rectangle {
        id: pointer
        width: 7
        height: parent.height * 0.31
        radius: 4
        color: speedColor
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.verticalCenter
        anchors.bottomMargin: -12
        transformOrigin: Item.Bottom
        rotation: gaugeAngle
        Behavior on rotation { NumberAnimation { duration: 70 } }
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: 30
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Math.round(modelState.currentSpeed)
            color: speedColor
            font.pixelSize: Math.min(parent.parent.width, parent.parent.height) * 0.19
            font.bold: true
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "km/h"
            color: "#aebdca"
            font.pixelSize: 12
        }
    }

    Image {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.margins: 10
        width: 52
        height: 32
        source: modeAsset(modelState.activeMode)
    }
}
