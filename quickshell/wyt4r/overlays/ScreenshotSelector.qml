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
            id: screenshotContainer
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
                height: screenshotContainer.sy
            }

            Rectangle {
                color: "#88000000"
                y: screenshotContainer.sy + screenshotContainer.sh
                width: parent.width
                height: parent.height - y
            }

            Rectangle {
                color: "#88000000"
                y: screenshotContainer.sy
                width: screenshotContainer.sx
                height: screenshotContainer.sh
            }

            Rectangle {
                color: "#88000000"
                x: screenshotContainer.sx + screenshotContainer.sw
                y: screenshotContainer.sy
                width: parent.width - x
                height: screenshotContainer.sh
            }

            Rectangle {
                id: selectionBorder
                readonly property int bLen: 20
                readonly property int bThick: 6
                readonly property int pad: 2

                visible: screenshotContainer.sw > 0 && screenshotContainer.sh > 0
                x: screenshotContainer.sx - (2 + pad)
                y: screenshotContainer.sy - (2 + pad)
                width: screenshotContainer.sw + (2 + pad) * 2
                height: screenshotContainer.sh + (2 + pad) * 2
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

                    Repeater {
                        model: [
                            {
                                top: true,
                                left: true
                            },
                            {
                                top: true,
                                left: false
                            },
                            {
                                top: false,
                                left: true
                            },
                            {
                                top: false,
                                left: false
                            }
                        ]

                        Item {
                            id: frameBorder
                            required property var modelData

                            opacity: screenshotContainer.sw > 50 && screenshotContainer.sh > 50 ? 1.0 : 0.0
                            visible: opacity
                            anchors.top: frameBorder.modelData.top ? parent.top : undefined
                            anchors.bottom: !frameBorder.modelData.top ? parent.bottom : undefined
                            anchors.left: frameBorder.modelData.left ? parent.left : undefined
                            anchors.right: !frameBorder.modelData.left ? parent.right : undefined

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 250
                                    easing.type: Easing.OutCubic
                                }
                            }

                            Rectangle {
                                anchors.top: frameBorder.modelData.top ? parent.top : undefined
                                anchors.bottom: !frameBorder.modelData.top ? parent.bottom : undefined
                                anchors.left: frameBorder.modelData.left ? parent.left : undefined
                                anchors.right: !frameBorder.modelData.left ? parent.right : undefined
                                width: selectionBorder.bLen + selectionBorder.pad
                                height: selectionBorder.bThick + selectionBorder.pad
                                color: "#000000"
                            }

                            Rectangle {
                                anchors.top: frameBorder.modelData.top ? parent.top : undefined
                                anchors.bottom: !frameBorder.modelData.top ? parent.bottom : undefined
                                anchors.left: frameBorder.modelData.left ? parent.left : undefined
                                anchors.right: !frameBorder.modelData.left ? parent.right : undefined
                                width: selectionBorder.bThick + selectionBorder.pad
                                height: selectionBorder.bLen + selectionBorder.pad
                                color: "#000000"
                            }

                            Rectangle {
                                anchors.top: frameBorder.modelData.top ? parent.top : undefined
                                anchors.bottom: !frameBorder.modelData.top ? parent.bottom : undefined
                                anchors.left: frameBorder.modelData.left ? parent.left : undefined
                                anchors.right: !frameBorder.modelData.left ? parent.right : undefined
                                width: selectionBorder.bLen
                                height: selectionBorder.bThick
                                color: "#ffffff"
                            }

                            Rectangle {
                                anchors.top: frameBorder.modelData.top ? parent.top : undefined
                                anchors.bottom: !frameBorder.modelData.top ? parent.bottom : undefined
                                anchors.left: frameBorder.modelData.left ? parent.left : undefined
                                anchors.right: !frameBorder.modelData.left ? parent.right : undefined
                                width: selectionBorder.bThick
                                height: selectionBorder.bLen
                                color: "#ffffff"
                            }
                        }
                    }
                }
            }

            TextOutline {
                visible: screenshotContainer.sw > 0
                x: screenshotContainer.sx
                y: Math.max(0, screenshotContainer.sy - 22)
                text: screenshotContainer.sw + " x " + screenshotContainer.sh
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 14
            }

            MouseArea {
                id: screenshotMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.SizeAllCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                Keys.onEscapePressed: screenshotSelector.active = false
                focus: true
                onPressed: event => {
                    if (event.button === Qt.RightButton) {
                        screenshotSelector.active = false;
                        return;
                    }

                    screenshotContainer.from = screenshotContainer.to = Qt.point(event.x, event.y);
                }
                onPositionChanged: event => {
                    if (pressedButtons & Qt.LeftButton) {
                        screenshotContainer.to = Qt.point(Math.max(0, Math.min(width, event.x)), Math.max(0, Math.min(height, event.y)));
                    }
                }
                onReleased: event => {
                    if (event.button !== Qt.LeftButton || screenshotContainer.sw < 5 || screenshotContainer.sh < 5) {
                        return;
                    }

                    screenshotSelector.geometry = (screenshotContainer.screen.x + screenshotContainer.sx) + "," + (screenshotContainer.screen.y + screenshotContainer.sy) + " " + screenshotContainer.sw + "x" + screenshotContainer.sh;
                    screenshotSelector.active = false;
                    capture.start();
                }
            }
        }
    }
}
