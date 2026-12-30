import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io

Item {
    id: lockScreenOverlay
    readonly property string file: wallpaper.text().trim() || Quickshell.env("HOME") + "/Pictures/Wallpapers/ascii/asc-girl.png"
    readonly property bool isVideo: file.toLowerCase().endsWith(".mp4")
    readonly property int frame: clip.position
    property alias underlay: underlayItem.data
    property int failures: 0
    property bool filled: false
    property bool done: false
    property bool leaving: false
    property bool greeting: false
    signal prepare(var shot, int frame)
    signal leave(string file, int frame)
    function seekTo(value) {
        if (isVideo) {
            clip.seek(value);
        }
    }

    onFailuresChanged: {
        if (failures > 0) {
            tearing.restart();
        }
    }
    onLeavingChanged: {
        if (!leaving) {
            return;
        }

        intro.stop();
        done = false;
        effect.visible = true;
        effect.reveal = true;
        effect.fill = true;

        if (isVideo) {
            clip.pause();
        }

        const last = frame;

        media.grabToImage(result => lockScreenOverlay.prepare(result, last));
        outro.start();
    }

    FileView {
        id: wallpaper
        path: Quickshell.env("HOME") + "/.cache/wallpaper"
        blockLoading: true
    }

    Item {
        id: media
        anchors.fill: parent

        Image {
            id: picture
            anchors.fill: parent
            visible: !lockScreenOverlay.isVideo
            source: lockScreenOverlay.isVideo ? "" : "file://" + lockScreenOverlay.file
            fillMode: Image.PreserveAspectCrop
            cache: false
        }

        Video {
            id: clip
            anchors.fill: parent
            visible: lockScreenOverlay.isVideo
            source: lockScreenOverlay.isVideo ? "file://" + lockScreenOverlay.file : ""
            fillMode: VideoOutput.PreserveAspectCrop
            loops: MediaPlayer.Infinite
            muted: true
            autoPlay: true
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
        hideSource: !lockScreenOverlay.filled
    }

    Item {
        id: underlayItem
        anchors.fill: parent
    }

    ShaderEffect {
        id: effect
        property var source: frames
        property var glyphs: glyphSource
        property real glitch: 0
        property real fill: 0
        property real reveal: 0
        property size grid: Qt.size(width / 10, height / 16)

        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("../shaders/ascii.frag.qsb")
    }

    SequentialAnimation {
        id: tearing

        ScriptAction {
            script: {
                effect.reveal = 0;
                effect.visible = true;
            }
        }

        NumberAnimation {
            target: effect
            property: "glitch"
            from: 1
            to: 0
            duration: 350
        }

        ScriptAction {
            script: {
                effect.reveal = 1;
                effect.visible = false;
            }
        }
    }

    SequentialAnimation {
        id: outro

        ScriptAction {
            script: lockScreenOverlay.greeting = true
        }

        NumberAnimation {
            target: effect
            property: "reveal"
            to: 0
            duration: 900
        }

        PauseAnimation {
            duration: 1500
        }

        ScriptAction {
            script: lockScreenOverlay.greeting = false
        }

        PauseAnimation {
            duration: 500
        }

        ScriptAction {
            script: lockScreenOverlay.leave(lockScreenOverlay.file, lockScreenOverlay.frame)
        }
    }

    SequentialAnimation {
        id: intro
        running: true

        NumberAnimation {
            target: effect
            property: "fill"
            to: 1
            duration: 2350
        }

        ScriptAction {
            script: lockScreenOverlay.filled = true
        }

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
                lockScreenOverlay.done = true;
                effect.visible = false;
            }
        }
    }
}
