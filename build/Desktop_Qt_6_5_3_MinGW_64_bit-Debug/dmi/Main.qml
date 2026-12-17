import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtMultimedia

ApplicationWindow {
    id: window
    width: 640
    height: 480
    minimumWidth: 640
    minimumHeight: 480
    visible: true
    title: qsTr("ERTMS / ETCS DMI")
    color: "#031122"

    DmiScreen {
        id: dmiScreen
        anchors.fill: parent
    }

    ControlDemo {
        dmiRef: dmiScreen
        x: window.x + window.width + 10
        y: window.y
    }
}
