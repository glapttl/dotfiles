import Quickshell
import QtQuick

TextOutline {
    id: systemMessages

    property var messages: ["SESSION LOCKED", "AWAITING AUTHENTICATION", "NO SIGNAL LOST", "AUTHENTICATION REQUIRED", "ESTABLISHING SECURE SESSION", "ACCESS RESTRICTED", "SYSTEM IDLE"]
    property int minInterval: 4000
    property int maxInterval: 12000
    property real strength: 0.8
    property bool flicker: true
    property string current: ""
    function pick() {
        const others = messages.filter(m => m !== current);

        current = others.length ? others[Math.floor(Math.random() * others.length)] : (messages[0] ?? "");
    }

    text: "> " + current + "_"
    textFormat: Text.PlainText
    opacity: 0
    color: "#ffffff"
    font.family: "Monocraft"
    font.pixelSize: 14
    font.letterSpacing: 2
    onVisibleChanged: {
        if (visible) {
            change.restart();
        }
    }
    Component.onCompleted: {
        if (visible) {
            change.restart();
        }
    }

    Timer {
        id: timer
        function randomWait() {
            return systemMessages.minInterval + Math.random() * (systemMessages.maxInterval - systemMessages.minInterval);
        }

        interval: randomWait()
        running: systemMessages.visible
        repeat: true
        onTriggered: {
            interval = randomWait();
            change.restart();
        }
    }

    SequentialAnimation {
        id: change
        NumberAnimation {
            target: systemMessages
            property: "opacity"
            to: 0
            duration: 400
        }

        ScriptAction {
            script: systemMessages.pick()
        }

        NumberAnimation {
            target: systemMessages
            property: "opacity"
            to: systemMessages.strength
            duration: 400
        }

        NumberAnimation {
            target: systemMessages
            property: "opacity"
            to: systemMessages.flicker ? 0.2 : systemMessages.strength
            duration: 50
        }

        NumberAnimation {
            target: systemMessages
            property: "opacity"
            to: systemMessages.strength
            duration: 50
        }
    }
}
