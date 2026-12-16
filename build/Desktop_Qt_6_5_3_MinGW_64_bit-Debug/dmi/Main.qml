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
    color: "#000000"

    DmiScreen {
        anchors.fill: parent
    }
}
