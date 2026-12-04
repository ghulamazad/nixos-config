// Network panel: connection status, live statistics, Wi-Fi controls and
// available networks. DNS is configured declaratively in NixOS.
// Secured network passwords are handled by services/Network.qml.
// UNTESTED at runtime.
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import qs.components
import qs.config
import qs.services
import qs.themes

Variants {
    model: Quickshell.screens

    Overlay {
        id: win
        required property var modelData
        screen: modelData

        open: UIState.wifi
        layerNamespace: "qs-panel"
        onCloseRequested: UIState.closeAll()

        property var asking: null

        onOpenChanged: {
            Network.statsActive = open;

            if (open) {
                asking = null;
                password.text = "";
                Network.refresh();
                Network.scan();
            } else {
                asking = null;
                password.text = "";
            }
        }

        // One "label ........ value" cell of the statistics grid.
        component Stat: Item {
            id: stat

            property string label: ""
            property string value: ""

            width: (parent.width - parent.columnSpacing) / 2
            height: Config.px(20)

            Txt {
                anchors.left: parent.left
                text: stat.label
                color: Theme.subtext
            }

            Txt {
                anchors.right: parent.right
                width: Math.min(
                    implicitWidth,
                    parent.width - Config.px(90)
                )
                text: stat.value
                horizontalAlignment: Text.AlignRight
            }
        }

        PanelFrame {
	    progress: win.progress
            cardWidth: Config.px(440)

            PanelHeader {
                title: Network.connected ? Network.name : "Wi-Fi"

                BarButton {
                    visible: Network.wifiAvailable
                    onClicked: Network.scan()

                    Txt {
                        text: Network.scanning ? "Scanning…" : "Rescan"
                        color: Theme.subtext
                    }
                }

                BarButton {
                    visible: Network.wifiAvailable
                    active: Network.wifiEnabled
                    onClicked: Network.setWifi(!Network.wifiEnabled)

                    Txt {
                        text: Network.wifiEnabled ? "On" : "Off"
                    }
                }
            }

            Txt {
                width: parent.width
                text: Network.connected
                    ? (Network.kind === "wifi"
                        ? "CONNECTED (WI-FI)"
                        : "CONNECTED (ETHERNET)")
                    : "NOT CONNECTED"
                color: Network.connected ? Theme.green : Theme.subtext
                font.pixelSize: Config.fontSmall
            }

            // Connection statistics.
            Grid {
                width: parent.width
                columns: 2
                columnSpacing: Config.px(24)
                rowSpacing: 4
                visible: Network.connected

                Stat {
                    label: "Ping"
                    value: Network.pingMs < 0
                        ? "-"
                        : Math.round(Network.pingMs) + " ms"
                }

                Stat {
                    label: "Packet Loss"
                    value: Network.lossPct < 0
                        ? "-"
                        : Network.lossPct + "%"
                }

                Stat {
                    label: "Receiving"
                    value: Network.fmtRate(Network.rxRate)
                }

                Stat {
                    label: "Sending"
                    value: Network.fmtRate(Network.txRate)
                }

                Stat {
                    label: "Downloaded"
                    value: Network.fmtBytes(Network.rxTotal)
                }

                Stat {
                    label: "Uploaded"
                    value: Network.fmtBytes(Network.txTotal)
                }

                Stat {
                    label: "IP Address"
                    value: Network.ipAddress
                }

                Stat {
                    label: "Gateway"
                    value: Network.gateway
                }
            }

            Rectangle {
                width: parent.width
                height: 1
                color: Theme.border
                visible: Network.connected
            }

            Txt {
                width: parent.width
                visible: !Network.wifiAvailable
                wrapMode: Text.WordWrap
                text: "No Wi-Fi adapter found. (A virtual machine usually has none; its network is wired.)"
                color: Theme.subtext
            }

            Txt {
                width: parent.width
                visible: Network.wifiAvailable && !Network.wifiEnabled
                text: "Wi-Fi is off."
                color: Theme.subtext
            }

            // Available and saved Wi-Fi networks.
            ListView {
                id: list

                width: parent.width
                height: Math.min(contentHeight, Config.px(240))
                visible: Network.wifiEnabled
                clip: true
                spacing: Config.px(2)
                model: Network.networks

                section.property: "group"
                section.criteria: ViewSection.FullString

                section.delegate: Txt {
                    required property string section

                    width: list.width
                    height: Config.px(28)
                    text: section
                    color: Theme.subtext
                    font.pixelSize: Config.fontSmall
                    verticalAlignment: Text.AlignBottom
                }

                delegate: ListRow {
                    id: row
                    required property var modelData

                    glyph: Icons.wifi
                    glyphColor: modelData.inUse
                        ? Theme.green
                        : Theme.text

                    title: modelData.ssid

                    subtitle: modelData.inUse
                        ? "Connected"
                        : modelData.known
                            ? "Saved"
                            : modelData.secure
                                ? "Secured"
                                : "Open"

                    trailing: (modelData.secure
                        ? Icons.lockClosed + "  "
                        : "") + modelData.signal + "%"

                    highlighted: modelData.inUse

                    onClicked: {
                        if (modelData.inUse) {
                            Network.disconnectNetwork(modelData.ssid);
                        } else if (modelData.secure && !modelData.known) {
                            win.asking = modelData;
                            password.text = "";
                            password.forceActiveFocus();
                        } else {
                            win.asking = null;
                            Network.connect(modelData, "");
                        }
                    }
                }
            }

            Txt {
                width: parent.width
                visible: Network.wifiEnabled
                    && Network.networks.length === 0
                    && !Network.scanning

                text: "No networks found."
                color: Theme.subtext
            }

            // Password prompt for a new secured network.
            Column {
                width: parent.width
                spacing: Config.px(6)
                visible: win.asking !== null

                Txt {
                    width: parent.width
                    text: win.asking
                        ? "Password for " + win.asking.ssid
                        : ""
                }

                Rectangle {
                    width: parent.width
                    height: Config.px(34)
                    radius: Config.radius
                    color: Theme.surface
                    border.color: Theme.accent
                    border.width: 1

                    TextInput {
                        id: password

                        anchors.fill: parent
                        anchors.margins: 8

                        echoMode: TextInput.Password
                        color: Theme.text
                        font.family: Config.fontFamily
                        font.pixelSize: Config.fontSize
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true

                        onAccepted: {
                            const net = win.asking;
                            const pw = text;

                            text = "";
                            win.asking = null;

                            if (net)
                                Network.connect(net, pw);
                        }
                    }
                }

                Txt {
                    text: "Enter to connect"
                    color: Theme.subtext
                    font.pixelSize: Config.fontSmall
                }
            }

            Txt {
                width: parent.width
                visible: Network.busy
                text: "Connecting…"
                color: Theme.yellow
            }

            Txt {
                width: parent.width
                visible: Network.message !== ""
                wrapMode: Text.WordWrap
                text: Network.message
                color: Theme.red
            }

            Txt {
                width: parent.width
                wrapMode: Text.WordWrap
                text: "Enterprise and hidden networks: use nmtui."
                color: Theme.subtext
                font.pixelSize: Config.fontSmall
            }
        }
    }
}
