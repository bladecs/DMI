import QtQuick

Item {
    property var modelState
    signal softKeyPressed(string title)

    Column {
        anchors.fill: parent
        spacing: 5

        Repeater {
            model: ["Main", "Override", "Data view", "Spec"]
            Rectangle {
                required property string modelData
                width: parent.width
                height: (parent.parent.height - 45) / 5
                radius: 5
                color: keyMouse.pressed ? "#315b78" : "#102c43"
                border.color: "#4c718c"
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    color: "#f2f6f8"
                    font.pixelSize: 11
                    font.bold: true
                }
                MouseArea {
                    id: keyMouse
                    anchors.fill: parent
                    onClicked: softKeyPressed(modelData)
                }
            }
        }

        Rectangle {
            width: parent.width
            height: 38
            radius: 5
            color: settingsMouse.pressed ? "#315b78" : "#102c43"
            border.color: "#4c718c"
            Image {
                anchors.centerIn: parent
                width: 28
                height: 28
                source: "qrc:/assets/symbols/Setting/SE_04.bmp"
            }
            MouseArea {
                id: settingsMouse
                anchors.fill: parent
                onClicked: softKeyPressed("Settings")
            }
        }
    }
}
