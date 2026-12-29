import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: lockScreenOverlay
    readonly property string file: wallpaper.text().trim() || Quickshell.env("HOME") + "/Pictures/Wallpapers/ascii/asc-girl.png"
    property alias frame: anim.currentFrame
    property alias underlay: underlayItem.data
    property int failures: 0
    property bool filled: false
    property bool done: false
    property bool leaving: false
    property bool greeting: false
    signal leave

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
        anim.grabToImage(result => result.saveToFile(Quickshell.env("XDG_RUNTIME_DIR") + "/qs-lock-frame.png"));
        outro.start();
    }

    FileView {
        id: wallpaper
        path: Quickshell.env("HOME") + "/.cache/wallpaper"
        blockLoading: true
    }

    AnimatedImage {
        id: anim
        anchors.fill: parent
        source: "file://" + lockScreenOverlay.file
        fillMode: Image.PreserveAspectCrop
        paused: lockScreenOverlay.leaving
        sourceSize.height: anim.height
        sourceSize.width: anim.width
        cache: false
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
        sourceItem: anim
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
            script: lockScreenOverlay.leave()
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
