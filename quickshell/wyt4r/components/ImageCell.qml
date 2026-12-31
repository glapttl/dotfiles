import Quickshell
import QtQuick

Item {
    id: cell
    required property url fileUrl
    required property string fileName
    required property string filePath
    property var picker
    property string transition: fileName.startsWith("asc-") ? "grow" : "outer"
    property real lift: imageMouseArea.containsMouse || (picker.keyboardActive && cell.ListView.isCurrentItem) ? 8 : 4
    signal chosen(string path)
    function apply() {
        picker.keyboardActive = true;
        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" > \"$HOME/.cache/wallpaper\"", "sh", cell.filePath]);
        cell.chosen(cell.filePath);
    }

    width: 200
    height: 150

    Behavior on lift {
        NumberAnimation {
            duration: 140
        }
    }

    ColorQuantizer {
        id: quantizer
        source: cell.picker.colorsCache[cell.fileUrl] ? "" : cell.picker.preview(cell.fileUrl)
        depth: 0
        rescaleSize: 64
        onColorsChanged: {
            if (colors.length > 0) {
                cell.picker.colorsCache[cell.fileUrl] = colors[0];
            }
        }
    }

    BarShadow {
        visible: image.status === Image.Ready
        shadowOffsetX: image.x + cell.lift
        shadowOffsetY: image.y + cell.lift
        shadowWidth: image.width
        shadowHeight: image.height
        shadowColor: cell.picker.colorsCache[cell.fileUrl] ?? (quantizer.colors.length > 0 ? quantizer.colors[0] : "transparent")
        border.width: 2
        border.color: "#000000"
    }

    Image {
        id: image
        x: 5
        y: 5
        width: cell.width - 14
        height: cell.height - 14
        source: cell.picker.preview(cell.fileUrl)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: image.width
        sourceSize.height: image.height
        cache: true
        clip: true
    }

    Rectangle {
        visible: image.status === Image.Ready
        anchors.left: image.left
        anchors.right: image.right
        anchors.bottom: image.bottom
        height: 24
        color: "#aaffffff"
        border.width: 2
        border.color: "#000000"

        TextOutline {
            id: imageName
            font.family: "Monocraft"
            font.weight: 900
            font.pixelSize: 11
            anchors.fill: parent
            anchors.margins: 4
            text: cell.fileName
            color: "#ffffff"
            elide: Text.ElideMiddle
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
    }

    Rectangle {
        anchors.fill: image
        visible: image.status === Image.Ready
        color: "transparent"
        border.width: 2
        border.color: "#000000"
    }

    MouseArea {
        id: imageMouseArea
        anchors.fill: image
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onClicked: cell.apply()
    }
}
