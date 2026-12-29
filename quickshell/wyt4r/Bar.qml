pragma ComponentBehavior: Bound

import Quickshell
import Quickshell.Wayland
import QtQuick
import Niri

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    id: bar
    property real shadowSize: 6
    property color barColor: "#ffffff"
    property bool revealing: false
    property bool overview: niri.overview.isOpen
    function hideContent() {
        slideIn.stop();
        slide.y = -50;
    }
    function showContent() {
        slideIn.restart();
    }

    WlrLayershell.layer: revealing ? WlrLayer.Overlay : WlrLayer.Top
    anchors.top: true
    // qmllint disable unresolved-type missing-property
    margins.top: 14
    // qmllint enable unresolved-type missing-property
    implicitHeight: 32 + shadowSize
    implicitWidth: 1350 + shadowSize
    color: "transparent"
    onOverviewChanged: {
        if (overview) {
            slideIn.stop();
            slideOut.restart();
        } else {
            slideOut.stop();
            slideIn.restart();
        }
    }
    mask: Region {
        Region {
            x: clockWidget.x
            y: clockWidget.y
            width: clockWidget.width
            height: clockWidget.height
        }

        Region {
            x: workspacesWidget.x
            y: workspacesWidget.y
            width: workspacesWidget.width
            height: workspacesWidget.height
        }

        Region {
            x: cavaWidget.x
            y: cavaWidget.y
            width: cavaWidget.width
            height: cavaWidget.height
        }

        Region {
            x: systemWidget.x
            y: systemWidget.y
            width: systemWidget.width
            height: systemWidget.height
        }

        Region {
            x: powerWidget.x
            y: powerWidget.y
            width: powerWidget.width
            height: powerWidget.height
        }
    }

    Niri {
        id: niri

        Component.onCompleted: {
            connect();
        }

        onConnected: console.log("Successfully connected to niri")
        onErrorOccurred: function (error) {
            console.error("Error occured when connecting to niri: ", error);
        }
    }

    SystemClock {
        id: clockSource
        precision: SystemClock.Minutes
    }

    Item {
        id: content
        width: parent.width
        height: parent.height
        transform: Translate {
            id: slide
        }

        NumberAnimation {
            id: slideIn
            target: slide
            property: "y"
            from: -50
            to: 0
            duration: 500
            easing.type: Easing.OutCubic
            running: true
        }

        NumberAnimation {
            id: slideOut
            target: slide
            property: "y"
            to: -50
            duration: 500
            easing.type: Easing.InCubic
        }

        ClockWidget {
            id: clockWidget
            barColor: bar.barColor
            shadowSize: bar.shadowSize
            clockRef: clockSource

            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 10
        }

        WorkspacesWidget {
            id: workspacesWidget
            barColor: bar.barColor
            shadowSize: bar.shadowSize
            niriRef: niri

            anchors.left: clockWidget.right
            anchors.verticalCenter: clockWidget.verticalCenter
            anchors.leftMargin: 6
        }

        CavaWidget {
            id: cavaWidget
            barColor: bar.barColor
            shadowSize: bar.shadowSize
            cavaRef: Cava

            anchors.right: systemWidget.left
            anchors.verticalCenter: workspacesWidget.verticalCenter
            anchors.rightMargin: 6
        }

        SystemWidget {
            id: systemWidget
            barColor: bar.barColor
            shadowSize: bar.shadowSize
            volumeRef: Volume
            batteryRef: Power
            brightnessRef: Brightness
            networkRef: Network

            anchors.right: powerWidget.left
            anchors.verticalCenter: powerWidget.verticalCenter
            anchors.rightMargin: 6
        }

        PowerWidget {
            id: powerWidget
            barColor: bar.barColor
            shadowSize: bar.shadowSize

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 10
        }
    }
}
