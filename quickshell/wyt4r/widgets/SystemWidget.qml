pragma ComponentBehavior: Bound

import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"
import "../utils"

Item {
    id: systemWidget
    property real shadowSize
    property color barColor
    property var batteryRef
    property var cavaRef
    property var networkRef
    property var brightnessRef
    property var volumeRef

    width: systemContent.implicitWidth + 16 + shadowSize
    height: 32 + shadowSize

    BarShadow {
        id: systemShadow
        shadowOffsetX: systemWidget.shadowSize
        shadowOffsetY: systemWidget.shadowSize
        barColor: systemWidget.barColor
        width: systemBg.width
        height: systemBg.height
        border.width: 2
        border.color: "#000000"
    }

    Rectangle {
        id: systemBg
        width: parent.width - systemWidget.shadowSize
        height: parent.height - systemWidget.shadowSize
        color: systemWidget.barColor
        border.width: 2
        border.color: "#000000"
    }

    RowLayout {
        id: systemContent
        anchors.centerIn: systemBg
        spacing: 10

        TextOutline {
            text: "["
            color: "#ffffff"
            font.family: "Monocraft"
            font.pixelSize: 16
            font.weight: 900
        }

        Row {
            spacing: 10

            TextOutline {
                id: brightnessText
                text: Icons.getBrightnessIcon(systemWidget.brightnessRef)
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 15
                font.weight: 900
                transform: Translate {
                    y: Icons.yOffset(brightnessText.text)
                }
            }

            TextOutline {
                id: networkText
                text: systemWidget.networkRef.icon
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 15
                font.weight: 900
                transform: Translate {
                    y: Icons.yOffset(networkText.text)
                }
            }

            TextOutline {
                id: volumeText
                text: systemWidget.volumeRef.muted ? "\u26CF\ufe0e" : Icons.getVolumeIcon(systemWidget.volumeRef)
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 15
                font.weight: 900
                transform: Translate {
                    y: Icons.yOffset(volumeText.text)
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: function (mouseEvent) {
                        if (mouseEvent.button === Qt.LeftButton) {
                            systemWidget.volumeRef.toggleMute();
                        } else if (mouseEvent.button === Qt.RightButton) {
                            Quickshell.execDetached(["sh", "-c", "qs -c wyt4r ipc call control toggle"]);
                        }
                    }
                    onWheel: wheel => {
                        systemWidget.volumeRef.changeVolume(wheel.angleDelta.y > 0 ? 0.05 : -0.05);
                    }
                }
            }

            TextOutline {
                id: batteryText
                text: Icons.getBatteryIcon(systemWidget.batteryRef)
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 15
                font.weight: 900
                transform: Translate {
                    y: Icons.yOffset(batteryText.text)
                }
            }
        }

        TextOutline {
            text: "]"
            color: "#ffffff"
            font.family: "Monocraft"
            font.pixelSize: 16
            font.weight: 900
        }
    }
}
