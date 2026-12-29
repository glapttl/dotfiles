import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: cover
    property bool filled: false
    signal finished

    function start(frame) {
        wall.reload();
        filled = true;
        effect.fill = 1;
        effect.reveal = 0;
        picture.currentFrame = frame;
        visible = true;
        anim.restart();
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

    FileView {
        id: wall
        path: Quickshell.env("HOME") + "/.cache/wallpaper"
        blockLoading: true
    }

    AnimatedImage {
        id: picture
        anchors.fill: parent
        source: "file://" + wall.text().trim()
        fillMode: Image.PreserveAspectCrop
        paused: true
        cache: false
        sourceSize.height: picture.height
        sourceSize.width: picture.width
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

        PauseAnimation {
            duration: 200
        }

        NumberAnimation {
            target: effect
            property: "reveal"
            to: 1
            duration: 900
        }

        ScriptAction {
            script: {
                cover.visible = false;
                cover.finished();
            }
        }
    }
}
