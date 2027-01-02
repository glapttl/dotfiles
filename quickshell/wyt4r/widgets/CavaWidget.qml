pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../components"
import "../utils/fetchers"

Item {
    id: cavaWidget
    property real shadowSize
    property color barColor
    property var cavaRef
    signal openMusic

    width: cavaContent.implicitWidth + 16 + shadowSize
    height: 32 + shadowSize

    BarShadow {
        id: cavaShadow
        shadowOffsetX: cavaWidget.shadowSize
        shadowOffsetY: cavaWidget.shadowSize
        barColor: cavaWidget.barColor
        width: cavaBg.width
        height: cavaBg.height
        border.width: 2
        border.color: "#000000"
    }

    Rectangle {
        id: cavaBg
        width: parent.width - cavaWidget.shadowSize
        height: parent.height - cavaWidget.shadowSize
        color: cavaMouseArea.containsMouse ? Qt.darker(cavaWidget.barColor, 1.2) : cavaWidget.barColor
        border.width: 2
        border.color: "#000000"

        Behavior on color {
            ColorAnimation {
                duration: 100
            }
        }
    }

    MouseArea {
        id: cavaMouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => {
            if (event.button === Qt.LeftButton) {
                cavaWidget.openMusic();

                return;
            }

            const player = Mpris.activePlayer;

            if (!player) {
                return;
            }

            if (event.button === Qt.LeftButton && player.canGoPrevious) {
                player.previous();
            } else if (event.button === Qt.MiddleButton && player.canTogglePlaying) {
                player.isPlaying = !player.isPlaying;
            } else if (event.button === Qt.RightButton && player.canGoNext) {
                player.next();
            }
        }
    }

    RowLayout {
        id: cavaContent
        anchors.centerIn: cavaBg
        spacing: 6

        Row {
            spacing: 8

            TextOutline {
                text: "["
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 16
                font.weight: 900
            }

            Repeater {
                model: cavaWidget.cavaRef.barCount
                delegate: Rectangle {
                    required property int index

                    anchors.verticalCenter: parent.verticalCenter
                    width: 10
                    color: "#ffffff"
                    border.width: 2
                    border.color: "#000000"
                    height: Math.max(25, cavaWidget.cavaRef.bars[index] || 0) / 380 * 45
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
}
