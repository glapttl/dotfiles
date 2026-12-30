import QtQuick
import Quickshell
import Quickshell.Wayland

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: cover
    property bool filled: false
    property bool loaded: false
    property bool revealRequested: false
    property var shot
    signal finished
    signal revealStarted
    function prepare(result) {
        anim.stop();
        loaded = false;
        revealRequested = false;
        shot = result;
        filled = true;
        effect.fill = 1;
        effect.reveal = 0;
        visible = true;
        picture.source = result.url;
    }

    function reveal() {
        revealRequested = true;
        maybeStart();
    }

    function maybeStart() {
        if (!revealRequested || !loaded) {
            return;
        }

        revealRequested = false;
        revealStarted();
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

    Image {
        id: picture
        anchors.fill: parent
        onStatusChanged: {
            if (status !== Image.Ready && status !== Image.Error)
                return;
            cover.loaded = true;
            cover.maybeStart();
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
