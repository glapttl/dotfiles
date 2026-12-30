import QtQuick
import QtMultimedia
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: desktop
    property string path: saved.text().trim() || Quickshell.env("HOME") + "/Pictures/Wallpapers/ascii/asc-girl.png"
    readonly property bool isVideo: path.toLowerCase().endsWith(".mp4")
    readonly property int frame: clip.position
    property bool paused: false

    function seekTo(value) {
        if (isVideo) {
            clip.seek(value);
        }
    }

    function resume() {
        paused = false;

        if (isVideo) {
            clip.play();
        }
    }

    anchors.top: true
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Background
    WlrLayershell.namespace: "wallpaper"
    onPausedChanged: {
        if (isVideo) {
            paused ? clip.pause() : clip.play();
        }
    }

    FileView {
        id: saved
        path: Quickshell.env("HOME") + "/.cache/wallpaper"
        blockLoading: true
    }

    Image {
        anchors.fill: parent
        visible: !desktop.isVideo
        source: !desktop.isVideo && desktop.path ? "file://" + desktop.path : ""
        fillMode: Image.PreserveAspectCrop
    }

    Video {
        id: clip
        anchors.fill: parent
        visible: desktop.isVideo
        source: desktop.isVideo ? "file://" + desktop.path : ""
        fillMode: VideoOutput.PreserveAspectCrop
        loops: MediaPlayer.Infinite
        muted: true
        autoPlay: true
    }
}
