import Quickshell
import QtQuick
import QtQuick.Layouts
import "../components"

Scope {
    id: powerPopup
    readonly property bool hovered: popupContentHover.hovered
    required property Item target
    property bool open
    property real shadowSize
    property color barColor

    NoticePopup {
        id: noticePopup
        shadowSize: powerPopup.shadowSize
        barColor: powerPopup.barColor
        targetItem: powerPopup.target
    }

    PopupWindow {
        id: popup
        property bool open: powerPopup.open

        // qmllint disable unresolved-type unqualified missing-property
        anchor.window: powerPopup.target.QsWindow.window
        anchor.rect.x: powerPopup.target.QsWindow.window ? (powerPopup.target.QsWindow.window.screen.width - implicitWidth) / 2 : 0
        anchor.rect.y: powerPopup.target.QsWindow.window ? (powerPopup.target.QsWindow.window.screen.height - implicitHeight) / 2 : 0
        anchor.edges: Edges.Top | Edges.Left
        anchor.gravity: Edges.Bottom | Edges.Right
        // qmllint enable unresolved-type unqualified missing-property
        implicitWidth: popupItem.implicitWidth + 32 + powerPopup.shadowSize
        implicitHeight: popupItem.implicitHeight + 32 + powerPopup.shadowSize
        color: "transparent"
        onOpenChanged: {
            if (open) {
                popupClose.stop();
                visible = true;
                popupOpen.start();
            } else {
                popupOpen.stop();
                popupClose.start();
            }
        }

        Item {
            id: popupContent
            property real shadowFade: 1

            anchors.fill: parent
            transformOrigin: Item.Top
            scale: 0.85
            opacity: 0
            enabled: popup.open

            HoverHandler {
                id: popupContentHover
            }

            BarShadow {
                id: popupShadow
                shadowOffsetX: powerPopup.shadowSize
                shadowOffsetY: powerPopup.shadowSize
                barColor: powerPopup.barColor
                width: popupBg.width
                height: popupBg.height
                opacity: popupContent.shadowFade
                border.width: 2
                border.color: "#000000"
            }

            Rectangle {
                id: popupBg
                width: parent.width - powerPopup.shadowSize
                height: parent.height - powerPopup.shadowSize
                color: powerPopup.barColor
                border.width: 2
                border.color: "#000000"
            }

            Column {
                id: popupItem
                anchors.left: popupBg.left
                anchors.top: popupBg.top
                anchors.margins: 16
                spacing: 16

                RowLayout {
                    spacing: 16

                    Item {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 64

                        BarShadow {
                            shadowOffsetX: exitMouseArea.pressed ? 2 : 4
                            shadowOffsetY: exitMouseArea.pressed ? 2 : 4
                            barColor: "#000000"
                            width: exitBg.width
                            height: exitBg.height
                            opacity: popupContent.shadowFade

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
                            id: exitBg
                            color: "#000000"
                            width: 64
                            height: 64
                            x: exitMouseArea.pressed ? 2 : 0
                            y: exitMouseArea.pressed ? 2 : 0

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

                            TextOutline {
                                text: "\u2603\ufe0e"
                                color: "#000000"
                                outlineColor: "#ffffff"
                                font.family: "Monocraft"
                                font.pixelSize: 25
                                font.weight: 900
                                anchors.centerIn: parent
                            }
                        }

                        MouseArea {
                            id: exitMouseArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                noticePopup.text = "Reload niri?";
                                noticePopup.open = true;
                                noticePopup.command = "niri msg action quit --skip-confirmation";
                            }
                        }
                    }

                    Item {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 64

                        BarShadow {
                            shadowOffsetX: lockMouseArea.pressed ? 2 : 4
                            shadowOffsetY: lockMouseArea.pressed ? 2 : 4
                            barColor: "#000000"
                            width: lockBg.width
                            height: lockBg.height
                            opacity: popupContent.shadowFade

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
                            id: lockBg
                            color: "#000000"
                            width: 64
                            height: 64
                            x: lockMouseArea.pressed ? 2 : 0
                            y: lockMouseArea.pressed ? 2 : 0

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

                            TextOutline {
                                text: "\u2602\ufe0e"
                                color: "#000000"
                                outlineColor: "#ffffff"
                                font.family: "Monocraft"
                                font.pixelSize: 25
                                font.weight: 900
                                anchors.centerIn: parent
                            }
                        }

                        MouseArea {
                            id: lockMouseArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                noticePopup.text = "Lock device?";
                                noticePopup.open = true;
                                noticePopup.command = "qs -c wyt4r ipc call lock start";
                            }
                        }
                    }
                }

                RowLayout {
                    id: popupLayout
                    spacing: 16

                    Item {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 64

                        BarShadow {
                            shadowOffsetX: offMouseArea.pressed ? 2 : 4
                            shadowOffsetY: offMouseArea.pressed ? 2 : 4
                            barColor: "#000000"
                            width: offBg.width
                            height: offBg.height
                            opacity: popupContent.shadowFade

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
                            id: offBg
                            color: "#000000"
                            width: 64
                            height: 64
                            x: offMouseArea.pressed ? 2 : 0
                            y: offMouseArea.pressed ? 2 : 0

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

                            TextOutline {
                                text: "\u2620"
                                color: "#000000"
                                outlineColor: "#ffffff"
                                font.family: "Monocraft"
                                font.pixelSize: 26
                                font.weight: 900
                                anchors.centerIn: parent
                            }
                        }

                        MouseArea {
                            id: offMouseArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                noticePopup.text = "Shutdown device?";
                                noticePopup.open = true;
                                noticePopup.command = "poweroff";
                            }
                        }
                    }

                    Item {
                        Layout.preferredWidth: 64
                        Layout.preferredHeight: 64

                        BarShadow {
                            shadowOffsetX: restartMouseArea.pressed ? 2 : 4
                            shadowOffsetY: restartMouseArea.pressed ? 2 : 4
                            barColor: "#000000"
                            width: restartBg.width
                            height: restartBg.height
                            opacity: popupContent.shadowFade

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
                            id: restartBg
                            color: "#000000"
                            width: 64
                            height: 64
                            x: restartMouseArea.pressed ? 2 : 0
                            y: restartMouseArea.pressed ? 2 : 0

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

                            TextOutline {
                                text: "\u21c4"
                                color: "#000000"
                                outlineColor: "#ffffff"
                                font.family: "Monocraft"
                                font.pixelSize: 30
                                font.weight: 900
                                anchors.centerIn: parent
                            }
                        }

                        MouseArea {
                            id: restartMouseArea
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                noticePopup.text = "Reboot device?";
                                noticePopup.open = true;
                                noticePopup.command = "reboot";
                            }
                        }
                    }
                }
            }
        }

        ParallelAnimation {
            id: popupOpen

            NumberAnimation {
                target: popupContent
                property: "scale"
                to: 1
                duration: 150
                easing.type: Easing.OutCubic
            }

            NumberAnimation {
                target: popupContent
                property: "shadowFade"
                to: 1
                duration: 150
            }

            NumberAnimation {
                target: popupContent
                property: "opacity"
                to: 1
                duration: 150
            }
        }

        ParallelAnimation {
            id: popupClose

            NumberAnimation {
                target: popupContent
                property: "scale"
                to: 0.85
                duration: 150
                easing.type: Easing.InCubic
            }

            NumberAnimation {
                target: popupContent
                property: "shadowFade"
                to: 0
                duration: 60
            }

            NumberAnimation {
                target: popupContent
                property: "opacity"
                to: 0
                duration: 150
            }

            onFinished: popup.visible = false
        }
    }
}
