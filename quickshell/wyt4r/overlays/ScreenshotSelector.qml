pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "../components"

Scope {
    id: screenshotSelector
    property bool active: false
    property string geometry: ""
    property string fileName: Qt.formatDateTime(new Date(), "yyyy-MM-dd_HH-mm-ss") + ".png"

    IpcHandler {
        target: "shot"
        function start(): void {
            screenshotSelector.active = true;
        }
    }

    Timer {
        id: capture
        interval: 200
        onTriggered: Quickshell.execDetached(["sh", "-c", "mkdir -p \"$HOME/Pictures/Screenshots\"; f=\"$HOME/Pictures/Screenshots/$2\"; grim -g \"$1\" \"$f\" && wl-copy < \"$f\" && notify-send \"Screenshot Captured\" \"Screenshot saved as $3\"", "sh", screenshotSelector.geometry, screenshotSelector.fileName, screenshotSelector.fileName])
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            required property var modelData
            readonly property int sx: Math.round(Math.min(from.x, to.x))
            readonly property int sy: Math.round(Math.min(from.y, to.y))
            readonly property int sw: Math.round(Math.abs(to.x - from.x))
            readonly property int sh: Math.round(Math.abs(to.y - from.y))
            property point from: Qt.point(0, 0)
            property point to: Qt.point(0, 0)

            screen: modelData
            visible: screenshotSelector.active
            anchors.top: true
            anchors.bottom: true
            anchors.left: true
            anchors.right: true
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            color: "transparent"
            onVisibleChanged: from = to = Qt.point(0, 0)

            Rectangle {
                color: "#88000000"
                width: parent.width
                height: win.sy
            }

            Rectangle {
                color: "#88000000"
                y: win.sy + win.sh
                width: parent.width
                height: parent.height - y
            }

            Rectangle {
                color: "#88000000"
                y: win.sy
                width: win.sx
                height: win.sh
            }

            Rectangle {
                color: "#88000000"
                x: win.sx + win.sw
                y: win.sy
                width: parent.width - x
                height: win.sh
            }

            Rectangle {
                id: selectionBorder
                readonly property int bLen: 20
                readonly property int bThick: 6
                readonly property int pad: 2

                visible: win.sw > 0 && win.sh > 0
                x: win.sx - (2 + pad)
                y: win.sy - (2 + pad)
                width: win.sw + (2 + pad) * 2
                height: win.sh + (2 + pad) * 2
                color: "transparent"
                border.width: 2 + (pad * 2)
                border.color: "#000000"

                Rectangle {
                    id: innerFrame
                    anchors.fill: parent
                    anchors.margins: selectionBorder.pad
                    color: "transparent"
                    border.width: 2
                    border.color: "#ffffff"

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        width: selectionBorder.bLen + selectionBorder.pad
                        height: selectionBorder.bThick + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        width: selectionBorder.bThick + selectionBorder.pad
                        height: selectionBorder.bLen + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        width: selectionBorder.bLen + selectionBorder.pad
                        height: selectionBorder.bThick + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        width: selectionBorder.bThick + selectionBorder.pad
                        height: selectionBorder.bLen + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: selectionBorder.bLen + selectionBorder.pad
                        height: selectionBorder.bThick + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: selectionBorder.bThick + selectionBorder.pad
                        height: selectionBorder.bLen + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: selectionBorder.bLen + selectionBorder.pad
                        height: selectionBorder.bThick + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: selectionBorder.bThick + selectionBorder.pad
                        height: selectionBorder.bLen + selectionBorder.pad
                        color: "#000000"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        width: selectionBorder.bLen
                        height: selectionBorder.bThick
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        width: selectionBorder.bThick
                        height: selectionBorder.bLen
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        width: selectionBorder.bLen
                        height: selectionBorder.bThick
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.top: parent.top
                        anchors.right: parent.right
                        width: selectionBorder.bThick
                        height: selectionBorder.bLen
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: selectionBorder.bLen
                        height: selectionBorder.bThick
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        width: selectionBorder.bThick
                        height: selectionBorder.bLen
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: selectionBorder.bLen
                        height: selectionBorder.bThick
                        color: "#ffffff"
                    }

                    Rectangle {
                        anchors.bottom: parent.bottom
                        anchors.right: parent.right
                        width: selectionBorder.bThick
                        height: selectionBorder.bLen
                        color: "#ffffff"
                    }
                }
            }

            TextOutline {
                visible: win.sw > 0
                x: win.sx
                y: Math.max(0, win.sy - 22)
                text: win.sw + " x " + win.sh
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 14
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.CrossCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Keys.onEscapePressed: screenshotSelector.active = false
                focus: true

                onPressed: event => {
                    if (event.button === Qt.RightButton) {
                        screenshotSelector.active = false;
                        return;
                    }

                    win.from = win.to = Qt.point(event.x, event.y);
                }
                onPositionChanged: event => {
                    if (pressedButtons & Qt.LeftButton) {
                        win.to = Qt.point(Math.max(0, Math.min(width, event.x)), Math.max(0, Math.min(height, event.y)));
                    }
                }
                onReleased: event => {
                    if (event.button !== Qt.LeftButton || win.sw < 5 || win.sh < 5) {
                        return;
                    }

                    screenshotSelector.geometry = (win.screen.x + win.sx) + "," + (win.screen.y + win.sy) + " " + win.sw + "x" + win.sh;
                    screenshotSelector.active = false;
                    capture.start();
                }
            }
        }
    }
}
