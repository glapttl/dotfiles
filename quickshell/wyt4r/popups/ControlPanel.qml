pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Networking
import "../components"
import "../utils/fetchers"

Scope {
    id: controlPanel
    readonly property bool wifiOn: wifiSettle.running ? wifiTarget : Networking.wifiEnabled
    readonly property bool recording: recorder.running
    property real shadowSize
    property color barColor
    property var notifications
    property var weeks: []
    property string total: "calculating..."
    property string recordFile: ""
    property bool wifiTarget: false
    component Box: Item {
        id: box
        default property alias content: face.data
        property real shadow
        property real push: 0
        property color fill: "#ffffff"

        BarShadow {
            shadowOffsetX: Math.max(0, box.shadow - box.push)
            shadowOffsetY: Math.max(0, box.shadow - box.push)
            width: face.width
            height: face.height
            barColor: box.fill
            border.width: 2
            border.color: "#000000"

            Behavior on shadowOffsetX {
                NumberAnimation {
                    duration: 80
                    easing.type: Easing.OutQuad
                }
            }

            Behavior on shadowOffsetY {
                NumberAnimation {
                    duration: 80
                    easing.type: Easing.OutQuad
                }
            }
        }

        Rectangle {
            id: face
            x: box.push
            y: box.push
            width: box.width - box.shadow
            height: box.height - box.shadow
            color: box.fill
            border.width: 2
            border.color: "#000000"

            Behavior on x {
                NumberAnimation {
                    duration: 80
                    easing.type: Easing.OutQuad
                }
            }

            Behavior on y {
                NumberAnimation {
                    duration: 80
                    easing.type: Easing.OutQuad
                }
            }
        }
    }
    component Label: TextOutline {
        property bool inverted: false
        property int fontSize

        color: "#ffffff"
        font.family: "Monocraft"
        font.pixelSize: fontSize > 0 ? fontSize : 12
        font.letterSpacing: 1.2
    }
    component Toggle: Box {
        id: toggle
        property string label
        property bool active: false
        signal clicked

        height: 36 + shadow
        fill: toggle.active || area.containsMouse ? "#000000" : "#ffffff"
        push: area.pressed || toggle.active ? 2 : 0

        Behavior on fill {
            ColorAnimation {
                duration: 100
            }
        }

        Timer {
            id: hold
            interval: 60
        }

        Item {
            width: toggle.width - toggle.shadow
            height: 36

            Label {
                anchors.centerIn: parent
                text: toggle.label
                inverted: toggle.active
            }

            MouseArea {
                id: area
                hoverEnabled: true
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: toggle.clicked()
            }
        }
    }
    component GlitchLabel: Label {
        id: glitch
        readonly property string value: values[index].name ?? values[index] ?? ""
        readonly property int size: values[index].size ?? 12
        property var values: []
        property bool running: false
        property int index: 0
        property int frames: 0
        property real jitter: 0

        text: value
        fontSize: size
        onValueChanged: text = value
        transform: Translate {
            x: glitch.jitter
        }

        Timer {
            interval: glitch.frames > 0 ? 50 : 2000
            running: glitch.running
            repeat: true
            onTriggered: {
                if (glitch.frames === 0) {
                    glitch.frames = 6;
                    return;
                }

                glitch.frames--;

                if (glitch.frames === 0) {
                    glitch.index = (glitch.index + 1) % glitch.values.length;
                    glitch.text = glitch.value;
                    glitch.jitter = 0;
                    return;
                }

                const noise = "#$%&@!?<>/\\=+*";

                glitch.text = glitch.value.split("").map(c => Math.random() < 0.25 ? noise[Math.floor(Math.random() * noise.length)] : c).join("");
                glitch.jitter = Math.random() * 6 - 3;
            }
        }
    }
    component Button: Box {
        id: bar
        property string label
        property real value: 0
        signal moved(real v)

        height: 36 + shadow

        Item {
            width: bar.width - bar.shadow
            height: 36

            Rectangle {
                x: 4
                y: 4
                width: (parent.width - 8) * Math.min(1, bar.value)
                height: parent.height - 8
                color: "#000000"
            }

            Label {
                x: 10
                anchors.verticalCenter: parent.verticalCenter
                text: bar.label === "Muted" ? "Volume Muted" : bar.label + " " + Math.round(bar.value * 100) + "%"
            }

            MouseArea {
                function set(mx) {
                    bar.moved(Math.max(0, Math.min(1, mx / width)));
                }

                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => set(mouse.x)
                onPositionChanged: mouse => set(mouse.x)
            }
        }
    }

    Process {
        id: recorder
        command: ["sh", "-c", "mkdir -p \"$HOME/Videos\" && exec wf-recorder -c libx264 -x yuv420p " + "-F \"scale=in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p\" " + "-p color_range=tv -p colorspace=bt709 -p color_primaries=bt709 -p color_trc=bt709 " + "-p crf=18 --audio=\"$(pactl get-default-sink).monitor\" -f \"$1\"", "sh", controlPanel.recordFile]
        onStarted: Quickshell.execDetached(["notify-send", "Screen Recorder", "Recording started"])
        onExited: code => Quickshell.execDetached(["notify-send", "Screen Recorder", code === 0 ? "Recording saved as " + controlPanel.recordFile : "Failed to record"])
    }

    IpcHandler {
        target: "control"

        function toggle(): void {
            popup.open = !popup.open;
        }
    }

    Process {
        id: github
        command: ["gh", "api", "graphql", "-f", "query={viewer{contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{contributionLevel}}}}}}"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (!text.trim()) {
                    return;
                }

                const calendar = JSON.parse(text).data?.viewer.contributionsCollection.contributionCalendar;

                if (calendar) {
                    controlPanel.total = calendar.totalContributions;
                    controlPanel.weeks = calendar.weeks.slice(-26);
                }
            }
        }
    }

    Timer {
        id: wifiSettle
        interval: 1500
    }

    // qmllint disable uncreatable-type
    PanelWindow {
        // qmllint enable uncreatable-type
        id: popup
        property bool open: false
        property string armed: ""

        anchors.bottom: true
        anchors.right: true
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        implicitWidth: 424 + 14
        implicitHeight: content.height + 14
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        visible: open || content.slide < 1
        mask: Region {
            item: content
        }
        onOpenChanged: {
            armed = "";

            if (open) {
                content.forceActiveFocus();
                github.running = true;
            }
        }

        Item {
            id: content
            property real slide: popup.open ? 0 : 1

            width: 424
            height: column.implicitHeight + 30 + controlPanel.shadowSize
            x: slide * popup.width
            y: 0
            Keys.onEscapePressed: popup.open = false

            HoverHandler {
                id: contentHover
            }

            Timer {
                id: closeTimer
                interval: 4000
                running: popup.open && !contentHover.hovered
                onTriggered: popup.open = false
            }

            Behavior on slide {
                NumberAnimation {
                    duration: 250
                    easing.type: Easing.OutCubic
                }
            }

            Box {
                id: background
                anchors.fill: parent
                shadow: controlPanel.shadowSize
            }

            Column {
                id: column
                x: 16
                y: 16
                width: content.width - controlPanel.shadowSize - 30
                spacing: 10

                Row {
                    id: header
                    spacing: 8

                    Box {
                        id: profile
                        readonly property var names: [
                            {
                                name: "Wetar",
                                size: 34
                            },
                            {
                                name: "ウェタル",
                                size: 28
                            },
                            {
                                name: "W3t4r",
                                size: 34
                            },
                            {
                                name: "Wutar",
                                size: 34
                              },
                              {
                                name: "Уэтар",
                                size: 34
                              }
                        ]
                        readonly property var traits: ["Unfotogenic", "Retarded", "JOAT", "Useless", "Dumbass", "Unwanted"]

                        width: profileImage.x + profileImage.width + 22 + 118 + shadow
                        height: 80 + shadow
                        shadow: controlPanel.shadowSize

                        Item {
                            id: profileContent
                            width: profileImage.width + profileText.width + 24 + profile.shadow
                            height: parent.height

                            Image {
                                id: profileImage
                                x: 8
                                y: 8
                                width: 64
                                height: 64
                                sourceSize: Qt.size(128, 128)
                                fillMode: Image.PreserveAspectCrop
                                source: Qt.resolvedUrl("../assets/profil.png")
                            }

                            Rectangle {
                                anchors.fill: profileImage
                                color: "transparent"
                                border.width: 2
                                border.color: "#000000"
                            }

                            Column {
                                id: profileText
                                anchors.left: profileImage.right
                                anchors.leftMargin: 12
                                anchors.verticalCenter: profileImage.verticalCenter
                                spacing: 8

                                TextMetrics {
                                    id: nameMetrics
                                    font.family: profileName.font.family
                                    font.pixelSize: 36
                                    text: profileName.text
                                }

                                GlitchLabel {
                                    id: profileName
                                    values: profile.names
                                    fontSizeMode: Text.HorizontalFit
                                    running: popup.open
                                }

                                GlitchLabel {
                                    values: profile.traits
                                    color: Qt.darker("#ffffff", 1.2)
                                    fontSizeMode: Text.HorizontalFit
                                    running: popup.open
                                }
                            }
                        }
                    }

                    Item {
                        id: logo
                        width: column.width - profile.width - header.spacing
                        height: 80

                        Image {
                            id: logoImage
                            anchors.fill: parent
                            fillMode: Image.PreserveAspectCrop
                            source: Qt.resolvedUrl("../assets/logo.png")
                            mipmap: true
                        }
                    }
                }

                Button {
                    width: column.width
                    shadow: controlPanel.shadowSize
                    label: Volume.muted ? "Muted" : "Volume"
                    value: Volume.level
                    onMoved: volume => Volume.changeVolume(volume - Volume.level)
                }

                Button {
                    width: column.width
                    shadow: controlPanel.shadowSize
                    label: "Brightness"
                    value: Brightness.level / 100
                    onMoved: brightness => Quickshell.execDetached(["brightnessctl", "set", Math.max(1, Math.round(brightness * 100)) + "%"])
                }

                Row {
                    spacing: 10

                    Repeater {
                        model: ["Wi-Fi", "Record", "Mute"]
                        delegate: Toggle {
                            required property string modelData

                            width: (column.width - 20) / 3
                            shadow: controlPanel.shadowSize
                            label: modelData
                            active: modelData === "Wi-Fi" ? controlPanel.wifiOn : modelData === "Record" ? controlPanel.recording : modelData === "Mute" && Volume.muted
                            onClicked: {
                                if (modelData === "Wi-Fi") {
                                    controlPanel.wifiTarget = !controlPanel.wifiOn;
                                    wifiSettle.restart();
                                    Networking.wifiEnabled = controlPanel.wifiTarget;
                                } else if (modelData === "Record") {
                                    if (recorder.running) {
                                        recorder.signal(2);
                                    } else {
                                        controlPanel.recordFile = Quickshell.env("HOME") + "/Videos/recorded-" + Qt.formatDateTime(new Date(), "yyyy-MM-dd_hh-mm-ss") + ".mp4";
                                        recorder.running = true;
                                    }
                                } else {
                                    Volume.toggleMute();
                                }
                            }
                        }
                    }
                }

                Box {
                    width: column.width
                    height: 134 + shadow
                    shadow: controlPanel.shadowSize

                    Label {
                        x: 10
                        y: 8
                        text: "GitHub: " + controlPanel.total
                    }

                    Row {
                        x: 10
                        y: 28
                        spacing: 2

                        Repeater {
                            model: controlPanel.weeks
                            delegate: Column {
                                id: week
                                required property var modelData
                                spacing: 2

                                Repeater {
                                    model: week.modelData.contributionDays
                                    delegate: Rectangle {
                                        required property var modelData

                                        width: 12
                                        height: 12
                                        color: ({
                                                NONE: "#ffffff",
                                                FIRST_QUARTILE: "#bbbbbb",
                                                SECOND_QUARTILE: "#888888",
                                                THIRD_QUARTILE: "#555555",
                                                FOURTH_QUARTILE: "#000000"
                                            })[modelData.contributionLevel]
                                        border.width: 2
                                        border.color: "#000000"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
