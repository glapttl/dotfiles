import QtQuick
import "../components/"

Column {
    id: lyricsWidget
    readonly property bool shown: open && ready
    property var player
    property var lines: []
    property int current: -1
    property bool ready: false
    property bool open: true
    property string key: player?.trackTitle ? player.trackTitle + "\n" + (player.trackArtist ?? "") : ""
    function load() {
        ready = false;

        if (!key) {
            return;
        }

        const wanted = key;
        const xhr = new XMLHttpRequest();

        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE) {
                return;
            }

            if (xhr.status !== 200 || wanted !== lyricsWidget.key) {
                return;
            }

            const found = JSON.parse(xhr.responseText).filter(r => r.syncedLyrics);

            if (!found.length) {
                return;
            }

            const length = lyricsWidget.player?.length ?? 0;

            found.sort((a, b) => Math.abs(a.duration - length) - Math.abs(b.duration - length));
            lyricsWidget.current = -1;
            lyricsWidget.lines = found[0].syncedLyrics.split("\n").map(line => {
                const m = line.match(/^\[(\d+):(\d+(?:\.\d+)?)\]\s*(.*)$/);

                return m ? {
                    time: Number(m[1]) * 60 + Number(m[2]),
                    text: m[3]
                } : null;
            }).filter(Boolean);
            lyricsWidget.ready = lyricsWidget.lines.length > 0;
        };

        xhr.open("GET", "https://lrclib.net/api/search?track_name=" + encodeURIComponent(player.trackTitle) + "&artist_name=" + encodeURIComponent((player.trackArtist ?? "").replace(/ - Topic$/, "")));
        xhr.send();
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
    onKeyChanged: load()
    Component.onCompleted: load()

    Behavior on opacity {
        NumberAnimation {
            duration: 400
        }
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
        preferredHighlightBegin: (currentItem?.height ?? 0) + spacing
        preferredHighlightEnd: preferredHighlightBegin + (currentItem?.height ?? 0)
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
