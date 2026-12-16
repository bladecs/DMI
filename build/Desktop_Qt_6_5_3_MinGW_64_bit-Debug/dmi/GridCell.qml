import QtQuick

// Bevel inset: 1px gelap (atas+kiri) → 1px terang (bawah+kanan) → konten
Rectangle {
    id: root
    property string label: ""
    property int    labelSize: 8
    property real   labelRotation: 0
    property color  innerColor: "#031122"

    color: "#020c18"                        // tepi atas + kiri (gelap/shadow)

    Rectangle {
        anchors { fill: parent; topMargin: 1; leftMargin: 1 }
        color: "#1a4a7a"                    // tepi bawah + kanan (terang/highlight)

        Rectangle {
            anchors { fill: parent; bottomMargin: 1; rightMargin: 1 }
            color: root.innerColor          // area konten

            Text {
                anchors.centerIn: parent
                text: root.label
                color: "#969696"
                font.pixelSize: root.labelSize
                horizontalAlignment: Text.AlignHCenter
                rotation: root.labelRotation
            }
        }
    }
}
