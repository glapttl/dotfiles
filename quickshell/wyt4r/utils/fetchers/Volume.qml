pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: volume
    property PwNode sink: Pipewire.defaultAudioSink
    property real level: sink?.audio?.volume ?? 0
    property bool muted: sink?.audio?.muted ?? false

    function toggleMute() {
        if (volume?.sink?.audio) {
            volume.sink.audio.muted = !volume.sink.audio.muted;
        }
    }

    function changeVolume(delta) {
        if (volume?.sink?.audio) {
            volume.sink.audio.muted = false;
            volume.sink.audio.volume = Math.max(0, Math.min(1, volume.sink.audio.volume + delta));
        }
    }

    PwObjectTracker {
        objects: volume.sink ? [volume.sink] : []
    }
}
