pragma Singleton

import Quickshell
import Quickshell.Services.UPower

Singleton {
    id: power
    property var battery: UPower.displayDevice
    property var isCharging: !UPower.onBattery
}
