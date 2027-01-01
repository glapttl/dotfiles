import QtQuick
import "../components"
import "../utils/fetchers"

Item {
    id: musicWidget
    readonly property var player: Mpris.activePlayer
    readonly property bool wanted: anchorHovered || contentHover.hovered
    property real shadowSize
    property color barColor
    property bool anchorHovered: false
    property bool open: false

    visible: opacity > 0
    opacity: open ? 1 : 0
    scale: open ? 1 : 0.6
    transformOrigin: Item.Top
    width: 340 + shadowSize
    height: 96 + shadowSize
    onWantedChanged: {
        if (wanted) {
            closeTimer.stop();
            open = true;
        } else {
            closeTimer.restart();
        }
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 150
        }
    }

    Behavior on scale {
        NumberAnimation {
            duration: 250
            easing.type: Easing.OutBack
        }
    }

    Timer {
        id: closeTimer
        interval: 500
        onTriggered: musicWidget.open = false
    }

    BarShadow {
        shadowOffsetX: musicWidget.shadowSize
        shadowOffsetY: musicWidget.shadowSize
        barColor: musicWidget.barColor
        width: content.width
        height: content.height
        border.width: 2
        border.color: "#000000"
    }

    Rectangle {
        id: content
        width: musicWidget.width - musicWidget.shadowSize
        height: musicWidget.height - musicWidget.shadowSize
        color: musicWidget.barColor
        border.width: 2
        border.color: "#000000"

        HoverHandler {
            id: contentHover
        }

        Image {
            id: songArt
            x: 8
            y: 8
            width: 80
            height: 80
            sourceSize: Qt.size(160, 160)
            fillMode: Image.PreserveAspectCrop
            clip: true
            asynchronous: true
            source: musicWidget.player?.trackArtUrl || Qt.resolvedUrl("../assets/album.png")
        }

        Image {
            anchors.fill: songArt
            source: Qt.resolvedUrl("../assets/album.png")
            fillMode: Image.PreserveAspectCrop
            clip: true
            visible: songArt.status !== Image.Ready
        }

        Rectangle {
            anchors.fill: songArt
            color: "transparent"
            border.width: 2
            border.color: "#000000"
        }

        Column {
            anchors.left: songArt.right
            anchors.right: parent.right
            anchors.leftMargin: 10
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            TextOutline {
                width: parent.width
                text: musicWidget.player?.trackTitle ?? "Not playing"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 16
                font.weight: 900
                font.letterSpacing: 1.2
            }

            TextOutline {
                width: parent.width
                text: musicWidget.player?.trackArtist ?? "No artist"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Qt.darker("#ffffff", 1.2)
                font.family: "Monocraft"
                font.pixelSize: 14
                font.weight: 900
                font.letterSpacing: 1.2
            }

            TextOutline {
                width: parent.width
                text: musicWidget.player?.trackAlbum ?? "No album"
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Qt.darker("#ffffff", 1.4)
                font.family: "Monocraft"
                font.pixelSize: 12
                font.weight: 900
                font.letterSpacing: 1.2
            }
        }
    }
}
