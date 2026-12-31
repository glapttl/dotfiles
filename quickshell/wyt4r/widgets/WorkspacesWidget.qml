pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../components"

Item {
    id: workspacesWidget
    property real shadowSize
    property color barColor
    property var niriRef

    width: workspacesContent.implicitWidth + 16 + shadowSize
    height: 32 + shadowSize

    BarShadow {
        id: workspacesShadow
        shadowOffsetX: workspacesWidget.shadowSize
        shadowOffsetY: workspacesWidget.shadowSize
        barColor: workspacesWidget.barColor
        width: workspacesBg.width
        height: workspacesBg.height
        border.width: 2
        border.color: "#000000"
    }

    Rectangle {
        id: workspacesBg
        width: parent.width - workspacesWidget.shadowSize
        height: parent.height - workspacesWidget.shadowSize
        color: workspacesWidget.barColor
        border.width: 2
        border.color: "#000000"
    }

    RowLayout {
        id: workspacesContent
        anchors.centerIn: workspacesBg
        spacing: 6

        Row {
            spacing: 10

            TextOutline {
                text: "["
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 16
                font.weight: 900
            }

            Row {
                spacing: 8
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: workspacesWidget.niriRef.workspaces
                    delegate: Rectangle {
                        id: model
                        required property var modelData

                        visible: modelData.name !== ""
                        width: modelData.isFocused ? 38 : 16
                        height: 10
                        color: "#ffffff"
                        border.color: "#000000"
                        border.width: 2

                        Behavior on width {
                            NumberAnimation {
                                duration: 150
                                easing: Easing.OutQuad
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: Qt.PointingHandCursor
                            onClicked: function (mouseEvent) {
                                if (mouseEvent.button === Qt.LeftButton) {
                                    workspacesWidget.niriRef.focusWorkspaceById(model.modelData.id);
                                } else if (mouseEvent.button === Qt.RightButton) {
                                    workspacesWidget.niriRef.closeWorkspaceById(model.modelData.id);
                                }
                            }
                        }
                    }
                }
            }

            TextOutline {
                text: "]"
                color: "#ffffff"
                font.family: "Monocraft"
                font.pixelSize: 16
                font.weight: 900
            }
        }
    }
}
