pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: iconsProvider

    function yOffset(glyph) {
        if (glyph === "\u26CF\ufe0e") {
            return -2;
        } else if (glyph === "\u2601\ufe0e" || glyph === "\u26c8\ufe0e") {
            return 1;
        } else if (glyph === "\u2604\ufe0e") {
            return -1;
        }

        return -1;
    }

    function getBatteryIcon(batteryRef) {
        if (!batteryRef.battery.ready) {
            return "";
        }

        let battery = Math.round(batteryRef.battery.percentage * 100);

        if (batteryRef.isCharging) {
            return "\u26a1\ufe0e";
        } else if (battery > 75) {
            return "\u2601\ufe0e";
        } else if (battery > 50) {
            return "\u2614\ufe0e";
        } else {
            return "\u26c8\ufe0e";
        }
    }

    function getVolumeIcon(volumeRef) {
        let volume = Math.round(volumeRef.level * 100);

        if (volume > 60) {
            return "\u266B\ufe0e";
        } else if (volume > 30) {
            return "\u266A\ufe0e";
        } else {
            return "\u2669\ufe0e";
        }
    }

    function getBrightnessIcon(brightnessRef) {
        let brightness = brightnessRef.level;

        if (brightness > 60) {
            return "\u2604\ufe0e";
        } else if (brightness > 30) {
            return "\u2601\ufe0e";
        } else {
            return "\u26c8\ufe0e";
        }
    }
}
