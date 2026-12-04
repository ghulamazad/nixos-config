
pragma Singleton

// Network status, Wi-Fi list and connection management through NetworkManager.
// No root privileges are needed: NetworkManager handles authorization.
//
// Security:
// - Commands use fixed argument lists.
// - Wi-Fi passwords never appear in command-line arguments.
// - Passwords travel through stdin into a uniquely created private file.
// - The temporary file is removed after the connection attempt.
//
// Live statistics run only while a panel requests them.
// Enterprise Wi-Fi, hidden networks and WEP are not handled here.
//
// UNTESTED at runtime: requires a real Wi-Fi adapter for Wi-Fi functionality.

import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root

    property string kind: "none"     // wifi | ethernet | none
    property string name: ""
    property bool wifiAvailable: false
    property bool wifiEnabled: false
    readonly property bool connected: kind !== "none"

    // Scan results: { ssid, signal, security, inUse, known }
    property var networks: []
    property var knownProfiles: []
    property bool scanning: false
    property bool busy: false
    property string message: ""

    // Active connection details.
    property string device: ""
    property string ipAddress: "-"
    property string gateway: "-"

    // Live statistics (only updated while statsActive is true).
    property bool statsActive: false
    property real rxRate: 0
    property real txRate: 0
    property real rxTotal: 0
    property real txTotal: 0
    property real pingMs: -1
    property real lossPct: -1

    function refresh() {
        if (!statusProc.running)
            statusProc.running = true;

        if (!radioProc.running)
            radioProc.running = true;
    }

    function setWifi(on) {
        Quickshell.execDetached([
            "nmcli",
            "radio",
            "wifi",
            on ? "on" : "off"
        ]);

        settle.restart();
    }

    function scan() {
        if (scanning)
            return;

        scanning = true;
        knownProc.running = true;
        listProc.running = true;
    }

    // Connect to a network from the scan list.
    // Password is only used for a secured network without a saved profile.
    function connect(net, password) {
        if (busy)
            return;

        message = "";
        busy = true;
        current = net;

        if (net.known) {
            upProc.command = [
                "nmcli", "--wait", "25",
                "connection", "up", "id", net.ssid
            ];
            upProc.running = true;
        } else if (!net.secure) {
            openProc.command = [
                "nmcli", "--wait", "25",
                "device", "wifi", "connect", net.ssid
            ];
            openProc.running = true;
        } else if (net.enterprise) {
            fail("Enterprise Wi-Fi is not supported here. Use nmtui.");
        } else if (!password || password.length < 8) {
            fail("Password too short (WPA needs at least 8 characters).");
        } else {
            pendingPassword = password;

            addProc.command = [
                "nmcli", "connection", "add",
                "type", "wifi",
                "con-name", net.ssid,
                "ssid", net.ssid,
                "wifi-sec.key-mgmt", net.sae ? "sae" : "wpa-psk"
            ];

            addProc.running = true;
        }
    }

    function disconnectNetwork(ssid) {
        Quickshell.execDetached([
            "nmcli", "connection", "down", "id", ssid
        ]);

        settle.restart();
    }

    // ---- Internal connection state ----

    property var current: null
    property string pendingPassword: ""
    property string secretFile: ""

    function fail(text) {
        message = text;
        busy = false;
        pendingPassword = "";
        scan();
    }

    function done() {
        busy = false;
        message = "";
        pendingPassword = "";
        refresh();
        scan();
    }

    // nmcli -t escapes literal colons as "\:".
    function splitTerse(line) {
        return line.replace(/\\\\/g, "\u0002")
            .replace(/\\:/g, "\u0001")
            .split(":")
            .map(s => s.replace(/\u0001/g, ":")
                .replace(/\u0002/g, "\\"));
    }

    function parseStatus(txt) {
        let k = "none";
        let n = "";
        let dev = "";
        let wifi = false;

        for (const line of txt.split("\n")) {
            if (!line)
                continue;

            const f = splitTerse(line);

            // DEVICE:TYPE:STATE:CONNECTION
            if (f.length < 4)
                continue;

            if (f[1] === "wifi")
                wifi = true;

            if (
                (f[1] === "wifi" || f[1] === "ethernet")
                && f[2].startsWith("connected")
                && k === "none"
            ) {
                k = f[1];
                n = f[3];
                dev = f[0];
            }
        }

        kind = k;
        name = n;
        wifiAvailable = wifi;

        if (dev !== device) {
            device = dev;
            lastRx = -1;

            if (dev !== "")
                detailsProc.running = true;
        }

        if (n === "") {
            ipAddress = "-";
            gateway = "-";
        }
    }

    function parseKnown(txt) {
        const out = [];

        for (const line of txt.split("\n")) {
            const f = splitTerse(line);

            if (f.length >= 2 && f[1] === "802-11-wireless")
                out.push(f[0]);
        }

        knownProfiles = out;
    }

    function parseList(txt) {
        const best = {};

        for (const line of txt.split("\n")) {
            if (!line)
                continue;

            const f = splitTerse(line);

            if (f.length < 4 || f[1] === "")
                continue;

            const sec = f[3] === "--" ? "" : f[3];

            const net = {
                ssid: f[1],
                signal: parseInt(f[2]) || 0,
                security: sec,
                secure: sec !== "",
                enterprise: sec.indexOf("802.1X") >= 0,
                sae: sec.indexOf("WPA3") >= 0
                    || sec.indexOf("SAE") >= 0,
                inUse: f[0] === "*",
                known: knownProfiles.indexOf(f[1]) >= 0
            };

            net.group = net.known || net.inUse
                ? "KNOWN NETWORKS"
                : "OTHER NETWORKS";

            const old = best[net.ssid];

            if (
                !old
                || net.inUse
                || (!old.inUse && net.signal > old.signal)
            ) {
                best[net.ssid] = net;
            }
        }

        networks = Object.values(best).sort((a, b) =>
            (a.group === b.group
                ? 0
                : (a.group === "KNOWN NETWORKS" ? -1 : 1))
            || (b.inUse - a.inUse)
            || (b.signal - a.signal)
        );
    }

    // ---- Connection details and statistics ----

    property real lastRx: -1
    property real lastTx: 0
    property real lastAt: 0

    function safeDevice(d) {
        return /^[A-Za-z0-9_-][A-Za-z0-9_.-]*$/.test(d)
            && d.indexOf("..") < 0;
    }

    function isIPv4(s) {
        const m = /^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$/.exec(s);

        return m !== null
            && m.slice(1).every(o => parseInt(o) <= 255);
    }

    function fmtBytes(b) {
        if (b < 0)
            return "-";

        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;

        while (b >= 1000 && i < units.length - 1) {
            b /= 1000;
            i++;
        }

        return (i === 0 ? Math.round(b) : b.toFixed(2))
            + " " + units[i];
    }

    function fmtRate(b) {
        return fmtBytes(b) + "/s";
    }

    function parseDetails(txt) {
        let ip = "-";
        let gw = "-";

        for (const line of txt.split("\n")) {
            const i = line.indexOf(":");

            if (i < 0)
                continue;

            const k = line.slice(0, i);
            const v = line.slice(i + 1).trim();

            if (k.indexOf("IP4.ADDRESS") === 0 && ip === "-")
                ip = v.split("/")[0];

            if (k === "IP4.GATEWAY" && v !== "" && v !== "--")
                gw = v;
        }

        ipAddress = ip;
        gateway = gw;
    }

    function pollStats() {
        if (device === "" || !safeDevice(device))
            return;

        const base = "/sys/class/net/" + device + "/statistics/";

        rateProc.command = [
            "cat",
            base + "rx_bytes",
            base + "tx_bytes"
        ];

        if (!rateProc.running)
            rateProc.running = true;
    }

    function pollPing() {
        if (!isIPv4(gateway) || pingProc.running)
            return;

        pingProc.command = [
            "ping",
            "-c", "4",
            "-i", "0.25",
            "-W", "1",
            "-q",
            gateway
        ];

        pingProc.running = true;
    }

    onStatsActiveChanged: {
        if (statsActive) {
            lastRx = -1;
            pingMs = -1;
            lossPct = -1;

            refresh();
            pollStats();
            pollPing();
        }
    }

    Timer {
        interval: 1000
        running: root.statsActive
        repeat: true
        onTriggered: root.pollStats()
    }

    Timer {
        interval: 6000
        running: root.statsActive
        repeat: true
        onTriggered: root.pollPing()
    }

    Process {
        id: detailsProc

        command: [
            "nmcli", "-t",
            "-f", "IP4.ADDRESS,IP4.GATEWAY",
            "device", "show", root.device
        ]

        stdout: StdioCollector {
            onStreamFinished: root.parseDetails(text)
        }
    }

    // rx_bytes and tx_bytes, one per line.
    Process {
        id: rateProc

        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.trim().split("\n").map(Number);

                if (v.length < 2 || isNaN(v[0]) || isNaN(v[1]))
                    return;

                const now = Date.now();

                if (root.lastRx >= 0 && now > root.lastAt) {
                    const dt = (now - root.lastAt) / 1000;

                    root.rxRate = Math.max(
                        0,
                        (v[0] - root.lastRx) / dt
                    );

                    root.txRate = Math.max(
                        0,
                        (v[1] - root.lastTx) / dt
                    );
                }

                root.lastRx = v[0];
                root.lastTx = v[1];
                root.lastAt = now;

                root.rxTotal = v[0];
                root.txTotal = v[1];
            }
        }
    }

    // Ping the local gateway, not a third-party host.
    Process {
        id: pingProc

        stdout: StdioCollector {
            onStreamFinished: {
                const loss = /([\d.]+)% packet loss/.exec(text);
                const rtt = /= [\d.]+\/([\d.]+)\//.exec(text);

                root.lossPct = loss ? parseFloat(loss[1]) : -1;
                root.pingMs = rtt ? parseFloat(rtt[1]) : -1;
            }
        }

        onExited: code => {
            if (code !== 0 && code !== 1) {
                root.pingMs = -1;
                root.lossPct = -1;
            }
        }
    }

    // ---- NetworkManager processes ----

    Timer {
        id: settle
        interval: 800
        onTriggered: root.refresh()
    }

    Timer {
        interval: 8000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: statusProc

        command: [
            "nmcli", "-t",
            "-f", "DEVICE,TYPE,STATE,CONNECTION",
            "device", "status"
        ]

        stdout: StdioCollector {
            onStreamFinished: root.parseStatus(text)
        }
    }

    Process {
        id: radioProc

        command: ["nmcli", "radio", "wifi"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.wifiEnabled = text.trim() === "enabled";
            }
        }
    }

    Process {
        id: knownProc

        command: [
            "nmcli", "-t",
            "-f", "NAME,TYPE",
            "connection", "show"
        ]

        stdout: StdioCollector {
            onStreamFinished: root.parseKnown(text)
        }
    }

    Process {
        id: listProc

        command: [
            "nmcli", "-t",
            "-f", "IN-USE,SSID,SIGNAL,SECURITY",
            "device", "wifi", "list", "--rescan", "auto"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                root.parseList(text);
                root.scanning = false;
            }
        }

        onExited: code => {
            if (code !== 0)
                root.scanning = false;
        }
    }

    // Saved profile: NetworkManager already holds the password.
    Process {
        id: upProc

        onExited: code => {
            if (code === 0)
                root.done();
            else
                root.fail("Could not connect to " + root.current.ssid);
        }
    }

    // Open network: no password required.
    Process {
        id: openProc

        onExited: code => {
            if (code === 0)
                root.done();
            else
                root.fail("Could not connect to " + root.current.ssid);
        }
    }

    // Create a profile without storing the password in its configuration.
    Process {
        id: addProc

        onExited: code => {
            if (code !== 0) {
                root.fail(
                    "Could not create a profile for " + root.current.ssid
                );
                return;
            }

            root.secretFile = "";
            writer.running = true;
        }
    }

    // Write the password to a uniquely named, private temporary file.
    // mktemp creates the file securely; umask restricts its permissions.
    Process {
        id: writer

        command: [
            "sh", "-c",
            "umask 077; " +
            "f=$(mktemp \"${XDG_RUNTIME_DIR:-/tmp}/qs-wifi-secret.XXXXXX\") || exit 1; " +
            "if ! cat > \"$f\"; then rm -f \"$f\"; exit 1; fi; " +
            "printf '%s\\n' \"$f\"",
            "sh"
        ]

        stdinEnabled: true

        stdout: StdioCollector {
            onStreamFinished: {
                root.secretFile = text.trim();
            }
        }

        onRunningChanged: {
            if (running) {
                write(
                    "802-11-wireless-security."
                    + (root.current.sae ? "sae-password" : "psk")
                    + ":"
                    + root.pendingPassword
                    + "\n"
                );

                stdinEnabled = false;
            }
        }

        onExited: code => {
            root.pendingPassword = "";

            if (code !== 0 || root.secretFile === "") {
                root.fail("Could not store the password temporarily.");
                return;
            }

            secretUp.command = [
                "nmcli", "--wait", "25",
                "connection", "up",
                "id", root.current.ssid,
                "passwd-file", root.secretFile
            ];

            secretUp.running = true;
        }
    }

    // Activate the new connection using the temporary password file.
    Process {
        id: secretUp

        onExited: code => {
            const file = root.secretFile;
            root.secretFile = "";

            if (file !== "") {
                wipe.command = ["rm", "-f", file];
                wipe.running = true;
            }

            if (code === 0) {
                root.done();
            } else {
                // Do not leave an unsuccessful profile behind.
                Quickshell.execDetached([
                    "nmcli",
                    "connection",
                    "delete",
                    "id",
                    root.current.ssid
                ]);

                root.fail("Could not connect. Wrong password?");
            }
        }
    }

    Process {
        id: wipe
        command: ["rm", "-f", root.secretFile]
    }
}
