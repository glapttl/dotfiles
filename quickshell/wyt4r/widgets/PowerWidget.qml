pragma ComponentBehavior: Bound

import QtQuick
import "../popups"
import "../components"

Item {
    id: powerWidget
    property real shadowSize
    property color barColor

    width: 40 + shadowSize
    height: 32 + shadowSize

    BarShadow {
        id: powerShadow
        shadowOffsetX: powerMouseArea.pressed ? 4 : 6
        shadowOffsetY: powerMouseArea.pressed ? 4 : 6
        barColor: powerMouseArea.containsMouse ? Qt.darker(powerWidget.barColor, 1.2) : powerWidget.barColor
        width: powerBg.width
        height: powerBg.height
        border.width: 2
        border.color: "#000000"

        Behavior on shadowOffsetX {
            NumberAnimation {
                duration: 80
                easing.type: Easing.OutQuad
            }
        }

        Behavior on shadowOffsetY {
            NumberAnimation {
                duration: 80
                easing.type: Easing.OutQuad
            }
        }
    }

    Rectangle {
        id: powerBg
        x: powerMouseArea.pressed ? 2 : 0
        y: powerMouseArea.pressed ? 2 : 0
        width: parent.width - powerWidget.shadowSize
        height: parent.height - powerWidget.shadowSize
        color: powerMouseArea.containsMouse ? Qt.darker(powerWidget.barColor, 1.2) : powerWidget.barColor
        border.width: 2
        border.color: "#000000"

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }

        Behavior on x {
            NumberAnimation {
                duration: 80
                easing.type: Easing.OutQuad
            }
        }

        Behavior on y {
            NumberAnimation {
                duration: 80
                easing.type: Easing.OutQuad
            }
        }
    }

    Row {
        id: powerContent
        anchors.centerIn: powerBg

        TextOutline {
            text: "\u2693\ufe0e"
            color: "#ffffff"
            font.family: "Monocraft"
            font.pixelSize: 16
            font.weight: 900
            transform: Translate {
                y: -1
            }
        }
    }

    Timer {
        id: closeTimer
        interval: 4000
        running: powerPopup.open && !powerMouseArea.containsMouse && !powerPopup.hovered
        onTriggered: powerPopup.open = false
    }

    MouseArea {
        id: powerMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: powerPopup.open = !powerPopup.open
    }

    PowerPopup {
        id: powerPopup
        target: powerWidget
        shadowSize: powerWidget.shadowSize
        barColor: powerWidget.barColor
    }
}
