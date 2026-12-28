pragma ComponentBehavior: Bound

import Quickshell

ShellRoot {
    id: root

    Bar {
        id: mainBar
        screen: Quickshell.screens[0]
    }

    NotificationHandler {
        id: notification
        barColor: "#ffffff"
        shadowSize: 6
    }

    WallpaperPicker {
        id: wallpaperPicker
        barColor: "#ffffff"
        shadowSize: 6
    }

    LockScreen {
        barColor: "#ffffff"
        mprisRef: Mpris
    }
}
