pragma ComponentBehavior: Bound

import QtQuick
import "../popups"
import "../components"

Item {
    id: powerWidget
    property real shadowSize
    property color barColor

    width: 40 + powerWidget.shadowSize
    height: powerContent.implicitHeight + 8 + powerWidget.shadowSize

    BarShadow {
        id: powerShadow
        shadowOffsetX: powerMouseArea.pressed ? 2 : 4
        shadowOffsetY: powerMouseArea.pressed ? 2 : 4
        barColor: powerWidget.barColor
        width: powerBg.width
        height: powerBg.height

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
        color: powerWidget.barColor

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

        Text {
            text: "󰐥"
            color: "#000000"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 20
            font.weight: 900
        }
    }

    Timer {
        interval: 3000
        running: powerPopup.open && !powerMouseArea.containsMouse && !powerPopup.hovered
        onTriggered: powerPopup.open = false
    }

    MouseArea {
        id: powerMouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            powerPopup.open = !powerPopup.open;
        }
        onEntered: {
            powerShadow.barColor = Qt.darker(powerWidget.barColor, 1.2);
            powerBg.color = Qt.darker(powerWidget.barColor, 1.2);
        }
        onExited: {
            powerShadow.barColor = powerWidget.barColor;
            powerBg.color = powerWidget.barColor;
        }
    }

    PowerPopup {
        id: powerPopup
        target: powerWidget
        shadowSize: powerWidget.shadowSize
        barColor: powerWidget.barColor
    }
}
