import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: lockScreenOverlay
    readonly property string file: wallpaper.text().trim() || Quickshell.env("HOME") + "/Pictures/Wallpapers/ascii/asc-girl.png"
    readonly property bool bright: {
        const list = quantizer.colors;

        if (!list || list.length === 0) {
            return false;
        }

        let totalLuminance = 0;

        for (let i = 0; i < list.length; i++) {
            const c = list[i];

            totalLuminance += (0.2126 * c.r) + (0.7152 * c.g) + (0.0722 * c.b);
        }

        return (totalLuminance / list.length) > 0.55;
    }
    property bool filled: false
    property bool done: false
    property bool leaving: false
    signal leave

    onLeavingChanged: {
        if (!leaving) {
            return;
        }

        intro.stop();
        done = false;
        effect.visible = true;
        effect.reveal = true;
        effect.fill = true;
        outro.start();
    }

    ColorQuantizer {
        id: quantizer
        source: "file://" + lockScreenOverlay.file
        depth: 2
        rescaleSize: 64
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

    ShaderEffect {
        id: effect
        property var source: frames
        property var glyphs: glyphSource
        property real fill: 0
        property real reveal: 0
        property size grid: Qt.size(width / 10, height / 16)

        anchors.fill: parent
        fragmentShader: Qt.resolvedUrl("../shaders/ascii.frag.qsb")
    }

    SequentialAnimation {
        id: outro

        NumberAnimation {
            target: effect
            property: "reveal"
            to: 0
            duration: 900
        }

        ScriptAction {
            script: lockScreenOverlay.filled = false
        }

        NumberAnimation {
            target: effect
            property: "fill"
            to: 0
            duration: 900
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
