pragma ComponentBehavior: Bound

import QtQuick

Text {
    id: textOutline
    property int outline: 2
    property color outlineColor: "#000000"

    renderType: Text.NativeRendering
    antialiasing: false
    font.hintingPreference: Font.PreferFullHinting

    Repeater {
        model: [[-1, -1], [0, -1], [1, -1], [-1, 0], [1, 0], [-1, 1], [0, 1], [1, 1]]
        delegate: Text {
            id: textContent
            required property var modelData

            x: modelData[0] * textOutline.outline
            y: modelData[1] * textOutline.outline
            z: -1
            renderType: textOutline.renderType
            antialiasing: textOutline.antialiasing
            width: textOutline.width
            height: textOutline.height
            topPadding: textOutline.topPadding
            text: textOutline.text
            textFormat: textOutline.textFormat
            font: textOutline.font
            elide: textOutline.elide
            leftPadding: textOutline.leftPadding
            wrapMode: textOutline.wrapMode
            horizontalAlignment: textOutline.horizontalAlignment
            verticalAlignment: textOutline.verticalAlignment
            color: textOutline.outlineColor
        }
    }
}
