// Battery panel: charge level, state, and time left.
// UNTESTED at runtime.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Services.UPower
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
        name: "battery"

        readonly property bool full: Battery.present && Battery.device !== null
                                     && Battery.device.state === UPowerDeviceState.FullyCharged

        readonly property string stateText: !Battery.present ? "NO BATTERY"
            : Battery.charging ? "CHARGING"
            : full ? "FULLY CHARGED"
            : "ON BATTERY"

        PanelHeader {
            title: "Battery"
        }

        SectionLabel {
            text: win.stateText
            width: parent.width
            color: Battery.charging ? Theme.green : Theme.subtext
        }

        Txt {
            width: parent.width
            visible: Battery.present
            text: Battery.percent + "%"
            font.pixelSize: Config.px(34)
            font.bold: true
            color: Battery.low ? Theme.red : Theme.text
        }

        Meter {
            visible: Battery.present
            label: Battery.timeText === "" ? "" : (Battery.charging ? "TIME TO FULL" : "TIME LEFT")
            valueText: Battery.timeText
            fraction: Battery.fraction
            barColor: Battery.low ? Theme.red : (Battery.charging ? Theme.green : Theme.accent)
        }

        Divider {
            visible: Battery.present
        }

        Txt {
            width: parent.width
            visible: !Battery.present
            wrapMode: Text.WordWrap
            text: "No battery found on this machine."
            color: Theme.subtext
        }
    }
}
