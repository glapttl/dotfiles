import Quickshell
import QtQuick
import QtQuick.Layouts

PopupWindow {
    id: noticePopup
    required property Item targetItem
    property real bottomMargin: 25
    property real shadowSize
    property color barColor
    property string command
    property string text: "Are you sure?"
    property string click
    property bool open: false

    // qmllint disable unresolved-type unqualified missing-property
    anchor.window: noticePopup.targetItem.QsWindow.window
    anchor.rect.x: noticePopup.targetItem.QsWindow.window ? (noticePopup.targetItem.QsWindow.window.screen.width - implicitWidth) / 2 : 0
    anchor.rect.y: noticePopup.targetItem.QsWindow.window ? noticePopup.targetItem.QsWindow.window.screen.height - implicitHeight - noticePopup.bottomMargin : 0
    anchor.edges: Edges.Top | Edges.Left
    anchor.gravity: Edges.Bottom | Edges.Right
    // qmllint enable unresolved-type unqualified missing-property
    implicitWidth: popupLayout.implicitWidth + 32 + noticePopup.shadowSize
    implicitHeight: popupLayout.implicitHeight + 32 + noticePopup.shadowSize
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

    Timer {
        id: closeTimer
        interval: 4000
        running: noticePopup.open && !popupContentHover.hovered
        onTriggered: noticePopup.open = false
    }

    Item {
        id: popupContent
        property real shadowFade: 1

        anchors.fill: parent
        transformOrigin: Item.Top
        layer.smooth: true
        layer.enabled: true
        scale: 0.85
        opacity: 0
        enabled: noticePopup.open

        HoverHandler {
            id: popupContentHover
        }

        BarShadow {
            id: popupShadow
            shadowOffsetX: noticePopup.shadowSize
            shadowOffsetY: noticePopup.shadowSize
            barColor: noticePopup.barColor
            width: popupBg.width
            height: popupBg.height
            opacity: popupContent.shadowFade
            border.width: 2
            border.color: "#000000"
        }

        Rectangle {
            id: popupBg
            width: parent.width - noticePopup.shadowSize
            height: parent.height - noticePopup.shadowSize
            color: noticePopup.barColor
            border.width: 2
            border.color: "#000000"
        }

        ColumnLayout {
            id: popupLayout
            anchors.left: popupBg.left
            anchors.top: popupBg.top
            anchors.topMargin: 16
            anchors.leftMargin: 16
            spacing: 20

            Row {
                spacing: 8
                Layout.alignment: Qt.AlignHCenter

                TextOutline {
                    text: "["
                    color: "#ffffff"
                    font.family: "Monocraft"
                    font.pixelSize: 16
                    font.weight: 900
                }

                TextOutline {
                    text: noticePopup.text
                    color: "#ffffff"
                    font.family: "Monocraft"
                    font.pixelSize: 16
                    font.weight: 900
                    font.letterSpacing: 1.2
                }

                TextOutline {
                    text: "]"
                    color: "#ffffff"
                    font.family: "Monocraft"
                    font.pixelSize: 16
                    font.weight: 900
                }
            }

            Row {
                spacing: 20
                Layout.alignment: Qt.AlignHCenter

                Item {
                    width: 64
                    height: 32

                    BarShadow {
                        shadowOffsetX: agreedMouseArea.pressed ? 2 : 4
                        shadowOffsetY: agreedMouseArea.pressed ? 2 : 4
                        barColor: "#000000"
                        width: agreedBg.width
                        height: agreedBg.height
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
                        id: agreedBg
                        color: "#000000"
                        width: 64
                        height: 32
                        x: agreedMouseArea.pressed ? 2 : 0
                        y: agreedMouseArea.pressed ? 2 : 0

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
                            text: "\u2714\ufe0e"
                            color: "#000000"
                            outlineColor: "#ffffff"
                            font.family: "Monocraft"
                            font.pixelSize: 24
                            font.weight: 900
                            anchors.centerIn: parent
                        }
                    }

                    MouseArea {
                        id: agreedMouseArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Quickshell.execDetached(["sh", "-c", noticePopup.command]);
                            noticePopup.open = false;
                        }
                    }
                }

                Item {
                    width: 64
                    height: 32

                    BarShadow {
                        shadowOffsetX: disagreeMouseArea.pressed ? 2 : 4
                        shadowOffsetY: disagreeMouseArea.pressed ? 2 : 4
                        barColor: "#000000"
                        width: disagreeBg.width
                        height: disagreeBg.height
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
                        id: disagreeBg
                        color: "#000000"
                        width: 64
                        height: 32
                        x: disagreeMouseArea.pressed ? 2 : 0
                        y: disagreeMouseArea.pressed ? 2 : 0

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
                            text: "\u274c\ufe0e"
                            color: "#000000"
                            outlineColor: "#ffffff"
                            font.family: "Monocraft"
                            font.pixelSize: 20
                            font.weight: 900
                            anchors.centerIn: parent
                        }
                    }

                    MouseArea {
                        id: disagreeMouseArea
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: noticePopup.open = false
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

        onFinished: noticePopup.visible = false
    }
}
