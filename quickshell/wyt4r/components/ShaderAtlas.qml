import QtQuick

Item {
    id: glyphAtlas
    property alias texture: glyphSource

    Row {
        id: atlas

        Repeater {
            model: 9
            delegate: Text {
                required property int index

                width: 10
                height: 16
                text: ".:-=+*#%@".charAt(index)
                color: "white"
                font.family: "Monocraft"
                font.pixelSize: 14
                font.hintingPreference: Font.PreferFullHinting
                renderType: Text.NativeRendering
                antialiasing: false
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    ShaderEffectSource {
        id: glyphSource
        sourceItem: atlas
        hideSource: true
        smooth: false
    }
}
