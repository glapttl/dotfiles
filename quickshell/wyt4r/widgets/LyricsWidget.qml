import Quickshell
import Quickshell.Io
import QtQuick
import "../components/"

Column {
    id: lyricsWidget
    readonly property bool shown: open && ready
    readonly property bool ready: lines.length > 0
    property var player
    property var lines: []
    property int current: -1
    property bool open: true
    property string key: player?.trackTitle ? player.trackTitle + "\n" + (player.trackArtist ?? "") : ""
    function load() {
        fetch.running = false;
        lines = [];
        current = -1;

        if (!key) {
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

                lyricsWidget.lines = parsed;
            }
        }
    }

    spacing: 6
    opacity: 0
    visible: opacity > 0
    scale: 0.6
    states: State {
        name: "shown"
        when: lyricsWidget.shown

        PropertyChanges {
            lyricsWidget.opacity: 1
            lyricsWidget.scale: 1
        }
    }
    transitions: [
        Transition {
            to: "shown"

            NumberAnimation {
                property: "opacity"
                duration: 200
            }

            NumberAnimation {
                property: "scale"
                duration: 400
                easing.type: Easing.OutBack
            }
        },
        Transition {
            from: "shown"

            NumberAnimation {
                property: "opacity"
                duration: 200
                easing.type: Easing.InCubic
            }

            NumberAnimation {
                property: "scale"
                duration: 200
                easing.type: Easing.InBack
            }
        }
    ]
    transform: Translate {
        y: lyricsWidget.shown ? 0 : 24

        Behavior on y {
            NumberAnimation {
                duration: 400
                easing.type: Easing.OutCubic
            }
        }
    }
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
            const now = lyricsWidget.player?.position ?? 0;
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
        height: 200
        clip: true
        interactive: false
        spacing: 6
        model: lyricsWidget.lines
        currentIndex: Math.max(lyricsWidget.current, 0)
        highlightRangeMode: ListView.StrictlyEnforceRange
        preferredHighlightBegin: 36
        preferredHighlightEnd: 72
        highlightMoveDuration: 350
        highlightMoveVelocity: -1
        delegate: TextOutline {
            required property int index
            required property var modelData
            readonly property bool active: index === lyricsWidget.current
            readonly property int offset: index - lyrics.currentIndex

            width: lyrics.width
            text: modelData.text || " "
            textFormat: Text.PlainText
            color: active ? "#ffffff" : Qt.darker("#ffffff", 1.2)
            font.family: "Monocraft"
            font.pixelSize: 22
            font.letterSpacing: 1.2
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            scale: active ? 1 : 16 / 22
            opacity: offset >= -1 && offset <= 3 ? 1 : 0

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
    }
}
