import QtQuick
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: cover
    property int pendingFrame: 0
    property bool filled: false
    property bool pendingStart: false
    property bool wallpaperPlaying: false
    signal finished
    function start(path, frame) {
        anim.stop();
        pendingFrame = frame;
        pendingStart = true;
        wallpaperPlaying = false;
        filled = true;
        effect.fill = 1;
        effect.reveal = 0;
        visible = true;
        picture.source = "";
        picture.source = "file://" + path;
    }

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Top
    mask: Region {}
    color: "transparent"
    visible: false

    AnimatedImage {
        id: picture
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        paused: !cover.wallpaperPlaying
        cache: false
        onStatusChanged: {
            if (status === Image.Ready && cover.pendingStart) {
                if (frameCount > 0) {
                    currentFrame = Math.max(0, Math.min(cover.pendingFrame, frameCount - 1));
                }

                cover.pendingStart = false;
                cover.wallpaperPlaying = true;
                anim.restart();
            }

            if (status === Image.Error) {
                console.warn("Failed to load transition wallpaper:", source);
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
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: ".:-=+*#%@".charAt(index)
                color: "white"
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 14
                font.bold: true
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
        sourceItem: picture
        hideSource: cover.filled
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
    }

    SequentialAnimation {
        id: anim

        NumberAnimation {
            target: effect
            property: "reveal"
            to: 1
            duration: 900
        }

        ScriptAction {
            script: {
                cover.wallpaperPlaying = false;
                cover.visible = false;
                cover.finished();
            }
        }
    }
}
