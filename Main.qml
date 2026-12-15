import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtMultimedia
import "qml/components"

ApplicationWindow {
    id: window
    width: 960
    height: 720
    minimumWidth: 640
    minimumHeight: 480
    visible: true
    title: qsTr("ERTMS / ETCS DMI")
    color: "#031122"

    Timer {
        id: clockTimer
        interval: 250
        running: true
        repeat: true
        onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm:ss")
    }

    SoundEffect { id: clickSound; source: "qrc:/assets/sounds/click.wav" }
    SoundEffect { id: infoSound; source: "qrc:/assets/sounds/S_info.wav" }
    SoundEffect { id: tooFastSound; source: "qrc:/assets/sounds/S1_toofast.wav" }
    SoundEffect { id: warningSound; source: "qrc:/assets/sounds/S2_warning.wav"; loops: SoundEffect.Infinite }

    Connections {
        target: dmiState
        function onStateChanged() {
            if (dmiState.supervisionStatus === "WaS" || dmiState.supervisionStatus === "OvS")
                tooFastSound.play()
            if (dmiState.supervisionStatus === "IntS")
                warningSound.play()
            else
                warningSound.stop()
        }
    }

    Item {
        anchors.fill: parent
        anchors.margins: 8

        AreaA_TargetDistance {
            x: 0
            y: 0
            width: parent.width * 0.28
            height: parent.height * 0.15
            modelState: dmiState
        }

        AreaB_Speedometer {
            x: 0
            y: parent.height * 0.155
            width: parent.width * 0.48
            height: parent.height * 0.66
            modelState: dmiState
        }

        AreaD_Planning {
            x: parent.width * 0.485
            y: 0
            width: parent.width * 0.355
            height: parent.height * 0.815
            modelState: dmiState
        }

        Rectangle {
            x: parent.width * 0.845
            y: parent.height * 0.52
            width: parent.width * 0.155
            height: parent.height * 0.295
            radius: 6
            color: "#071a2d"
            border.color: "#1f4668"

            Column {
                anchors.centerIn: parent
                spacing: 10
                Image {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 42
                    height: 42
                    source: "qrc:/assets/symbols/Status/ST_02.bmp"
                    opacity: dmiState.radioStatus ? 1 : 0.35
                }
                Image {
                    visible: dmiState.interventionActive
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 52
                    height: 52
                    source: "qrc:/assets/symbols/Status/ST_01.bmp"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: dmiState.supervisionStatus
                    color: dmiState.supervisionStatus === "IntS" ? "#bf0002"
                           : dmiState.supervisionStatus === "WaS" || dmiState.supervisionStatus === "OvS" ? "#ea9100"
                           : "#c3c3c3"
                    font.pixelSize: 16
                    font.bold: true
                }
            }
        }

        AreaE_Messages {
            x: 0
            y: parent.height * 0.82
            width: parent.width * 0.845
            height: parent.height * 0.18
            modelState: dmiState
        }

        AreaF_SoftKeys {
            x: parent.width * 0.845
            y: 0
            width: parent.width * 0.155
            height: parent.height * 0.515
            modelState: dmiState
            onSoftKeyPressed: function(title) {
                clickSound.play()
                dmiState.openMenu(title)
            }
        }

        Rectangle {
            x: parent.width * 0.845
            y: parent.height * 0.82
            width: parent.width * 0.155
            height: parent.height * 0.18
            radius: 6
            color: "#071a2d"
            border.color: "#1f4668"

            Column {
                anchors.centerIn: parent
                spacing: 8
                Text {
                    id: clockText
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: Qt.formatTime(new Date(), "HH:mm:ss")
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                }
                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 8
                    Repeater {
                        model: ["<", ">"]
                        Rectangle {
                            required property string modelData
                            width: 38
                            height: 34
                            radius: 4
                            color: "#102c43"
                            border.color: "#4c718c"
                            Text {
                                anchors.centerIn: parent
                                text: modelData
                                color: "#fff"
                                font.pixelSize: 18
                            }
                            MouseArea {
                                anchors.fill: parent
                                onClicked: clickSound.play()
                            }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: dmiState.menuTitle !== ""
        color: "#88031122"

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.62, 440)
            height: 240
            radius: 10
            color: "#0b2235"
            border.color: "#5d829e"

            Column {
                anchors.fill: parent
                anchors.margins: 18
                spacing: 12
                Text {
                    text: dmiState.menuTitle
                    color: "#ffffff"
                    font.pixelSize: 24
                    font.bold: true
                }
                Text {
                    text: "DMI submenu"
                    color: "#b9c9d8"
                    font.pixelSize: 14
                }
                Row {
                    spacing: 12
                    Button {
                        text: "Demo cycle"
                        onClicked: {
                            clickSound.play()
                            dmiState.cycleDemo()
                        }
                    }
                    Button {
                        text: dmiState.ackRequired ? "Acknowledge" : "Close"
                        onClicked: {
                            clickSound.play()
                            dmiState.acknowledge()
                            dmiState.closeMenu()
                        }
                    }
                }
            }
        }
        MouseArea { anchors.fill: parent; onClicked: {} }
    }
}
