pragma ComponentBehavior: Bound

import Quickshell

ShellRoot {
    id: root

    LazyLoader {
        active: lockScreen.ready

        Bar {
            id: mainBar
            screen: Quickshell.screens[0]
        }
    }

    LazyLoader {
        active: lockScreen.ready

        NotificationHandler {
            id: notification
            barColor: "#ffffff"
            shadowSize: 6
        }
    }

    LazyLoader {
        active: lockScreen.ready

        WallpaperPicker {
            id: wallpaperPicker
            barColor: "#ffffff"
            shadowSize: 6
        }
    }

    LockScreen {
        id: lockScreen
        barColor: "#ffffff"
        mprisRef: Mpris
        shadowSize: 6
    }
}
