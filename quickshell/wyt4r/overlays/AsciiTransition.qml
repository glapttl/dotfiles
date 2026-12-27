import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: fx
    property string file

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
    mask: Region {}
    color: "transparent"
    visible: false

    function start(path) {
        if (visible) {
            return;
        }

        file = path;
        effect.fill = 0;
        effect.reveal = 0;
        visible = true;
        fillAnim.start();
    }

    AnimatedImage {
        id: anim
        anchors.fill: parent
        source: fx.file ? "file://" + fx.file : ""
        fillMode: Image.PreserveAspectCrop
        playing: fx.visible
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
        hideSource: true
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

    NumberAnimation {
        id: fillAnim
        target: effect
        property: "fill"
        to: 1
        duration: 2350
        onFinished: {
            setter.command = ["awww", "img", fx.file, "--transition-type", "none"];
            setter.running = true;
        }
    }

    Process {
        id: setter
        onExited: revealAnim.start()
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
                fx.visible = false;

                const name = fx.file.split("/").pop();
                const folder = name.startsWith("asc-") ? "ascii/" : "normal/";

                Quickshell.execDetached(["notify-send", "[WP] Wallpaper Picker", "Wallpaper changed to " + folder + name]);
            }
        }
    }
}
