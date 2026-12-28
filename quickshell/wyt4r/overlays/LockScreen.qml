pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../components"

Scope {
    id: lockScreen
    property var mprisRef
    property color barColor
    property bool unlocking: false
    property string password: ""

    IpcHandler {
        target: "lock"

        function start(): void {
            lockScreen.unlocking = false;
            session.locked = true;
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    Timer {
        id: clearTimer
        interval: 1500
        onTriggered: {
            lockScreen.password = "";
            lockScreen.barColor = "#ffffff";
        }
    }

    PamContext {
        id: pam
        onPamMessage: {
            if (responseRequired) {
                respond(lockScreen.password);
            }
        }
        onCompleted: result => {
            clearTimer.start();

            const success = result === PamResult.Success;

            lockScreen.barColor = success ? "#33ff00" : "#ff0808";

            if (success) {
                lockScreen.unlocking = true;
            }
        }
    }

    WlSessionLock {
        id: session

        WlSessionLockSurface {
            color: "#000000"

            LockScreenOverlay {
                id: lockScreenOverlay
                anchors.fill: parent
                leaving: lockScreen.unlocking
                onLeave: session.locked = false
            }

            Rectangle {
                id: clockContainer
                property int padding: 18

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.leftMargin: 30
                anchors.topMargin: 30
                color: lockScreenOverlay.bright ? "#aa000000" : "transparent"
                width: metrics.tightBoundingRect.width + padding * 2
                height: metrics.tightBoundingRect.height + padding * 2
                transform: Translate {
                    y: lockScreenOverlay.done ? 0 : -(clockText.height + 30 + clockContainer.padding * 2)

                    Behavior on y {
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                TextMetrics {
                    id: metrics
                    font: clockText.font
                    text: clockText.text
                }

                Text {
                    id: clockText
                    x: clockContainer.padding - metrics.tightBoundingRect.x
                    y: clockContainer.padding - (baselineOffset + metrics.tightBoundingRect.y)
                    text: Qt.formatTime(clock.date, "hh:mm")
                    color: "#ffffff"
                    font.family: "Monocraft"
                    font.pixelSize: 120
                    font.weight: 900
                }
            }

            Rectangle {
                id: songContainer
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.bottomMargin: 30
                anchors.leftMargin: 30
                width: (songArtContainer.visible ? songArtContainer.width + 16 : 0) + metadata.width + 8
                height: songArtContainer.height
                color: (lockScreenOverlay.bright && songArt.status === Image.Ready) ? "#aa000000" : "transparent"
                transform: Translate {
                    y: lockScreenOverlay.done ? 0 : (songArtContainer.height + 30)

                    Behavior on y {
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                Rectangle {
                    id: songArtContainer
                    property var colorsCache: ({})
                    property url quantizerSource: ""

                    visible: songArt.status === Image.Ready
                    width: 150
                    height: 150
                    color: "transparent"

                    ColorQuantizer {
                        id: quantizer
                        source: songArtContainer.quantizerSource
                        depth: 0
                        rescaleSize: 64
                        onColorsChanged: {
                            if (colors.length > 0 && songArt.source !== "") {
                                const next = Object.assign({}, songArtContainer.colorsCache);

                                next[songArt.source] = colors[0];
                                songArtContainer.colorsCache = next;
                            }
                        }
                    }

                    BarShadow {
                        id: songArtShadow
                        visible: songArt.status === Image.Ready
                        shadowOffsetX: songArt.x + 4
                        shadowOffsetY: songArt.y + 4
                        barColor: quantizer.colors.length > 0 ? quantizer.colors[0] : (songArtContainer.colorsCache[songArt.source] ?? "transparent")
                        shadowWidth: songArt.width
                        shadowHeight: songArt.height
                    }

                    Image {
                        id: songArt
                        anchors.fill: parent
                        anchors.margins: 10
                        fillMode: Image.PreserveAspectCrop
                        cache: false
                        sourceSize: Qt.size(260, 260)
                        asynchronous: true
                        source: lockScreen.mprisRef.activePlayer?.trackArtUrl ?? ""
                        onStatusChanged: {
                            if (status === Image.Ready && source !== "") {
                                const link = source.toString();

                                if (link.startsWith("file://")) {
                                    songArtContainer.quantizerSource = source;
                                } else {
                                    const tmpPath = "/tmp/qs-cover-" + Qt.md5(link) + ".png";

                                    songArt.grabToImage(function (result) {
                                        if (result.saveToFile(tmpPath)) {
                                            songArtContainer.quantizerSource = "file://" + tmpPath;
                                        }
                                    });
                                }
                            }
                        }
                    }
                }

                Column {
                    id: metadata
                    anchors.left: songArtContainer.right
                    anchors.leftMargin: 10
                    anchors.verticalCenter: songArtContainer.verticalCenter
                    width: 320
                    spacing: 8
                    visible: (lockScreen.mprisRef.activePlayer?.trackTitle ?? "") !== ""

                    Text {
                        width: parent.width
                        text: lockScreen.mprisRef.activePlayer?.trackTitle ?? ""
                        color: "#ffffff"
                        font.pixelSize: 20
                        font.family: "Monocraft"
                        font.weight: 900
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        text: lockScreen.mprisRef.activePlayer?.trackArtist ?? ""
                        color: Qt.darker("#ffffff", 1.2)
                        font.family: "Monocraft"
                        font.weight: 900
                        font.pixelSize: 16
                        elide: Text.ElideRight
                        visible: text !== ""
                    }

                    Text {
                        width: parent.width
                        text: lockScreen.mprisRef.activePlayer?.trackAlbum ?? ""
                        color: Qt.darker("#ffffff", 1.4)
                        font.family: "Monocraft"
                        font.weight: 900
                        font.pixelSize: 16
                        elide: Text.ElideRight
                        visible: text !== ""
                    }
                }
            }

            Item {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.rightMargin: 30
                anchors.bottomMargin: 30
                width: inputBg.width
                height: inputBg.height
                transform: Translate {
                    y: lockScreenOverlay.done ? 0 : 100

                    Behavior on y {
                        NumberAnimation {
                            duration: 500
                            easing.type: Easing.OutCubic
                        }
                    }
                }

                BarShadow {
                    id: inputShadow
                    shadowOffsetX: 4
                    shadowOffsetY: 4
                    barColor: lockScreen.barColor
                    width: inputBg.width
                    height: inputBg.height
                }

                Rectangle {
                    id: inputBg
                    width: Math.max(220, Math.min(input.contentWidth + 20, 400))
                    height: 35
                    color: lockScreen.barColor

                    TextInput {
                        id: input
                        anchors.fill: parent
                        horizontalAlignment: TextInput.AlignHCenter
                        verticalAlignment: TextInput.AlignVCenter
                        focus: true
                        clip: true
                        cursorDelegate: Item {}
                        passwordCharacter: "■"
                        font.letterSpacing: 4
                        echoMode: TextInput.Password
                        readOnly: pam.active || !lockScreenOverlay.done
                        text: lockScreen.password
                        onTextEdited: lockScreen.password = text
                        onAccepted: {
                            if (text !== "" && !pam.active) {
                                pam.start();
                            }
                        }
                    }
                }
            }
        }
    }
}
