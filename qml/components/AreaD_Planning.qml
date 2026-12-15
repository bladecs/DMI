import QtQuick

Item {
    property var modelState

    readonly property var distanceLabels: ["4000", "3000", "2000", "1000", "500", "0"]

    Rectangle {
        anchors.fill: parent
        color: "#020711"
        border.color: "#18202a"
    }

    Column {
        id: labels
        x: 8
        y: parent.height * 0.075
        width: parent.width * 0.16
        height: parent.height * 0.86
        Repeater {
            model: distanceLabels
            Item {
                required property string modelData
                width: labels.width
                height: labels.height / 6
                Text {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: modelData
                    color: "#b9c0c8"
                    font.pixelSize: Math.max(10, Math.min(parent.width * 0.27, parent.height * 0.28))
                }
            }
        }
    }

    Item {
        id: plot
        x: parent.width * 0.19
        y: parent.height * 0.075
        width: parent.width * 0.78
        height: parent.height * 0.86

        Repeater {
            model: 6
            Rectangle {
                required property int index
                x: 0
                y: index * (plot.height / 5)
                width: plot.width
                height: 1
                color: "#65717d"
            }
        }

        Rectangle {
            x: plot.width * 0.53
            y: 0
            width: plot.width * 0.44
            height: plot.height
            color: "#14243e"
            opacity: 0.9
        }

        Rectangle {
            x: plot.width * 0.53
            y: plot.height * 0.56
            width: plot.width * 0.44
            height: plot.height * 0.39
            color: "#214366"
            opacity: 0.92
        }

        Rectangle {
            x: plot.width * 0.53
            y: plot.height * 0.94
            width: plot.width * 0.44
            height: 3
            color: "#d8df00"
        }

        Rectangle {
            x: plot.width * 0.39
            y: plot.height * 0.56
            width: plot.width * 0.09
            height: plot.height * 0.39
            color: "#555a5e"
        }

        Column {
            x: plot.width * 0.405
            y: plot.height * 0.57
            width: plot.width * 0.07
            height: plot.height * 0.36
            Repeater {
                model: ["3", "4", "", "10"]
                Item {
                    required property string modelData
                    width: parent.width
                    height: parent.height / 4
                    Text {
                        anchors.centerIn: parent
                        text: modelData
                        color: "#f0f1f2"
                        font.pixelSize: Math.max(9, parent.height * 0.45)
                    }
                }
            }
        }
    }

    Text {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.leftMargin: parent.width * 0.05
        anchors.bottomMargin: 2
        text: "+"
        color: "#dce1e6"
        font.pixelSize: 22
    }
}
