pragma Singleton

// Monitors and screen brightness for the Display panel. Runs only while the
// panel is open. Monitors come from `hyprctl monitors -j`; brightness from
// `brightnessctl` (package brightnessctl).

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property bool active: UIState.panel === "display"

    property var monitors: []
    property real brightness: 0
    property bool brightnessAvailable: false
    property string error: ""

    function parseMonitors(text) {
        let data = [];

        try {
            data = JSON.parse(text);
        } catch (e) {
            error = "Could not read monitors.";
            return;
        }

        error = "";

        monitors = data.map(m => ({
            name: m.name,
            description: m.description || m.name,
            width: m.width,
            height: m.height,
            x: m.x,
            y: m.y,
            scale: m.scale,
            refresh: m.refreshRate,
            focused: m.focused === true
        }));
    }

    function parseBrightness(text) {
        // brightnessctl -m: "device,class,current,percent%,max"
        const f = text.trim().split("\n")[0].split(",");
        const cur = parseFloat(f[2]);
        const max = parseFloat(f[4]);

        if (f.length >= 5 && max > 0) {
            brightnessAvailable = true;

            if (!setTimer.running)
                brightness = cur / max;
        } else {
            brightnessAvailable = false;
        }
    }

    function refresh() {
        if (!monProc.running)
            monProc.running = true;

        if (!briProc.running)
            briProc.running = true;
    }

    function setBrightness(v) {
        brightness = Math.max(0.05, Math.min(1, v));
        setTimer.restart();
    }

    onActiveChanged: {
        if (active)
            refresh();
    }

    Process {
        id: monProc

        command: ["hyprctl", "monitors", "-j"]

        stdout: StdioCollector {
            onStreamFinished: root.parseMonitors(text)
        }
    }

    Process {
        id: briProc

        command: ["brightnessctl", "-m"]

        stdout: StdioCollector {
            onStreamFinished: root.parseBrightness(text)
        }

        onExited: code => {
    if (code !== 0)
        root.brightnessAvailable = false;
}   }

    // Wait for a short pause in dragging before running brightnessctl.
    Timer {
        id: setTimer
        interval: 120

        onTriggered: {
            Quickshell.execDetached([
                "brightnessctl",
                "-q",
                "set",
                Math.round(root.brightness * 100) + "%"
            ]);
        }
    }
}
