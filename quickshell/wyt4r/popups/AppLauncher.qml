pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "../components"

Scope {
    id: launcher
    property real shadowSize
    property color barColor
    property string terminal: "kitty"

    IpcHandler {
        target: "launcher"

        function toggle(): void {
            popup.open = !popup.open;
        }
    }

    // qmllint disable uncreatable-type
    PanelWindow {
        // qmllint enable uncreatable-type
        id: popup
        readonly property var apps: {
            const query = search.text.trim().toLowerCase();
            const rank = app => app.name.toLowerCase().startsWith(query) ? 0 : app.name.toLowerCase().includes(query) ? 1 : 2;

            return [...DesktopEntries.applications.values].filter(app => !app.noDisplay && Quickshell.iconPath(app.icon, true) !== "" && (app.name + " " + app.genericName).toLowerCase().includes(query)).sort((a, b) => rank(a) - rank(b) || a.name.localeCompare(b.name));
        }
        readonly property int rowHeight: 36 + launcher.shadowSize + 4
        readonly property int listHeight: Math.max(1, Math.min(apps.length, maxRows)) * rowHeight
        readonly property real contentHeight: list.y + listHeight + list.anchors.bottomMargin + launcher.shadowSize
        property int maxRows: 7
        property bool open: false
        function launch(app) {
            if (!app) {
                return;
            }

            if (app.runInTerminal) {
                Quickshell.execDetached({
                    command: [launcher.terminal, "-e", ...app.command],
                    workingDirectory: app.workingDirectory
                });
            } else {
                app.execute();
            }

            open = false;
        }

        anchors.top: true
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        implicitWidth: 424
        implicitHeight: maxRows * rowHeight + list.y + list.anchors.bottomMargin + launcher.shadowSize + 20
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        visible: open || content.slide < 1
        mask: Region {
            item: content
        }
        onOpenChanged: {
            if (open) {
                search.text = "";
                list.currentIndex = 0;
                search.forceActiveFocus();
            }
        }

        Item {
            id: content
            property real slide: popup.open ? 0 : 1

            width: popup.implicitWidth
            height: popup.contentHeight
            y: -slide * height

            HoverHandler {
                id: contentHover
            }

            Timer {
                id: closeTimer
                interval: 4000
                running: popup.open && !contentHover.hovered
                onTriggered: popup.open = false
            }

            Behavior on height {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on slide {
                NumberAnimation {
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }

            BarShadow {
                shadowOffsetX: popupBg.x + launcher.shadowSize
                shadowOffsetY: popupBg.y + launcher.shadowSize
                shadowWidth: popupBg.width
                shadowHeight: popupBg.height
                barColor: popupBg.color
                border.width: 2
                border.color: "#000000"
            }

            Rectangle {
                id: popupBg
                width: content.width - launcher.shadowSize
                height: content.height - launcher.shadowSize
                color: "#ffffff"
                border.width: 2
                border.color: "#000000"
            }

            BarShadow {
                shadowOffsetX: searchBox.x + launcher.shadowSize
                shadowOffsetY: searchBox.y + launcher.shadowSize
                shadowWidth: searchBox.width
                shadowHeight: searchBox.height
                barColor: searchBox.color
                border.width: 2
                border.color: "#000000"
            }

            Rectangle {
                id: searchBox
                anchors.left: popupBg.left
                anchors.right: popupBg.right
                anchors.top: popupBg.top
                anchors.rightMargin: 15 + launcher.shadowSize
                anchors.margins: 15
                height: 32
                color: launcher.barColor
                border.width: 2
                border.color: "#000000"

                TextInput {
                    id: search
                    anchors.fill: parent
                    anchors.rightMargin: 8
                    anchors.leftMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    color: "transparent"
                    font.family: "Monocraft"
                    font.pixelSize: 12
                    font.letterSpacing: 1.2
                    cursorDelegate: Item {}
                    onTextChanged: {
                        list.currentIndex = 0;

                        if (closeTimer.running) {
                            closeTimer.restart();
                        }
                    }
                    onAccepted: popup.launch(popup.apps[list.currentIndex])
                    Keys.onEscapePressed: popup.open = false
                    Keys.onUpPressed: list.decrementCurrentIndex()
                    Keys.onDownPressed: list.incrementCurrentIndex()
                    Keys.onTabPressed: list.incrementCurrentIndex()

                    TextOutline {
                        anchors.verticalCenter: parent.verticalCenter
                        x: {
                            search.cursorRectangle;

                            return search.text ? search.positionToRectangle(0).x + 2 : 2;
                        }
                        text: search.text || "Enter query"
                        color: "#ffffff"
                        font: search.font
                    }
                }
            }

            ListView {
                id: list
                anchors.left: searchBox.left
                anchors.right: popupBg.right
                anchors.top: searchBox.bottom
                anchors.bottom: popupBg.bottom
                anchors.topMargin: 15
                anchors.rightMargin: 15
                anchors.bottomMargin: 15
                clip: true
                model: popup.apps
                highlightMoveDuration: 0
                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: ListView.isCurrentItem

                    width: list.width
                    height: 36 + launcher.shadowSize + 4

                    BarShadow {
                        visible: row.selected
                        shadowOffsetX: launcher.shadowSize
                        shadowOffsetY: launcher.shadowSize
                        shadowWidth: card.width
                        shadowHeight: card.height
                        barColor: card.color
                        border.width: 2
                        border.color: "#000000"
                    }

                    Rectangle {
                        id: card
                        width: row.width - launcher.shadowSize
                        height: 36
                        color: row.selected ? "#000000" : "#ffffff"
                        border.width: 2
                        border.color: "#000000"

                        IconImage {
                            id: icon
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            implicitSize: 24
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                        }

                        TextOutline {
                            anchors.left: icon.right
                            anchors.right: parent.right
                            anchors.margins: 10
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.name
                            elide: Text.ElideRight
                            color: row.selected ? "#000000" : "#ffffff"
                            outlineColor: row.selected ? "#ffffff" : "#000000"
                            font.family: "Monocraft"
                            font.pixelSize: 12
                            font.letterSpacing: 1.2
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onPositionChanged: list.currentIndex = row.index
                            onClicked: popup.launch(row.modelData)
                        }
                    }
                }
                onCurrentIndexChanged: {
                    if (closeTimer.running) {
                        closeTimer.restart();
                    }
                }
            }

            TextOutline {
                anchors.centerIn: list
                visible: list.count === 0
                text: "No apps"
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 12
            }
        }
    }
}
