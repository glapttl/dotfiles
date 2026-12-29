pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Qt.labs.folderlistmodel
import QtQuick
import "../components"
import "../overlays"

Scope {
    id: wallpaperPicker
    readonly property bool changing: asciiFx.visible
    property real shadowSize
    property color barColor
    component Tab: Rectangle {
        id: tab
        property alias cursorShape: tabMouseArea.cursorShape
        property string label
        property bool selected
        property real shadowOffset: tabMouseArea.pressed ? 2 : 4
        property real bgOffset: tabMouseArea.pressed ? 2 : 0
        signal clicked

        width: tabText.implicitWidth + 16 + wallpaperPicker.shadowSize
        height: 24 + wallpaperPicker.shadowSize
        color: "transparent"

        BarShadow {
            shadowOffsetX: tab.shadowOffset
            shadowOffsetY: tab.shadowOffset
            shadowWidth: tabBg.width
            shadowHeight: tabBg.height
            barColor: tabBg.color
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
            id: tabBg
            x: tab.bgOffset
            y: tab.bgOffset
            width: tab.width - wallpaperPicker.shadowSize
            height: tab.height - wallpaperPicker.shadowSize
            color: tab.selected ? "#000000" : "#dddddd"
            border.width: 2
            border.color: "#000000"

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

        Text {
            id: tabText
            anchors.centerIn: tabBg
            text: tab.label
            color: tab.selected ? "#ffffff" : "#000000"
            font.family: "Monocraft"
            font.pixelSize: 12
            font.weight: 900
        }

        MouseArea {
            id: tabMouseArea
            anchors.fill: tabBg
            cursorShape: Qt.PointingHandCursor
            onClicked: tab.clicked()
        }
    }

    AsciiTransition {
        id: asciiFx
    }

    IpcHandler {
        target: "picker"

        function toggle(): void {
            popup.open = !popup.open;
        }
    }

    Timer {
        id: closeTimer
        interval: 3000
        running: popup.open && !contentHover.hovered
        onTriggered: popup.open = false
    }

    PanelWindow {
        id: popup
        readonly property bool allLoaded: images.status === FolderListModel.Ready && loadedCount === images.count
        readonly property string root: "file://" + Quickshell.env("HOME") + "/Pictures/Wallpapers"
        property var colorsCache: ({})
        property bool animated: true
        property bool keyboardActive: false
        property string category: "normal"
        property var categoryList: ["normal", "ascii"]
        property bool open: false
        property int loadedCount: 0
        function cycle(step) {
            const length = categoryList.length;

            category = categoryList[(categoryList.indexOf(category) + step + length) % length];
        }

        anchors.bottom: true
        exclusiveZone: 0
        color: "transparent"
        implicitWidth: 724
        implicitHeight: 210
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        visible: open || content.y < popup.implicitHeight
        onAnimatedChanged: {
            if (closeTimer.running) {
                closeTimer.restart();
            }
        }
        onCategoryChanged: {
            if (closeTimer.running) {
                closeTimer.restart();
            }
        }
        onOpenChanged: {
            if (open) {
                keyboardActive = true;
                list.forceActiveFocus();
            }
        }

        Item {
            visible: false

            Repeater {
                model: images
                delegate: Image {
                    required property url fileUrl
                    property bool counted: false

                    function check() {
                        if (!counted && (status === Image.Ready || status === Image.Error)) {
                            counted = true;
                            popup.loadedCount++;
                        }
                    }

                    source: fileUrl
                    asynchronous: true
                    fillMode: Image.PreserveAspectCrop
                    sourceSize.width: 400

                    onStatusChanged: check()
                    Component.onCompleted: check()
                    Component.onDestruction: {
                        if (counted) {
                            popup.loadedCount--;
                        }
                    }
                }
            }
        }

        FolderListModel {
            id: categories
            folder: popup.root
            showFiles: false
        }

        FolderListModel {
            id: images
            folder: popup.category === "normal" ? popup.root + "/normal" : popup.root + "/" + popup.category
            nameFilters: popup.animated ? ["*.gif"] : ["*.png", "*.jpg", "*.jpeg", "*.webp"]
            caseSensitive: false
            showDirs: false
        }

        Item {
            id: content
            width: popup.implicitWidth
            height: popup.implicitHeight
            y: popup.open ? 0 : popup.implicitHeight

            HoverHandler {
                id: contentHover
            }

            Behavior on y {
                NumberAnimation {
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }

            BarShadow {
                shadowOffsetX: wallpaperPicker.shadowSize
                shadowOffsetY: wallpaperPicker.shadowSize
                shadowWidth: popupBg.width
                shadowHeight: popupBg.height
                barColor: popupBg.color
                border.width: 2
                border.color: "#000000"
            }

            Rectangle {
                id: popupBg
                width: content.width - wallpaperPicker.shadowSize
                height: content.height - wallpaperPicker.shadowSize
                color: "#ffffff"
                border.width: 2
                border.color: "#000000"
            }

            Row {
                anchors.left: popupBg.left
                anchors.top: popupBg.top
                anchors.leftMargin: 10
                anchors.topMargin: 10
                spacing: 8

                Tab {
                    label: "normal"
                    selected: popup.category === "normal"
                    onClicked: popup.category = "normal"
                }

                Tab {
                    label: "ascii"
                    selected: popup.category === "ascii"
                    onClicked: popup.category = "ascii"
                }
            }

            Rectangle {
                id: filter
                anchors.right: total.left
                anchors.top: popupBg.top
                anchors.topMargin: 10
                anchors.rightMargin: 10
                width: gifText.implicitWidth + 16 + wallpaperPicker.shadowSize
                height: 24 + wallpaperPicker.shadowSize
                color: "transparent"

                BarShadow {
                    shadowOffsetX: filterMouseArea.pressed ? 2 : 4
                    shadowOffsetY: filterMouseArea.pressed ? 2 : 4
                    shadowWidth: filterBg.width
                    shadowHeight: filterBg.height
                    barColor: filterBg.color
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
                    id: filterBg
                    x: filterMouseArea.pressed ? 2 : 0
                    y: filterMouseArea.pressed ? 2 : 0
                    width: filter.width - wallpaperPicker.shadowSize
                    height: filter.height - wallpaperPicker.shadowSize
                    color: popup.animated ? "#000000" : "#dddddd"
                    border.width: 2
                    border.color: "#000000"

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

                Text {
                    id: gifText
                    anchors.centerIn: filterBg
                    text: "animated"
                    color: popup.animated ? "#ffffff" : "#000000"
                    font.family: "Monocraft"
                    font.pixelSize: 12
                    font.weight: 900
                }

                MouseArea {
                    id: filterMouseArea
                    anchors.fill: filterBg
                    cursorShape: Qt.PointingHandCursor
                    onClicked: popup.animated = !popup.animated
                }
            }

            Tab {
                id: total
                anchors.right: popupBg.right
                anchors.top: popupBg.top
                anchors.topMargin: 10
                anchors.rightMargin: 10
                label: images.count + " image" + (images.count > 1 ? "s" : "")
                shadowOffset: 4
                bgOffset: 0
                cursorShape: Qt.ArrowCursor
            }

            Text {
                anchors.centerIn: popupBg
                visible: !popup.allLoaded
                text: "Loading " + popup.loadedCount + "/" + images.count
                font.family: "Monocraft"
                font.pixelSize: 18
                font.weight: 900
                color: "#000000"
            }

            ListView {
                id: list
                focus: true
                highlightMoveDuration: 150
                visible: popup.allLoaded
                anchors.fill: popupBg
                anchors.margins: 10
                anchors.topMargin: 45
                clip: true
                orientation: ListView.Horizontal
                model: images
                Keys.onPressed: event => {
                    if (!popup.keyboardActive && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                        popup.keyboardActive = true;

                        if (closeTimer.running) {
                            closeTimer.restart();
                        }

                        event.accepted = true;
                    }
                }
                Keys.onReturnPressed: {
                    if (currentItem && popup.keyboardActive) {
                        currentItem.apply();
                    }
                }
                Keys.onEnterPressed: {
                    if (currentItem && popup.keyboardActive) {
                        currentItem.apply();
                    }
                }
                Keys.onEscapePressed: popup.open = false
                Keys.onUpPressed: popup.cycle(1)
                Keys.onDownPressed: popup.cycle(-1)
                Keys.onTabPressed: popup.cycle(1)
                Keys.onSpacePressed: popup.animated = !popup.animated
                onCurrentIndexChanged: {
                    if (closeTimer.running) {
                        closeTimer.restart();
                    }
                }
                delegate: Item {
                    id: cell
                    required property url fileUrl
                    required property string fileName
                    required property string filePath
                    property string transition: fileName.startsWith("asc-") ? "grow" : "outer"
                    property real lift: imageMouseArea.containsMouse || (popup.keyboardActive && cell.ListView.isCurrentItem) ? 8 : 4
                    function apply() {
                        popup.keyboardActive = true;
                        Quickshell.execDetached(["sh", "-c", "printf '%s' \"$1\" > \"$HOME/.cache/wallpaper\"", "sh", cell.filePath]);
                        asciiFx.start(cell.filePath);
                        popup.open = false;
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
                        source: cell.fileUrl
                        depth: 0
                        rescaleSize: 64
                        onColorsChanged: {
                            if (colors.length > 0) {
                                popup.colorsCache[cell.fileUrl] = colors[0];
                            }
                        }
                    }

                    BarShadow {
                        visible: image.status === Image.Ready
                        shadowOffsetX: image.x + cell.lift
                        shadowOffsetY: image.y + cell.lift
                        shadowWidth: image.width
                        shadowHeight: image.height
                        shadowColor: quantizer.colors.length > 0 ? quantizer.colors[0] : (popup.colorsCache[cell.fileUrl] ?? "transparent")
                        border.width: 2
                        border.color: "#000000"
                    }

                    Image {
                        id: image
                        x: 5
                        y: 5
                        width: cell.width - 14
                        height: cell.height - 14
                        source: cell.fileUrl
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        sourceSize.width: 400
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

                        Text {
                            id: imageName
                            font.family: "Monocraft"
                            font.weight: 900
                            font.pixelSize: 11
                            anchors.fill: parent
                            anchors.margins: 4
                            text: cell.fileName
                            color: "#000000"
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
            }
        }
    }
}
