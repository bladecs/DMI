import QtQuick

Item {
    property var modelState
    signal softKeyPressed(string title)

    Rectangle {
        anchors.fill: parent
        color: "#020711"
        border.color: "#18202a"
    }

    Column {
        anchors.fill: parent
        spacing: 0

        Repeater {
            model: ["Main", "Over-\nride", "Data\nview", "Spec", "Settings"]
            Rectangle {
                required property string modelData
                width: parent.width
                height: parent.height * 0.125
                color: keyMouse.pressed ? "#17243a" : "#030914"
                border.color: "#101b2a"
                Text {
                    anchors.centerIn: parent
                    text: modelData === "Settings" ? "" : modelData
                    color: "#d3d6da"
                    font.pixelSize: Math.max(11, parent.width * 0.22)
                    horizontalAlignment: Text.AlignHCenter
                }
                Image {
                    visible: modelData === "Settings"
                    anchors.centerIn: parent
                    width: Math.min(parent.width * 0.42, 34)
                    height: width
                    source: "qrc:/assets/symbols/Setting/SE_04.bmp"
                }
                MouseArea {
                    id: keyMouse
                    anchors.fill: parent
                    onClicked: softKeyPressed(modelData === "Settings" ? "Settings" : modelData.replace("\n", ""))
                }
            }
        }

        Repeater {
            model: ["Day /\nNight", "Bright", "Dark"]
            Rectangle {
                required property string modelData
                width: parent.width
                height: parent.height * 0.125
                color: keyMouse.pressed ? "#17243a" : "#030914"
                border.color: "#101b2a"
                Text {
                    anchors.centerIn: parent
                    text: modelData
                    color: "#b7bcc3"
                    font.pixelSize: Math.max(10, parent.width * 0.18)
                    horizontalAlignment: Text.AlignHCenter
                }
                MouseArea {
                    id: keyMouse
                    anchors.fill: parent
                    onClicked: softKeyPressed(modelData.replace("\n", " "))
                }
            }
        }
    }
}
