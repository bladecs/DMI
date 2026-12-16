import QtQuick

Item {
    property var modelState

    function levelAsset(code) {
        if (code === "L0") return "qrc:/assets/symbols/Level/LE_01.bmp"
        if (code === "LNTC") return "qrc:/assets/symbols/Level/LE_02.bmp"
        if (code === "L1") return "qrc:/assets/symbols/Level/LE_03.bmp"
        if (code === "L3") return "qrc:/assets/symbols/Level/LE_12.bmp"
        return "qrc:/assets/symbols/Level/LE_04.bmp"
    }

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "#071a2d"
        border.color: "#1f4668"
    }

    Column {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 5

        Text {
            text: "TARGET DISTANCE"
            color: "#b9c9d8"
            font.pixelSize: 11
            font.bold: true
        }

        Item {
            width: parent.width
            height: parent.height - 45

            Rectangle {
                x: 12
                y: 8
                width: parent.width - 24
                height: 8
                radius: 4
                color: "#26384a"
            }

            Rectangle {
                x: 12
                y: 8
                width: (parent.width - 24) * Math.min(modelState.targetDistance / 1000, 1)
                height: 8
                radius: 4
                color: "#dfdf00"
            }

            Text {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                text: Math.round(modelState.targetDistance) + " m"
                color: "#ffffff"
                font.pixelSize: 22
                font.bold: true
            }
        }
    }

    Image {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 8
        width: 58
        height: 35
        source: levelAsset(modelState.activeLevel)
        fillMode: Image.PreserveAspectFit
    }
}
