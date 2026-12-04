// Display panel: brightness and per-monitor information.
// Monitor configuration is managed manually through Hyprland.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    PopPanel {
        id: win
        required property var modelData
        screen: modelData
        name: "display"

        PanelHeader { title: "Display" }

        SectionLabel { text: "BRIGHTNESS" }

        Row {
            width: parent.width
            spacing: Config.px(10)
            visible: Display.brightnessAvailable

            Txt {
                id: briIcon
                width: Config.px(24)
                height: Config.px(22)
                horizontalAlignment: Text.AlignHCenter
                text: Icons.brightness
                font.pixelSize: Config.px(16)
            }

            Slider {
                width: parent.width - briIcon.width - briPct.width - Config.px(20)
                value: Display.brightness
                onMoved: v => Display.setBrightness(v)
            }

            Txt {
                id: briPct
                width: Config.px(40)
                height: Config.px(22)
                horizontalAlignment: Text.AlignRight
                text: Math.round(Display.brightness * 100) + "%"
            }
        }

        Txt {
            width: parent.width
            visible: !Display.brightnessAvailable
            wrapMode: Text.WordWrap
            text: "No backlight found. Install brightnessctl, or this screen has no software brightness."
            color: Theme.subtext
        }

        Repeater {
            model: Display.monitors

            delegate: Column {
                id: block
                required property var modelData

                width: parent.width
                spacing: Config.px(8)

                Divider {}

                SectionLabel {
                    text: block.modelData.name.toUpperCase() + "  " +
                          block.modelData.width + "x" +
                          block.modelData.height + " @ " +
                          Math.round(block.modelData.refresh) + " Hz"
                }
            }
        }

        Txt {
            width: parent.width
            visible: Display.error !== ""
            wrapMode: Text.WordWrap
            text: Display.error
            color: Theme.red
        }

        Txt {
            width: parent.width
            wrapMode: Text.WordWrap
            text: "Monitor resolution, refresh rate and scale are managed through Hyprland configuration."
            color: Theme.subtext
            font.pixelSize: Config.fontSmall
        }
    }
}
