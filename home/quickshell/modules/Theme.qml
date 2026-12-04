pragma Singleton

import QtQuick

QtObject {
    readonly property color background: "#171a18"
    readonly property color surface: "#202522"
    readonly property color surfaceRaised: "#292f2b"

    readonly property color sage: "#a3b18a"
    readonly property color sageMuted: "#78866a"

    readonly property color textPrimary: "#e5e9e3"
    readonly property color textSecondary: "#a0aaa0"
    readonly property color textMuted: "#69736b"

    readonly property color border: "#343c36"
    readonly property color warning: "#d6ad72"
    readonly property color critical: "#d47d75"

    readonly property int barHeight: 34
    readonly property int radius: 5
    readonly property int spacing: 8

    readonly property string fontFamily: "Iosevka Nerd Font"
}