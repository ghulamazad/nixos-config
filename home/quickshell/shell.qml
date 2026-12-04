import QtQuick
import QtQuick.Layouts
import Quickshell
import "widgets"

ShellRoot {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData

            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            implicitHeight: Theme.barHeight
            color: Theme.background

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }

                height: 1
                color: Theme.border
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                spacing: 12

                Text {
                    text: "MODUS"
                    color: Theme.sage

                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.Bold
                }

                Rectangle {
                    width: 1
                    height: 16
                    color: Theme.border
                }

                WorkspaceBar {}

                Item {
                    Layout.fillWidth: true
                }

                Text {
                    id: clock

                    color: Theme.textSecondary
                    font.family: Theme.fontFamily
                    font.pixelSize: 12

                    Component.onCompleted: updateTime()

                    function updateTime() {
                        const now = new Date()
                        clock.text = Qt.formatDateTime(
                            now,
                            "ddd dd MMM  HH:mm"
                        )
                    }

                    Timer {
                        interval: 1000
                        repeat: true
                        running: true

                        onTriggered: clock.updateTime()
                    }
                }
            }
        }
    }
}