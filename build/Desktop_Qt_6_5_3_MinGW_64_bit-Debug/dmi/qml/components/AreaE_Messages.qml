import QtQuick

Item {
    property var modelState
    property var messages: [
        {"time": "18:12", "text": "Train data valid", "ack": false},
        {"time": "18:11", "text": "Level 2 supervision active", "ack": false},
        {"time": "18:10", "text": "RBC contact established", "ack": false}
    ]

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "#061827"
        border.color: "#1f4668"
    }

    Column {
        anchors.fill: parent
        anchors.margins: 7
        spacing: 4
        Repeater {
            model: messages
            Rectangle {
                required property var modelData
                width: parent.width
                height: 28
                radius: 3
                color: modelData.ack ? "#3a3510" : "#0b2437"
                border.color: modelData.ack ? "#dfdf00" : "#18374f"
                Text {
                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.time
                    color: "#879daf"
                    font.pixelSize: 11
                }
                Text {
                    x: 58
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData.text
                    color: "#edf5fa"
                    font.pixelSize: 12
                }
            }
        }
    }

    Rectangle {
        visible: modelState.ackRequired
        anchors.fill: parent
        anchors.margins: 3
        color: "transparent"
        border.color: "#dfdf00"
        border.width: 3
        SequentialAnimation on border.color {
            running: modelState.ackRequired
            loops: Animation.Infinite
            ColorAnimation { to: "#031122"; duration: 250 }
            ColorAnimation { to: "#dfdf00"; duration: 250 }
        }
    }
}
