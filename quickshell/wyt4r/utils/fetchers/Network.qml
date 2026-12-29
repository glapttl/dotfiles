pragma Singleton

import Quickshell
import Quickshell.Networking
import QtQuick

Singleton {
    id: network
    readonly property var activeDevice: Networking.devices.values.find(device => device.connected)
    readonly property string icon: {
        if (Networking.backend !== NetworkBackendType.NetworkManager) {
            return "\u26c8\ufe0e";
        }

        if (!activeDevice) {
            return "\u26c8\ufe0e";
        }

        return activeDevice.type === DeviceType.Wifi ? "\u2601\ufe0e" : "\u2601\ufe0e";
    }
}
