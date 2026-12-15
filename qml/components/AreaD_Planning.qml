import QtQuick

Item {
    property var modelState

    Rectangle {
        anchors.fill: parent
        radius: 6
        color: "#071a2d"
        border.color: "#1f4668"
    }

    Text {
        x: 10
        y: 8
        text: "PLANNING AREA"
        color: "#b9c9d8"
        font.pixelSize: 11
        font.bold: true
    }

    Row {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 6
        spacing: 4
        Repeater {
            model: ["0", "1000", "2000", "3000", "4000"]
            Text {
                required property string modelData
                text: modelData
                color: "#7f98aa"
                font.pixelSize: 8
            }
        }
    }

    Canvas {
        anchors.fill: parent
        anchors.margins: 22
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            ctx.strokeStyle = "#35566d"
            ctx.lineWidth = 1
            for (var i = 0; i <= 4; i++) {
                var x = i * width / 4
                ctx.beginPath()
                ctx.moveTo(x, 0)
                ctx.lineTo(x, height)
                ctx.stroke()
            }
            ctx.strokeStyle = "#dfdf00"
            ctx.lineWidth = 4
            ctx.beginPath()
            ctx.moveTo(0, height * 0.28)
            ctx.lineTo(width * 0.32, height * 0.28)
            ctx.lineTo(width * 0.52, height * 0.62)
            ctx.lineTo(width * 0.78, height * 0.62)
            ctx.lineTo(width, height * 0.42)
            ctx.stroke()
            ctx.fillStyle = "#6ca8ca"
            ctx.fillRect(width * 0.18, height * 0.76, 3, height * 0.16)
        }
        Component.onCompleted: requestPaint()
    }
}
