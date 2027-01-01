pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import "../components"
import "../widgets"
import "../utils/fetchers"

Scope {
    id: lockScreen
    property var mprisRef
    property color barColor
    property real shadowSize
    property bool unlocking: false
    property bool ready: false
    property bool messagesGone: true
    property string password: ""
    property string message: ""
    property int failures: 0
    signal prepareReveal(var shot, int frame)
    function lock() {
        if (session.locked) {
            return;
        }

        lockScreen.unlocking = false;
        lockScreen.failures = 0;
        lockScreen.messagesGone = true;
        lockScreen.password = "";
        lockScreen.message = "";
        session.locked = true;
        lockScreen.lockStarted();
    }
    signal lockStarted
    signal unlocked(string file, int frame)

    IdleMonitor {
        timeout: 60 * 5
        respectInhibitors: true
        onIsIdleChanged: {
            if (isIdle) {
                lockScreen.lock();
            }
        }
    }

    IpcHandler {
        target: "lock"

        function start(): void {
            lockScreen.lock();
        }
    }

    Timer {
        id: unlockDelay
        interval: 150
        onTriggered: session.locked = false
    }

    Process {
        running: true
        command: ["sh", "-c", "m=\"$XDG_RUNTIME_DIR/lock-shown.${NIRI_SOCKET##*/}\"; [ -e \"$m\" ] && exit; touch \"$m\"; echo lock"]
        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim()) {
                    lockScreen.lock();
                } else {
                    lockScreen.ready = true;
                }
            }
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    PamContext {
        id: pam
        onPamMessage: {
            if (responseRequired) {
                respond(lockScreen.password);
            }
        }
        onCompleted: result => {
            lockScreen.password = "";

            const success = result === PamResult.Success;

            if (success) {
                lockScreen.unlocking = true;
                lockScreen.message = "Signing in";
            } else {
                lockScreen.failures++;
                lockScreen.message = "Try again";
            }
        }
    }

    WlSessionLock {
        id: session

        WlSessionLockSurface {
            color: "#000000"

            Item {
                anchors.fill: parent

                HoverHandler {
                    id: overlayHover
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    enabled: !(lyricsWidget.visible && lyricsWidget.hovered)
                    onWheel: event => {
                        const next = lockScreenOverlay.zoom + event.angleDelta.y / 1200;

                        lockScreenOverlay.zoom = Math.max(1, Math.min(next, 3));
                    }
                }

                LockScreenOverlay {
                    id: lockScreenOverlay
                    property real zoom: 1

                    Behavior on zoom {
                        NumberAnimation {
                            duration: 250
                            easing.type: Easing.OutCubic
                        }
                    }

                    anchors.fill: parent
                    leaving: lockScreen.unlocking
                    onPrepare: (shot, frame) => lockScreen.prepareReveal(shot, frame)
                    onLeavingChanged: {
                        if (leaving) {
                            zoom = 1;
                        }
                    }
                    onLeave: (file, frame) => {
                        unlockDelay.restart();
                        lockScreen.ready = true;
                        lockScreen.unlocked(file, frame);
                    }
                    failures: lockScreen.failures
                    transform: Scale {
                        origin.x: overlayHover.point.position.x
                        origin.y: overlayHover.point.position.y
                        xScale: lockScreenOverlay.zoom
                        yScale: lockScreenOverlay.zoom
                    }
                    underlay: Item {
                        anchors.fill: parent

                        Column {
                            x: clockContainer.x + clockContainer.padding
                            y: clockContainer.y + clockContainer.height + 10
                            spacing: 6

                            Repeater {
                                id: systemMessages
                                model: 5
                                delegate: Item {
                                    id: messagesContainer
                                    required property int index
                                    property real slide: -500

                                    width: messages.implicitWidth
                                    height: messages.implicitHeight
                                    transform: Translate {
                                        x: messagesContainer.slide
                                    }
                                    states: State {
                                        name: "shown"
                                        when: lockScreenOverlay.done

                                        PropertyChanges {
                                            messagesContainer.slide: 0
                                        }
                                    }
                                    transitions: [
                                        Transition {
                                            to: "shown"

                                            SequentialAnimation {
                                                PauseAnimation {
                                                    duration: messagesContainer.index * 100
                                                }

                                                NumberAnimation {
                                                    property: "slide"
                                                    duration: 500
                                                    easing.type: Easing.OutCubic
                                                }
                                            }
                                        },
                                        Transition {
                                            from: "shown"

                                            SequentialAnimation {
                                                PauseAnimation {
                                                    duration: (4 - messagesContainer.index) * 100
                                                }

                                                NumberAnimation {
                                                    property: "slide"
                                                    duration: 500
                                                    easing.type: Easing.InCubic
                                                }
                                            }
                                        }
                                    ]
                                    onSlideChanged: {
                                        if (index === 0) {
                                            lockScreen.messagesGone = slide <= -300;
                                        }
                                    }

                                    SystemMessages {
                                        id: messages
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: visualizerContainer
                            width: songContainer.width
                            height: visualizer.height
                            anchors.bottom: songContainer.top
                            anchors.left: songContainer.left
                            anchors.bottomMargin: 20
                            visible: songContainer.width > 0
                            color: "transparent"
                            transform: Translate {
                                x: lockScreenOverlay.done ? 0 : -(songContainer.width + 60)

                                Behavior on x {
                                    NumberAnimation {
                                        duration: 500
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            Row {
                                id: visualizer
                                readonly property int count: Math.max(2, Math.floor((parent.width + spacing) / (barWidth + spacing)))
                                property int maxValue: 100
                                property int barWidth: 20

                                height: 48
                                spacing: 4

                                Repeater {
                                    model: visualizer.count
                                    delegate: Rectangle {
                                        id: visualizerBar
                                        required property int index
                                        readonly property real pos: index * (Cava.barCount - 1) / (visualizer.count - 1)
                                        readonly property real low: Cava.bars[Math.floor(pos)] ?? 0
                                        readonly property real high: Cava.bars[Math.ceil(pos)] ?? 0
                                        readonly property real value: low + (high - low) * (pos % 1)

                                        width: visualizer.barWidth
                                        height: Math.max(10, visualizer.height * Math.min(1, value / visualizer.maxValue))
                                        anchors.bottom: parent.bottom
                                        color: "#ffffff"
                                        border.width: 2
                                        border.color: "#000000"
                                        opacity: lockScreenOverlay.done ? 1 : 0

                                        Behavior on opacity {
                                            SequentialAnimation {
                                                PauseAnimation {
                                                    duration: visualizerBar.index * 40
                                                }

                                                NumberAnimation {
                                                    duration: 200
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: songContainer
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.bottomMargin: 30
                            anchors.leftMargin: clockContainer.x + clockContainer.padding
                            width: (songArtContainer.visible ? songArtContainer.width + 16 : 0) + (metadata.visible ? metadata.width + 8 : 0)
                            height: Math.max(songArtContainer.visible ? songArtContainer.height : 0, metadata.visible ? metadata.height : 0)
                            color: "transparent"
                            transform: Translate {
                                y: lockScreenOverlay.done ? 0 : (songArtContainer.height + 30)

                                Behavior on y {
                                    NumberAnimation {
                                        duration: 500
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            Rectangle {
                                id: songArtContainer
                                property var colorsCache: ({})
                                property url quantizerSource: ""

                                width: 150
                                height: 150
                                color: "transparent"

                                ColorQuantizer {
                                    id: quantizer
                                    source: songArtContainer.quantizerSource
                                    depth: 0
                                    rescaleSize: 64
                                    onColorsChanged: {
                                        if (colors.length > 0 && songArt.source !== "") {
                                            const next = Object.assign({}, songArtContainer.colorsCache);

                                            next[songArt.source] = colors[0];
                                            songArtContainer.colorsCache = next;
                                        }
                                    }
                                }

                                BarShadow {
                                    id: songArtShadow
                                    visible: songArt.status === Image.Ready
                                    shadowOffsetX: songArt.x + 6
                                    shadowOffsetY: songArt.y + 6
                                    barColor: songArt.status !== Image.Ready ? "#ffffff" : quantizer.colors.length > 0 ? quantizer.colors[0] : (songArtContainer.colorsCache[songArt.source] ?? "transparent")
                                    shadowWidth: songArt.width
                                    shadowHeight: songArt.height
                                    border.width: 2
                                    border.color: "#000000"
                                }

                                Image {
                                    id: songArt
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectCrop
                                    anchors.rightMargin: 10
                                    sourceSize: Qt.size(260, 260)
                                    asynchronous: true
                                    cache: false
                                    source: lockScreen.mprisRef.activePlayer?.trackArtUrl || Qt.resolvedUrl("../assets/album.png")
                                    onStatusChanged: {
                                        if (status === Image.Ready && source !== "") {
                                            const link = source.toString();

                                            if (link.startsWith("file://")) {
                                                songArtContainer.quantizerSource = source;
                                            } else {
                                                const tmpPath = "/tmp/qs-cover-" + Qt.md5(link) + ".png";

                                                songArt.grabToImage(function (result) {
                                                    if (result.saveToFile(tmpPath)) {
                                                        songArtContainer.quantizerSource = "file://" + tmpPath;
                                                    }
                                                });
                                            }
                                        }
                                    }
                                }

                                Image {
                                    anchors.fill: songArt
                                    source: Qt.resolvedUrl("../assets/album.png")
                                    fillMode: Image.PreserveAspectCrop
                                    clip: true
                                    visible: songArt.status !== Image.Ready
                                }

                                Rectangle {
                                    anchors.fill: songArt
                                    visible: songArt.status === Image.Ready
                                    color: "transparent"
                                    border.width: 2
                                    border.color: "#000000"
                                }
                            }

                            Column {
                                id: metadata
                                anchors.left: songArtContainer.visible ? songArtContainer.right : parent.left
                                anchors.leftMargin: songArtContainer.visible ? 10 : 0
                                anchors.verticalCenter: parent.verticalCenter
                                width: 320
                                spacing: 8

                                TextOutline {
                                    width: parent.width
                                    text: lockScreen.mprisRef.activePlayer?.trackTitle ?? "Not Playing"
                                    color: "#ffffff"
                                    font.pixelSize: 20
                                    font.family: "Monocraft"
                                    font.weight: 900
                                    elide: Text.ElideRight
                                    font.letterSpacing: 1.2
                                }

                                TextOutline {
                                    width: parent.width
                                    text: lockScreen.mprisRef.activePlayer?.trackArtist ?? "No Artist"
                                    color: Qt.darker("#ffffff", 1.2)
                                    font.family: "Monocraft"
                                    font.weight: 900
                                    font.pixelSize: 18
                                    elide: Text.ElideRight
                                    visible: text !== ""
                                    font.letterSpacing: 1.2
                                }

                                TextOutline {
                                    width: parent.width
                                    text: lockScreen.mprisRef.activePlayer?.trackAlbum ?? "No Album"
                                    color: Qt.darker("#ffffff", 1.4)
                                    font.family: "Monocraft"
                                    font.weight: 900
                                    font.pixelSize: 16
                                    elide: Text.ElideRight
                                    visible: text !== ""
                                    font.letterSpacing: 1.2
                                }
                            }
                        }

                        LyricsWidget {
                            id: lyricsWidget
                            player: lockScreen.mprisRef.activePlayer
                            anchors.bottom: parent.bottom
                            anchors.left: songContainer.right
                            anchors.bottomMargin: 30
                            anchors.leftMargin: 30
                            width: parent.width * 0.25
                            open: lockScreenOverlay.done && !lockScreen.unlocking
                        }

                        Item {
                            anchors.right: parent.right
                            anchors.bottom: parent.bottom
                            anchors.rightMargin: 30
                            anchors.bottomMargin: 30
                            width: inputBg.width
                            height: inputBg.height
                            transform: Translate {
                                y: lockScreenOverlay.done ? 0 : 100

                                Behavior on y {
                                    NumberAnimation {
                                        duration: 500
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            BarShadow {
                                id: inputShadow
                                shadowOffsetX: lockScreen.shadowSize
                                shadowOffsetY: lockScreen.shadowSize
                                barColor: lockScreen.barColor
                                width: inputBg.width
                                height: inputBg.height
                                border.width: 2
                                border.color: "#000000"
                            }

                            Rectangle {
                                id: inputBg
                                width: Math.max(220, Math.min(passwordMetrics.advanceWidth + 40, 400))
                                height: 40
                                color: lockScreen.barColor
                                border.width: 2
                                border.color: "#000000"

                                TextMetrics {
                                    id: passwordMetrics
                                    font: input.font
                                    text: "■".repeat(input.text.length)
                                }

                                TextOutline {
                                    anchors.centerIn: parent
                                    visible: input.text === ""
                                    text: lockScreen.message ? lockScreen.message : "Enter password"
                                    color: "#ffffff"
                                    font.family: "Monocraft"
                                    font.pixelSize: 12
                                    font.letterSpacing: 1.2
                                }

                                TextInput {
                                    id: input
                                    anchors.fill: parent
                                    maximumLength: 20
                                    horizontalAlignment: TextInput.AlignHCenter
                                    verticalAlignment: TextInput.AlignVCenter
                                    focus: true
                                    clip: true
                                    cursorDelegate: Item {}
                                    passwordCharacter: "■"
                                    font.pixelSize: 24
                                    font.letterSpacing: 4
                                    echoMode: TextInput.Password
                                    readOnly: pam.active || !lockScreenOverlay.done
                                    text: lockScreen.password
                                    onTextEdited: lockScreen.password = text
                                    onAccepted: {
                                        if (text !== "" && !pam.active) {
                                            pam.start();
                                        }
                                    }
                                }
                            }
                        }

                        Rectangle {
                            id: clockContainer
                            property int padding: 18

                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.leftMargin: 30
                            anchors.topMargin: 30
                            color: "transparent"
                            width: metrics.tightBoundingRect.width + padding * 2
                            height: metrics.tightBoundingRect.height + padding * 2
                            transform: Translate {
                                y: lockScreenOverlay.done ? 0 : -(clockText.height + 30 + clockContainer.padding * 2)

                                Behavior on y {
                                    NumberAnimation {
                                        duration: 500
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }

                            HoverHandler {
                                id: clockHover
                            }

                            TextMetrics {
                                id: metrics
                                font: clockText.font
                                text: clockText.text
                            }

                            TextOutline {
                                id: clockText
                                x: clockContainer.padding - metrics.tightBoundingRect.x
                                y: clockHover.hovered ? clockContainer.padding - (baselineOffset + metrics.tightBoundingRect.y) - 15 : clockContainer.padding - (baselineOffset + metrics.tightBoundingRect.y)
                                text: Qt.formatTime(clock.date, "hh:mm")
                                color: "#ffffff"
                                font.family: "Monocraft"
                                font.pixelSize: 120
                                font.weight: 900

                                Behavior on y {
                                    NumberAnimation {
                                        duration: 200
                                        easing.type: Easing.OutCubic
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                anchors.centerIn: parent
                width: welcomeText.implicitWidth + 32
                height: welcomeText.implicitHeight + 24
                opacity: lockScreenOverlay.greeting && lockScreen.messagesGone && !lyricsWidget.visible ? 1 : 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 500
                    }
                }

                TextOutline {
                    id: welcomeText
                    anchors.centerIn: parent
                    text: "WELCOME BACK, " + Quickshell.env("USER") + "!"
                    color: "#ffffff"
                    font.family: "Monocraft"
                    font.pixelSize: 60
                    font.capitalization: Font.AllUppercase
                    font.letterSpacing: 1.2
                }
            }
        }
    }
}
