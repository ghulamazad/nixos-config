import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
    id: root

    spacing: 5

    Repeater {
        model: Hyprland.workspaces

        delegate: Rectangle {
            required property var modelData

            width: 28
            height: 24
            radius: 4

            color: modelData.focused
                ? Theme.sage
                : modelData.active
                    ? Theme.surfaceRaised
                    : "transparent"

            border.width: modelData.urgent ? 1 : 0
            border.color: Theme.warning

            Text {
                anchors.centerIn: parent

                text: modelData.name
                color: modelData.focused
                    ? Theme.background
                    : modelData.active
                        ? Theme.textPrimary
                        : Theme.textMuted

                font.family: Theme.fontFamily
                font.pixelSize: 12
                font.weight: modelData.focused
                    ? Font.DemiBold
                    : Font.Normal
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor

                onClicked: modelData.activate()
            }
        }
    }
}