import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: asciiTransition
    readonly property bool isVideo: file.toLowerCase().endsWith(".mp4")
    property bool redraw: false
    property bool running: false
    property bool started: false
    property string file
    signal covered(string path)
    function begin() {
        if (!running || started) {
            return;
        }

        started = true;
        fillAnim.start();
    }

    Timer {
        id: fallback
        interval: 800
        onTriggered: asciiTransition.begin()
    }

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {}
    color: "transparent"
    visible: true
    function start(path, draw = false) {
        if (running) {
            return;
        }

        redraw = draw;
        file = path;
        effect.fill = 0;
        effect.reveal = 0;
        started = false;
        running = true;

        if (isVideo) {
            clip.play();
            fallback.restart();
        } else {
            begin();
        }
    }

    Item {
        id: media
        anchors.fill: parent

        Image {
            anchors.fill: parent
            visible: !asciiTransition.isVideo
            source: asciiTransition.running && !asciiTransition.isVideo && asciiTransition.file ? "file://" + asciiTransition.file : ""
            fillMode: Image.PreserveAspectCrop
            cache: false
        }

        Video {
            id: clip
            anchors.fill: parent
            visible: asciiTransition.isVideo
            source: asciiTransition.running && asciiTransition.isVideo ? "file://" + asciiTransition.file : ""
            fillMode: VideoOutput.PreserveAspectCrop
            loops: MediaPlayer.Infinite
            muted: true
            autoPlay: true
            onPositionChanged: {
                if (position > 0) {
                    asciiTransition.begin();
                }
            }
        }
    }

    Row {
        id: atlas

        Repeater {
            model: 9
            delegate: Text {
                required property int index
                width: 10
                height: 16
                text: ".:-=+*#%@".charAt(index)
                color: "white"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    ShaderEffectSource {
        id: glyphSource
        sourceItem: atlas
        hideSource: true
    }

    ShaderEffectSource {
        id: frames
        sourceItem: media
        hideSource: true
    }

    Rectangle {
        anchors.fill: parent
        color: "black"
        visible: asciiTransition.started
        opacity: Math.min(1, effect.fill * 1.5) * (1 - effect.reveal)
    }

    ShaderEffect {
        id: effect
        property var source: frames
        property var glyphs: glyphSource
        property real fill: 0
        property real reveal: 0
        property real glitch: 0
        property size grid: Qt.size(width / 10, height / 16)

        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("../shaders/ascii.frag.qsb")
        visible: asciiTransition.started
    }

    NumberAnimation {
        id: fillAnim
        target: effect
        property: "fill"
        to: 1
        duration: 2350
        onFinished: {
            asciiTransition.covered(asciiTransition.file);
            revealAnim.start();
        }
    }

    SequentialAnimation {
        id: revealAnim

        PauseAnimation {
            duration: 300
        }

        NumberAnimation {
            target: effect
            property: "reveal"
            to: 1
            duration: 2350
        }

        ScriptAction {
            script: {
                asciiTransition.started = false;
                asciiTransition.running = false;

                const name = asciiTransition.file.split("/").pop();
                const folder = name.startsWith("asc-") ? "ascii/" : "normal/";
                const animated = name.endsWith(".mp4") ? "[animated]" : "";

                !redraw && Quickshell.execDetached(["notify-send", "Wallpaper Picker " + animated, "Changed to " + folder + name]);
            }
        }
    }
}
