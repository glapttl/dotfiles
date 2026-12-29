pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

ShellRoot {
    id: root
    readonly property Bar bar: barLoader.item as Bar

    LazyLoader {
        id: barLoader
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

    WindowReveal {
        id: windowReveal
        onFinished: {
            if (root.bar) {
                root.bar.revealing = false;
            }

            Quickshell.execDetached(["notify-send", "Session Unlocked", "Successfully logged in as " + Quickshell.env("USER")]);
        }
    }

    Connections {
        target: lockScreen
        function onLockStarted() {
            if (root.bar) {
                root.bar.hideContent();
            }
        }

        function onUnlocked(file, frame) {
            if (root.bar) {
                root.bar.revealing = true;
                root.bar.hideContent();
                root.bar.showContent();
            }

            windowReveal.start(file, frame);
        }
    }
}
