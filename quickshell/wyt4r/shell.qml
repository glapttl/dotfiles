//@ pragma Env QT_LOGGING_RULES=qt.multimedia.*=false;quickshell.service.pam*=false
pragma ComponentBehavior: Bound

import Quickshell
import QtQuick

ShellRoot {
    id: root
    readonly property Bar bar: barLoader.item as Bar

    WallpaperOverlay {
        id: wallpaperOverlay
    }

    ScreenshotSelector {}

    LazyLoader {
        id: barLoader
        active: lockScreen.ready

        Bar {
            id: mainBar
            screen: Quickshell.screens[0]
        }
    }

    LazyLoader {
        id: notificationLoader
        active: lockScreen.ready

        NotificationHandler {
            id: notificationHandler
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
            onApplied: path => {
                wallpaperOverlay.path = path;
                wallpaperOverlay.resume();
            }
        }
    }

    LazyLoader {
        active: lockScreen.ready

        AppLauncher {
            id: appLauncher
            barColor: "#ffffff"
            shadowSize: 6
        }
    }

    LazyLoader {
        active: lockScreen.ready

        ControlPanel {
            id: controlPanel
            barColor: "#ffffff"
            shadowSize: 6
            notifications: notificationLoader.item
        }
    }

    WindowReveal {
        id: windowReveal
        onFinished: {
            wallpaperOverlay.resume();

            if (root.bar) {
                root.bar.revealing = false;
            }

            Quickshell.execDetached(["notify-send", "Session Unlocked", "Successfully logged in as " + Quickshell.env("USER")]);
        }
    }

    LockScreen {
        id: lockScreen
        barColor: "#ffffff"
        mprisRef: Mpris
        shadowSize: 6
    }

    Connections {
        target: lockScreen
        function onPrepareReveal(shot, frame) {
            wallpaperOverlay.paused = true;
            wallpaperOverlay.seekTo(frame);
            windowReveal.prepare(shot);
        }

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

            windowReveal.reveal();
        }
    }
}
