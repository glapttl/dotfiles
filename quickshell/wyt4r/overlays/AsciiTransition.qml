import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: asciiTransition
    property bool redraw: false
    property string file

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    mask: Region {}
    color: "transparent"
    visible: false

    function start(path, draw = false) {
        if (visible) {
            return;
        }

        redraw = draw;
        file = path;
        effect.fill = 0;
        effect.reveal = 0;
        visible = true;
        fillAnim.start();
    }

    Process {
        running: true
        command: ["sh", "-c", "m=\"$XDG_RUNTIME_DIR/wallpaper-shown.${NIRI_SOCKET##*/}\"; [ -e \"$m\" ] && exit; rm -f \"$XDG_RUNTIME_DIR\"/wallpaper-shown*; touch \"$m\"; cat \"$HOME/.cache/wallpaper\" 2>/dev/null || echo \"$HOME/Pictures/Wallpapers/ascii/asc-girl.png\""]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim()) {
                    Quickshell.execDetached(["sh", "-c", "until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img \"$1\" --transition-type none", "sh", text.trim()]);
                }
            }
        }
    }

    AnimatedImage {
        id: anim
        anchors.fill: parent
        source: asciiTransition.file ? "file://" + asciiTransition.file : ""
        fillMode: Image.PreserveAspectCrop
        playing: asciiTransition.visible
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
        property real glitch: 0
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
            setter.command = ["sh", "-c", "until awww query >/dev/null 2>&1; do sleep 0.1; done; awww img \"$1\" --transition-type none", "sh", asciiTransition.file];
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
                asciiTransition.visible = false;

                const name = asciiTransition.file.split("/").pop();
                const folder = name.startsWith("asc-") ? "ascii/" : "normal/";
                const animated = name.endsWith(".gif") ? "[animated]" : "";

                !redraw && Quickshell.execDetached(["notify-send", "Wallpaper Picker " + animated, "Changed to " + folder + name]);
            }
        }
    }
}
