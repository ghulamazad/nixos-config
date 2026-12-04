
pragma Singleton

// Lightweight system metrics from /proc.
// Sampling runs only while the System panel is open.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool active: false

    property real cpu: 0
    property real memUsed: 0
    property real memTotal: 0
    property string load: ""
    property string uptime: ""

    property real lastTotal: 0
    property real lastIdle: 0

    function parse(text) {
        const lines = text.split("\n");

        for (const line of lines) {
            if (line.startsWith("cpu ")) {
                const fields = line.trim()
                    .split(/\s+/)
                    .slice(1)
                    .map(Number);

                const total = fields.slice(0, 8)
                    .reduce((a, b) => a + b, 0);

                const idle = (fields[3] || 0) + (fields[4] || 0);

                if (lastTotal > 0 && total > lastTotal) {
                    cpu = 1 - (idle - lastIdle) / (total - lastTotal);
                }

                lastTotal = total;
                lastIdle = idle;

            } else if (line.startsWith("MemTotal:")) {
                memTotal = parseInt(line.split(/\s+/)[1]);

            } else if (line.startsWith("MemAvailable:")) {
                memUsed = memTotal - parseInt(line.split(/\s+/)[1]);

            } else if (/^\d+\.\d+ \d+\.\d+ \d+\.\d+ \d+\/\d+ \d+$/.test(line)) {
                load = line.split(" ").slice(0, 3).join(" ");

            } else if (/^\d+\.\d+ \d+\.\d+$/.test(line)) {
                const seconds = Math.floor(parseFloat(line));
                const days = Math.floor(seconds / 86400);
                const hours = Math.floor(seconds % 86400 / 3600);
                const minutes = Math.floor(seconds % 3600 / 60);

                uptime = (days > 0 ? days + " d " : "")
                    + (hours > 0 ? hours + " h " : "")
                    + minutes + " min";
            }
        }
    }

    Process {
        id: procFiles

        command: [
            "cat",
            "/proc/stat",
            "/proc/meminfo",
            "/proc/loadavg",
            "/proc/uptime"
        ]

        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    function sample() {
        if (!procFiles.running)
            procFiles.running = true;
    }

    onActiveChanged: {
        if (active) {
            lastTotal = 0;
            sample();
        }
    }

    Timer {
        interval: 2000
        running: root.active
        repeat: true
        onTriggered: root.sample()
    }
}
