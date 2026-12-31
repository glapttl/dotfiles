pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Networking
import "../components"
import "../utils/fetchers"

Scope {
    id: controlPanel
    readonly property bool wifiOn: wifiSettle.running ? wifiTarget : Networking.wifiEnabled
    property real shadowSize
    property color barColor
    property var notifications
    property bool wifiTarget: false
    component Box: Item {
        id: box
        default property alias content: face.data
        property real shadow
        property real push: 0
        property color fill: "#ffffff"

        BarShadow {
            shadowOffsetX: box.shadow
            shadowOffsetY: box.shadow
            shadowWidth: face.width
            shadowHeight: face.height
            barColor: box.fill
            border.width: 2
            border.color: "#000000"
        }

        Rectangle {
            id: face
            x: box.push
            y: box.push
            width: box.width - box.shadow
            height: box.height - box.shadow
            color: box.fill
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
    }
    component Label: TextOutline {
        property bool inverted: false

        color: inverted ? "#000000" : "#ffffff"
        outlineColor: inverted ? "#ffffff" : "#000000"
        font.family: "Monocraft"
        font.pixelSize: 12
        font.letterSpacing: 1.2
    }
    component Toggle: Box {
        id: toggle
        readonly property bool down: area.pressed || hold.running
        property string label
        property bool active: false
        signal clicked

        height: 36 + shadow
        fill: active || down ? "#000000" : "#ffffff"
        push: down ? shadow : 0

        Timer {
            id: hold
            interval: 120
        }

        Item {
            width: toggle.width - toggle.shadow
            height: 36

            Label {
                anchors.centerIn: parent
                text: toggle.label
                inverted: toggle.active || toggle.down
            }

            MouseArea {
                id: area
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    hold.restart();
                    toggle.clicked();
                }
            }
        }
    }
    component Bar: Box {
        id: bar
        property string label
        property real value: 0
        signal moved(real v)

        height: 36 + shadow

        Item {
            width: bar.width - bar.shadow
            height: 36

            Rectangle {
                x: 4
                y: 4
                width: (parent.width - 8) * Math.min(1, bar.value)
                height: parent.height - 8
                color: "#000000"
            }

            Label {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: bar.label === "Muted" ? "Volume Muted" : bar.label + " " + Math.round(bar.value * 100) + "%"
            }

            MouseArea {
                function set(mx) {
                    bar.moved(Math.max(0, Math.min(1, mx / width)));
                }

                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => set(mouse.x)
                onPositionChanged: mouse => set(mouse.x)
            }
        }
    }

    IpcHandler {
        target: "control"

        function toggle(): void {
            popup.open = !popup.open;
        }
    }

    Timer {
        id: wifiSettle
        interval: 1500
    }

    // qmllint disable uncreatable-type
    PanelWindow {
        // qmllint enable uncreatable-type
        id: popup
        property bool open: false
        property string armed: ""

        anchors.bottom: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        implicitWidth: 424 + 14
        implicitHeight: content.height + 14
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        visible: open || content.slide < 1
        mask: Region {
            item: content
        }
        onOpenChanged: {
            armed = "";

            if (open) {
                content.forceActiveFocus();
            }
        }

        Item {
            id: content
            property real slide: popup.open ? 0 : 1

            width: 424
            height: column.implicitHeight + 30 + controlPanel.shadowSize
            x: slide * popup.width
            y: 0
            Keys.onEscapePressed: popup.open = false

            Behavior on slide {
                NumberAnimation {
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }

            Box {
                anchors.fill: parent
                shadow: controlPanel.shadowSize
            }

            Column {
                id: column
                x: 15
                y: 15
                width: content.width - controlPanel.shadowSize - 30
                spacing: 10

                Bar {
                    width: column.width
                    shadow: controlPanel.shadowSize
                    label: Volume.muted ? "Muted" : "Volume"
                    value: Volume.level
                    onMoved: volume => Volume.changeVolume(volume - Volume.level)
                }

                Bar {
                    width: column.width
                    shadow: controlPanel.shadowSize
                    label: "Brightness"
                    value: Brightness.level / 100
                    onMoved: brightness => Quickshell.execDetached(["brightnessctl", "set", Math.max(1, Math.round(brightness * 100)) + "%"])
                }

                Row {
                    spacing: 10

                    Repeater {
                        model: ["Wi-Fi", "Dismiss", "Mute"]
                        delegate: Toggle {
                            required property string modelData

                            width: (column.width - 20) / 3
                            shadow: controlPanel.shadowSize
                            label: modelData
                            active: modelData === "Wi-Fi" ? controlPanel.wifiOn : modelData === "Mute" && Volume.muted
                            onClicked: {
                                if (modelData === "Wi-Fi") {
                                    controlPanel.wifiTarget = !controlPanel.wifiOn;
                                    wifiSettle.restart();
                                    Networking.wifiEnabled = controlPanel.wifiTarget;
                                } else if (modelData === "Dismiss") {
                                    controlPanel.notifications?.dismissAll();
                                    Quickshell.execDetached(["sh", "-c", "notify-send \"Clear Notifications\" \"All notifications have been cleared\""])
                                } else {
                                    Volume.toggleMute();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
