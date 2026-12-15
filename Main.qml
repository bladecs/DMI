import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtMultimedia
import "qml/components"

ApplicationWindow {
    id: window
    width: 960
    height: 750
    minimumWidth: 768
    minimumHeight: 600
    visible: true
    title: qsTr("ERTMS / ETCS DMI")
    color: "#00050d"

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

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        color: "#00050d"
        border.color: "#00a8d7"
        border.width: 3

        Item {
            id: screen
            anchors.fill: parent
            anchors.margins: 3

            Rectangle {
                anchors.fill: parent
                color: "#020711"
            }

            Rectangle {
                x: screen.width * 0.495
                y: 0
                width: 2
                height: screen.height
                color: "#7a7b70"
            }

            Item {
                id: speedScale
                x: 0
                y: 0
                width: screen.width * 0.075
                height: screen.height * 0.68

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: parent.height * 0.18
                    text: "250"
                    color: "#d8dce1"
                    font.pixelSize: Math.max(12, parent.width * 0.28)
                }

                Column {
                    x: parent.width * 0.2
                    y: parent.height * 0.235
                    spacing: parent.height * 0.012
                    Repeater {
                        model: 17
                        Rectangle {
                            required property int index
                            width: index % 4 === 0 ? speedScale.width * 0.40 : speedScale.width * 0.29
                            height: 2
                            color: "#d9dde1"
                        }
                    }
                }

                Rectangle {
                    x: parent.width * 0.59
                    y: parent.height * 0.66
                    width: parent.width * 0.18
                    height: parent.height * 0.29
                    color: "#d1d4d7"
                }
                Rectangle {
                    x: parent.width * 0.79
                    y: parent.height * 0.63
                    width: 2
                    height: parent.height * 0.33
                    color: "#d1d4d7"
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    text: "2"
                    color: "#c5c9cd"
                    font.pixelSize: 13
                }
            }

            AreaB_Speedometer {
                x: screen.width * 0.075
                y: screen.height * 0.045
                width: screen.width * 0.405
                height: screen.height * 0.62
                modelState: dmiState
            }

            Text {
                id: clockText
                x: screen.width * 0.385
                y: screen.height * 0.035
                width: screen.width * 0.09
                text: Qt.formatTime(new Date(), "HH:mm:ss")
                color: "#d7dbe0"
                font.pixelSize: Math.max(11, screen.width * 0.015)
                horizontalAlignment: Text.AlignRight
                Timer {
                    interval: 500
                    running: true
                    repeat: true
                    onTriggered: clockText.text = Qt.formatTime(new Date(), "HH:mm:ss")
                }
            }

            Item {
                id: lowerLeft
                x: 0
                y: screen.height * 0.68
                width: screen.width * 0.495
                height: screen.height * 0.32

                Repeater {
                    model: 3
                    Rectangle {
                        required property int index
                        x: index * lowerLeft.width / 3
                        y: 0
                        width: lowerLeft.width / 3
                        height: lowerLeft.height * 0.32
                        color: "transparent"
                        border.color: "#111a27"
                        border.width: 1
                    }
                }

                Rectangle {
                    x: 0
                    y: lowerLeft.height * 0.32
                    width: lowerLeft.width * 0.9
                    height: lowerLeft.height * 0.68
                    color: "transparent"
                    border.color: "#111a27"
                    border.width: 1
                }

                Rectangle {
                    x: lowerLeft.width * 0.9
                    y: 0
                    width: lowerLeft.width * 0.1
                    height: lowerLeft.height
                    color: "transparent"
                    border.color: "#111a27"
                    border.width: 1
                }

                Image {
                    x: lowerLeft.width * 0.86
                    y: lowerLeft.height * 0.18
                    width: lowerLeft.width * 0.07
                    height: lowerLeft.height * 0.12
                    source: "qrc:/assets/symbols/Planning/PL_21.bmp"
                }
                Image {
                    x: lowerLeft.width * 0.86
                    y: lowerLeft.height * 0.70
                    width: lowerLeft.width * 0.07
                    height: lowerLeft.height * 0.12
                    source: "qrc:/assets/symbols/Planning/PL_22.bmp"
                }
                Image {
                    x: lowerLeft.width * 0.035
                    y: lowerLeft.height * 0.39
                    width: lowerLeft.width * 0.08
                    height: lowerLeft.height * 0.15
                    source: "qrc:/assets/symbols/Mode/MO_11.bmp"
                    fillMode: Image.PreserveAspectFit
                }
            }

            AreaD_Planning {
                x: screen.width * 0.50
                y: 0
                width: screen.width * 0.395
                height: screen.height * 0.68
                modelState: dmiState
            }

            Item {
                id: lowerRight
                x: screen.width * 0.50
                y: screen.height * 0.68
                width: screen.width * 0.395
                height: screen.height * 0.32

                Repeater {
                    model: 6
                    Rectangle {
                        required property int index
                        x: index % 3 * lowerRight.width / 3
                        y: Math.floor(index / 3) * lowerRight.height / 2
                        width: lowerRight.width / 3
                        height: lowerRight.height / 2
                        color: "transparent"
                        border.color: "#111a27"
                        border.width: 1
                    }
                }

                Image {
                    x: lowerRight.width * 0.02
                    y: lowerRight.height * 0.04
                    width: lowerRight.width * 0.17
                    height: lowerRight.height * 0.47
                    source: "qrc:/assets/symbols/Mode/MO_11.bmp"
                    opacity: 0.45
                }
                Text {
                    x: lowerRight.width * 0.03
                    y: lowerRight.height * 0.38
                    text: "D×S"
                    color: "#8e969f"
                    font.pixelSize: Math.max(13, lowerRight.width * 0.055)
                }
                Image {
                    x: lowerRight.width * 0.03
                    y: lowerRight.height * 0.58
                    width: lowerRight.width * 0.15
                    height: lowerRight.height * 0.32
                    source: "qrc:/assets/symbols/Setting/SE_01.bmp"
                }
                Text {
                    x: lowerRight.width * 0.20
                    y: lowerRight.height * 0.54
                    text: "DAS"
                    color: "#c6cbd0"
                    font.pixelSize: Math.max(13, lowerRight.width * 0.055)
                }
                Image {
                    x: lowerRight.width * 0.20
                    y: lowerRight.height * 0.72
                    width: lowerRight.width * 0.14
                    height: lowerRight.height * 0.24
                    source: "qrc:/assets/symbols/Mode/MO_13.bmp"
                }
                Image {
                    x: lowerRight.width * 0.39
                    y: lowerRight.height * 0.62
                    width: lowerRight.width * 0.15
                    height: lowerRight.height * 0.31
                    source: "qrc:/assets/symbols/Setting/SE_03.bmp"
                }
            }

            AreaF_SoftKeys {
                x: screen.width * 0.895
                y: 0
                width: screen.width * 0.105
                height: screen.height
                modelState: dmiState
                onSoftKeyPressed: function(title) {
                    clickSound.play()
                    dmiState.openMenu(title)
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: dmiState.menuTitle !== ""
        color: "#aa00050d"

        MouseArea {
            anchors.fill: parent
            onClicked: {}
        }

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width * 0.62, 440)
            height: 240
            color: "#0b1728"
            border.color: "#718092"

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
    }
}
