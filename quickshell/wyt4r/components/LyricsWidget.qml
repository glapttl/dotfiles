pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Io
import QtQuick
import "../components/"

Column {
    id: lyricsWidget
    readonly property bool shown: open && ready
    readonly property bool ready: lines.length > 0
    readonly property bool hovered: lyricsMouseArea.containsMouse
    property var player
    property var lines: []
    property int current: -1
    property real timeOffset: 0
    property bool open: true
    property string key: player?.trackTitle ? player.trackTitle + "\n" + (player.trackArtist ?? "") : ""
    function load() {
        fetch.running = false;
        lines = [];
        current = -1;

        if (!key) {
            lines = [
                {
                    time: 0,
                    text: "No lyrics"
                },
                {
                    time: 5,
                    text: "Are you still here?"
                },
                {
                    time: 10,
                    text: "Please do not go"
                }
            ];
            return;
        }

        const artist = (player.trackArtist ?? "").replace(/ - Topic$/, "");

        fetch.command = [Quickshell.env("HOME") + "/.local/bin/syncedlyrics", player.trackTitle + " " + artist, "-p", "Lrclib", "NetEase", "--synced-only", "-o", "/tmp/qs-lyrics.lrc"];
        fetch.running = true;
    }

    Process {
        id: fetch
        stdout: StdioCollector {
            onStreamFinished: {
                const parsed = text.split("\n").map(line => {
                    const message = line.match(/^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/);

                    return message ? {
                        time: Number(message[1]) * 60 + Number(message[2]),
                        text: message[3]
                    } : null;
                }).filter(Boolean);

                if (parsed.length && parsed[0].time > 1) {
                    parsed.unshift({
                        time: 0,
                        text: "♪"
                    });
                }

                if (delay.running) {
                    return;
                }

                lyricsWidget.lines = parsed.length ? parsed : [
                    {
                        time: 0,
                        text: "No lyrics"
                    },
                    {
                        time: 5,
                        text: "Are you still here?"
                    },
                    {
                        time: 10,
                        text: "Please do not go"
                    }
                ];
            }
        }
    }

    spacing: 6
    opacity: 0
    visible: opacity > 0
    states: State {
        name: "shown"
        when: lyricsWidget.shown

        PropertyChanges {
            lyricsWidget.opacity: 1
        }
    }
    transitions: [
        Transition {
            to: "shown"

            NumberAnimation {
                property: "opacity"
                duration: 200
            }
        },
        Transition {
            from: "shown"

            SequentialAnimation {
                PauseAnimation {
                    duration: 500
                }

                NumberAnimation {
                    property: "opacity"
                    duration: 200
                    easing.type: Easing.InCubic
                }
            }
        }
    ]
    onKeyChanged: {
        lines = [];
        current = -1;
        delay.restart();
    }
    Component.onCompleted: delay.restart()

    Timer {
        id: delay
        interval: 800
        onTriggered: lyricsWidget.load()
    }

    Timer {
        interval: 250
        running: lyricsWidget.visible && lyricsWidget.ready
        repeat: true
        onTriggered: {
            const now = (lyricsWidget.player?.position ?? 0) + lyricsWidget.timeOffset;
            let i = -1;

            while (i + 1 < lyricsWidget.lines.length && lyricsWidget.lines[i + 1].time <= now) {
                i++;
            }

            lyricsWidget.current = i;
        }
    }

    ListView {
        id: lyrics
        width: lyricsWidget.width
        height: 220
        clip: true
        interactive: false
        spacing: 6
        model: lyricsWidget.lines
        currentIndex: Math.max(lyricsWidget.current, 0)
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 72
        preferredHighlightEnd: 108
        highlightMoveDuration: 350
        highlightMoveVelocity: -1
        delegate: TextOutline {
            id: lyricLine
            required property int index
            required property var modelData
            readonly property bool active: index === lyricsWidget.current
            readonly property int offset: index - lyrics.currentIndex
            readonly property int stagger: Math.max(0, Math.min(offset + 2, 4))
            property real slide: -(lyrics.width + 60)

            width: lyrics.width - 8
            text: modelData.text || " "
            textFormat: Text.PlainText
            color: active ? "#ffffff" : Qt.darker("#ffffff", 1.2)
            font.family: "Monocraft"
            font.pixelSize: 20
            font.letterSpacing: 1.2
            leftPadding: prefix.implicitWidth
            transformOrigin: Item.Left
            horizontalAlignment: Text.AlignLeft
            wrapMode: Text.Wrap
            scale: active ? 1 : 14 / 20
            opacity: offset >= -2 && offset <= 2 ? 1 : 0
            transform: Translate {
                x: lyricLine.slide + 4
            }
            states: State {
                name: "shown"
                when: lyricsWidget.shown

                PropertyChanges {
                    lyricLine.slide: 0
                }
            }
            transitions: [
                Transition {
                    to: "shown"

                    SequentialAnimation {
                        PauseAnimation {
                            duration: lyricLine.stagger * 100
                        }

                        NumberAnimation {
                            property: "slide"
                            duration: 500
                            easing.type: Easing.OutCubic
                        }
                    }
                },
                Transition {
                    from: "shown"

                    SequentialAnimation {
                        PauseAnimation {
                            duration: (4 - lyricLine.stagger) * 100
                        }

                        NumberAnimation {
                            property: "slide"
                            duration: 500
                            easing.type: Easing.InCubic
                        }
                    }
                }
            ]

            TextOutline {
                id: prefix
                visible: lyricLine.modelData.text !== ""
                text: "> "
                color: lyricLine.color
                font: lyricLine.font
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 350
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 350
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: 350
                }
            }
        }

        MouseArea {
            id: lyricsMouseArea
            hoverEnabled: true
            anchors.fill: lyrics
            acceptedButtons: Qt.RightButton
            onClicked: lyricsWidget.timeOffset = 0
            onWheel: scrollEvent => {
                const step = scrollEvent.angleDelta.y > 0 ? 0.5 : -0.5;

                lyricsWidget.timeOffset = Math.round((lyricsWidget.timeOffset + step) * 10) / 10;
                scrollEvent.accepted = true;
            }
        }
    }

    TextOutline {
        id: offsetText
        property real slide: lyrics.height + 60

        topPadding: 10
        text: "Offset: " + (lyricsWidget.timeOffset > 0 ? "+" : "") + lyricsWidget.timeOffset.toFixed(1) + "s"
        color: "#ffffff"
        font.family: "Monocraft"
        font.pixelSize: 12
        font.letterSpacing: 1.2
        transform: Translate {
            y: offsetText.slide - 4
        }
        states: State {
            name: "shown"
            when: lyricsWidget.shown

            PropertyChanges {
                offsetText.slide: 0
            }
        }
        transitions: [
            Transition {
                to: "shown"

                SequentialAnimation {
                    PauseAnimation {
                        duration: 700
                    }

                    NumberAnimation {
                        property: "slide"
                        duration: 500
                        easing.type: Easing.OutCubic
                    }
                }
            },
            Transition {
                from: "shown"

                NumberAnimation {
                    property: "slide"
                    duration: 500
                    easing.type: Easing.InCubic
                }
            }
        ]
    }
}
