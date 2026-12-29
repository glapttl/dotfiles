pragma Singleton

import Quickshell
import QtQuick

Singleton {
    id: iconsProvider

    function getBatteryIcon(batteryRef) {
        if (!batteryRef.battery.ready) {
            return "";
        }

        let battery = Math.round(batteryRef.battery.percentage * 100);

        if (batteryRef.isCharging) {
            return "\u26a1\ufe0e";
        } else if (battery > 50) {
            return "\u2614\ufe0e";
        } else {
            return "\u26c8\ufe0e";
        }
    }

    function getVolumeIcon(volumeRef) {
        let volume = Math.round(volumeRef.level * 100);

        if (volume > 60) {
            return "\u266B";
        } else if (volume > 30) {
            return "\u266A";
        } else {
            return "\u2669";
        }
    }

    function getBrightnessIcon(brightnessRef) {
        let brightness = brightnessRef.level;

        if (brightness > 60) {
            return "\u2600";
        } else if (brightness > 30) {
            return "\u2601";
        } else {
            return "\u26c8\ufe0e";
        }
    }
}
