pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import "../components"

Scope {
    id: notification
    property real shadowSize
    property color barColor
    property real cardWidth: 420
    property real topMargin: 8
    property real rightMargin: 14
    function dismissAll() {
        for (let i = 0; i < cards.count; i++) {
            cards.itemAt(i)?.close(true);
        }
    }

    NotificationServer {
        id: notificationServer
        bodySupported: true
        onNotification: notif => notif.tracked = true
    }

    // qmllint disable uncreatable-type
    PanelWindow {
        // qmllint enable uncreatable-type
        id: notificationWidget
        anchors.top: true
        anchors.right: true
        exclusiveZone: 0
        color: "transparent"
        implicitWidth: notification.cardWidth + notification.shadowSize + notification.rightMargin
        implicitHeight: Math.max(1, list.implicitHeight + notification.topMargin)
        visible: cards.count > 0
        mask: Region {
            item: list
        }

        Column {
            id: list
            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: notification.topMargin
            anchors.rightMargin: notification.rightMargin
            spacing: 8

            Repeater {
                id: cards
                model: notificationServer.trackedNotifications
                delegate: Item {
                    id: card
                    required property Notification modelData
                    property bool closedByUser: false

                    function close(byUser) {
                        if (slideOut.running) {
                            return;
                        }

                        closedByUser = byUser;
                        slideIn.stop();
                        slideOut.start();
                    }

                    width: notification.cardWidth + notification.shadowSize
                    height: notificationBg.height + notification.shadowSize
                    transform: Translate {
                        id: slide
                    }

                    NumberAnimation {
                        id: slideIn
                        target: slide
                        property: "x"
                        from: card.width + 20
                        to: 0
                        duration: 250
                        easing.type: Easing.OutCubic
                        running: true
                    }

                    NumberAnimation {
                        id: slideOut
                        target: slide
                        property: "x"
                        to: card.width + 20
                        duration: 250
                        easing.type: Easing.InCubic
                        onFinished: card.closedByUser ? card.modelData.dismiss() : card.modelData.expire()
                    }

                    BarShadow {
                        shadowOffsetX: notification.shadowSize
                        shadowOffsetY: notification.shadowSize
                        shadowWidth: notificationBg.width
                        shadowHeight: notificationBg.height
                        barColor: notification.barColor
                        border.width: 2
                        border.color: "#000000"
                    }

                    Rectangle {
                        id: notificationBg
                        width: notification.cardWidth
                        height: notificationText.implicitHeight + 24
                        color: "#ffffff"
                        border.width: 2
                        border.color: "#000000"

                        Column {
                            id: notificationText
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.topMargin: 12
                            width: parent.width - 24
                            spacing: 10

                            TextOutline {
                                id: title
                                color: "#ffffff"
                                width: parent.width
                                text: card.modelData.summary
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                font.family: "Monocraft"
                                font.pixelSize: 14
                                font.weight: 900
                                font.letterSpacing: 1.2
                            }

                            Item {
                                width: parent.width
                                height: titleContainer.height + notification.shadowSize

                                BarShadow {
                                    shadowOffsetX: notification.shadowSize
                                    shadowOffsetY: notification.shadowSize
                                    shadowWidth: titleContainer.width
                                    shadowHeight: titleContainer.height
                                    barColor: titleContainer.color
                                }

                                Rectangle {
                                    id: titleContainer
                                    width: parent.width - notification.shadowSize
                                    height: summary.implicitHeight + 24
                                    color: "#000000"

                                    TextOutline {
                                        id: summary
                                        outlineColor: "#ffffff"
                                        anchors.centerIn: parent
                                        width: parent.width - 24
                                        text: card.modelData.body
                                        textFormat: Text.PlainText
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 3
                                        elide: Text.ElideRight
                                        font.family: "Monocraft"
                                        font.pixelSize: 14
                                        font.letterSpacing: 1.2
                                    }
                                }
                            }
                        }
                    }

                    MouseArea {
                        id: notificationMouseArea
                        anchors.fill: notificationBg
                        hoverEnabled: true
                        onClicked: card.close(true)
                    }

                    Timer {
                        id: closeTimer
                        interval: 4000
                        running: !notificationMouseArea.containsMouse
                        onTriggered: card.close(false)
                    }
                }
            }
        }
    }
}
