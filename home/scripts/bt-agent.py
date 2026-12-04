
#!/usr/bin/env python3
"""
Bluetooth pairing agent for Quickshell using BlueZ org.bluez.Agent1.

Communication protocol:

Quickshell receives JSON lines on stdout:

    {"event": "ready"}

    {
        "event": "request",
        "id": 1,
        "kind": "confirm|pin|passkey|authorize|service",
        "name": "Device name",
        "address": "AA:BB:CC:DD:EE:FF",
        "code": "123456",
        "uuid": null
    }

    {
        "event": "display",
        "kind": "pin|passkey",
        "name": "Device name",
        "address": "AA:BB:CC:DD:EE:FF",
        "code": "123456"
    }

    {"event": "cancel"}

    {"event": "error", "message": "Error description"}

Quickshell sends JSON lines on stdin:

    {"id": 1, "accept": true, "value": "123456"}

    {"id": 1, "accept": false, "value": ""}

Security:
- PINs and passkeys travel only through stdin/stdout.
- PINs and passkeys are never logged or passed through command-line arguments.
- Input is validated before responding to BlueZ.
- Requests expire after TIMEOUT_S seconds.
- This agent does not mark devices trusted.
  bt-device.sh marks a device trusted after successful pairing.

Exit codes:
    3: Required Python modules are unavailable.
    4: BlueZ system D-Bus service is unavailable.
"""

import json
import os
import re
import sys


# ---------------------------------------------------------------------------
# Dependencies
# ---------------------------------------------------------------------------

try:
    import dbus
    import dbus.mainloop.glib
    import dbus.service

    from gi.repository import GLib

except ImportError as exc:
    print(
        f"bt-agent.py: required Python module unavailable: {exc}",
        file=sys.stderr,
    )
    sys.exit(3)


# ---------------------------------------------------------------------------
# BlueZ configuration
# ---------------------------------------------------------------------------

BUS_NAME = "org.bluez"

AGENT_IFACE = "org.bluez.Agent1"
MANAGER_IFACE = "org.bluez.AgentManager1"
DEVICE_IFACE = "org.bluez.Device1"

AGENT_PATH = "/dev/dotfiles/agent"

CAPABILITY = "KeyboardDisplay"

TIMEOUT_S = 50

DEVICE_PATH_RE = re.compile(
    r"^/org/bluez/hci[0-9]+/dev_"
    r"[0-9A-Fa-f]{2}(_[0-9A-Fa-f]{2}){5}$"
)

MAC_RE = re.compile(
    r"^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$"
)


# ---------------------------------------------------------------------------
# D-Bus errors
# ---------------------------------------------------------------------------

class Rejected(dbus.DBusException):
    _dbus_error_name = "org.bluez.Error.Rejected"


class Canceled(dbus.DBusException):
    _dbus_error_name = "org.bluez.Error.Canceled"


# ---------------------------------------------------------------------------
# JSON protocol
# ---------------------------------------------------------------------------

def emit(obj):
    """Send one JSON message to Quickshell."""

    sys.stdout.write(json.dumps(obj) + "\n")
    sys.stdout.flush()


# ---------------------------------------------------------------------------
# Bluetooth agent
# ---------------------------------------------------------------------------

class Agent(dbus.service.Object):

    def __init__(self, bus, loop):
        super().__init__(bus, AGENT_PATH)

        self.bus = bus
        self.loop = loop
        self.next_id = 1

        # Request ID -> pending D-Bus callbacks and timeout.
        self.pending = {}

    # -----------------------------------------------------------------------
    # Device information
    # -----------------------------------------------------------------------

    def device_info(self, path):
        """Return the device name and Bluetooth MAC address."""

        path = str(path)

        if not DEVICE_PATH_RE.fullmatch(path):
            raise Rejected("Unexpected Bluetooth device path")

        try:
            obj = self.bus.get_object(BUS_NAME, path)

            props = dbus.Interface(
                obj,
                "org.freedesktop.DBus.Properties",
            )

            name = str(props.Get(DEVICE_IFACE, "Alias"))
            address = str(props.Get(DEVICE_IFACE, "Address"))

            if not MAC_RE.fullmatch(address):
                raise Rejected("Invalid Bluetooth device address")

            return name, address

        except dbus.DBusException:
            return "Unknown device", ""

    # -----------------------------------------------------------------------
    # Request management
    # -----------------------------------------------------------------------

    def ask(self, kind, path, reply, error, code=None, uuid=None):
        """Ask Quickshell to handle a BlueZ pairing request."""

        name, address = self.device_info(path)

        request_id = self.next_id
        self.next_id += 1

        timer = GLib.timeout_add_seconds(
            TIMEOUT_S,
            self.expire,
            request_id,
        )

        self.pending[request_id] = {
            "kind": kind,
            "path": path,
            "reply": reply,
            "error": error,
            "timer": timer,
        }

        emit({
            "event": "request",
            "id": request_id,
            "kind": kind,
            "name": name,
            "address": address,
            "code": code,
            "uuid": uuid,
        })

    def expire(self, request_id):
        """Reject unanswered requests after the timeout."""

        item = self.pending.pop(request_id, None)

        if item is not None:
            try:
                item["error"](
                    Rejected("Pairing request timed out")
                )
            except dbus.DBusException:
                pass

            emit({"event": "cancel"})

        return False

    def answer(self, request_id, accept, value):
        """Handle an answer received from Quickshell."""

        item = self.pending.pop(request_id, None)

        # The request may have expired or been cancelled.
        if item is None:
            return

        GLib.source_remove(item["timer"])

        if not accept:
            try:
                item["error"](Rejected("Rejected by user"))
            except dbus.DBusException:
                pass
            return

        kind = item["kind"]

        try:
            if kind == "pin":
                pin = str(value)

                if (
                    not 1 <= len(pin) <= 16
                    or not pin.isprintable()
                    or " " in pin
                ):
                    raise ValueError("Invalid PIN")

                item["reply"](pin)

            elif kind == "passkey":
                passkey = str(value)

                if not re.fullmatch(r"[0-9]{1,6}", passkey):
                    raise ValueError("Invalid passkey")

                item["reply"](dbus.UInt32(int(passkey)))

            elif kind in ("confirm", "authorize", "service"):
                item["reply"]()

            else:
                raise ValueError("Unsupported request type")

        except ValueError:
            try:
                item["error"](Rejected("Invalid pairing input"))
            except dbus.DBusException:
                pass

        except dbus.DBusException as exc:
            emit({
                "event": "error",
                "message": f"D-Bus callback failed: {exc}",
            })
   
    # -----------------------------------------------------------------------
    # org.bluez.Agent1 methods
    # -----------------------------------------------------------------------

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="",
        out_signature="",
    )
    def Release(self):
        """BlueZ releases the registered agent."""

        for request_id, item in list(self.pending.items()):
            GLib.source_remove(item["timer"])

            try:
                item["error"](
                    Canceled("Bluetooth agent released")
                )
            except dbus.DBusException:
                pass

            del self.pending[request_id]

        emit({"event": "cancel"})
        self.loop.quit()

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="os",
        out_signature="",
        async_callbacks=("reply", "error"),
    )
    def AuthorizeService(self, device, uuid, reply, error):
        self.ask(
            "service",
            device,
            reply,
            error,
            uuid=str(uuid),
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="s",
        async_callbacks=("reply", "error"),
    )
    def RequestPinCode(self, device, reply, error):
        self.ask(
            "pin",
            device,
            reply,
            error,
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="u",
        async_callbacks=("reply", "error"),
    )
    def RequestPasskey(self, device, reply, error):
        self.ask(
            "passkey",
            device,
            reply,
            error,
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="ouq",
        out_signature="",
    )
    def DisplayPasskey(self, device, passkey, entered):
        name, address = self.device_info(device)

        emit({
            "event": "display",
            "kind": "passkey",
            "name": name,
            "address": address,
            "code": "%06u" % int(passkey),
        })

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="os",
        out_signature="",
    )
    def DisplayPinCode(self, device, pincode):
        name, address = self.device_info(device)

        emit({
            "event": "display",
            "kind": "pin",
            "name": name,
            "address": address,
            "code": str(pincode),
        })

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="ou",
        out_signature="",
        async_callbacks=("reply", "error"),
    )
    def RequestConfirmation(self, device, passkey, reply, error):
        self.ask(
            "confirm",
            device,
            reply,
            error,
            code="%06u" % int(passkey),
        )

    @dbus.service.method(
        AGENT_IFACE,
        in_signature="o",
        out_signature="",
        async_callbacks=("reply", "error"),
    )
    def RequestAuthorization(self, device, reply, error):
        self.ask(
            "authorize",
            device,
            reply,
            error,
        )


    @dbus.service.method(
        AGENT_IFACE,
        in_signature="",
        out_signature="",
    )
    def Cancel(self):
        """Cancel all outstanding pairing requests."""

        for request_id, item in list(self.pending.items()):
            GLib.source_remove(item["timer"])

            try:
                item["error"](
                    Canceled("Pairing request canceled")
                )
            except dbus.DBusException:
                pass

            del self.pending[request_id]

        emit({"event": "cancel"})


# ---------------------------------------------------------------------------
# Main process
# ---------------------------------------------------------------------------

def main():

    # Make D-Bus use the GLib event loop.
    dbus.mainloop.glib.DBusGMainLoop(
        set_as_default=True
    )

    loop = GLib.MainLoop()

    registered = False

    try:
        bus = dbus.SystemBus()

        agent = Agent(bus, loop)

        manager = dbus.Interface(
            bus.get_object(BUS_NAME, "/org/bluez"),
            MANAGER_IFACE,
        )

        manager.RegisterAgent(
            AGENT_PATH,
            CAPABILITY,
        )
        registered = True

        manager.RequestDefaultAgent(
            AGENT_PATH,
        )

    except dbus.DBusException as exc:
        if registered:
            try:
                manager.UnregisterAgent(AGENT_PATH)
            except dbus.DBusException:
                pass

        message = exc.get_dbus_message()

        emit({
            "event": "error",
            "message": f"BlueZ not reachable: {message}",
        })

        print(
            "bt-agent.py: BlueZ is unavailable. "
            "Check whether bluetooth.service is running.",
            file=sys.stderr,
        )

        sys.exit(4)

    # -----------------------------------------------------------------------
    # Quickshell stdin handling
    # -----------------------------------------------------------------------

    input_buffer = bytearray()

    def on_stdin(fd, condition):

        if condition & GLib.IO_IN:

            # Use os.read rather than buffered sys.stdin.
            # This prevents multiple JSON lines being held in
            # Python's buffer while GLib waits for more input.
            chunk = os.read(fd, 4096)

            if not chunk:
                loop.quit()
                return False

            input_buffer.extend(chunk)

            while b"\n" in input_buffer:

                raw, _, remaining = bytes(
                    input_buffer
                ).partition(b"\n")

                input_buffer[:] = remaining

                try:
                    message = json.loads(
                        raw.decode("utf-8", "replace")
                    )

                    request_id = message.get("id")
                    accept = message.get("accept")
                    value = message.get("value", "")

                    # Reject malformed or unexpected protocol data.
                    if (
                        isinstance(request_id, bool)
                        or not isinstance(request_id, int)
                        or not isinstance(accept, bool)
                        or not isinstance(value, str)
                    ):
                        continue

                    agent.answer(
                        request_id,
                        accept,
                        value,
                    )

                except (
                    ValueError,
                    KeyError,
                    TypeError,
                    json.JSONDecodeError,
                ):
                    # Ignore malformed protocol messages.
                    continue

            return True

        # HUP / ERR: Quickshell has exited.
        loop.quit()
        return False

    GLib.io_add_watch(
        sys.stdin.fileno(),
        GLib.IO_IN | GLib.IO_HUP | GLib.IO_ERR,
        on_stdin,
    )

    emit({"event": "ready"})

    try:
        loop.run()

    finally:
        # Reject any outstanding requests when the helper exits.
        for request_id, item in list(agent.pending.items()):
            GLib.source_remove(item["timer"])

            try:
                item["error"](
                    Canceled("Bluetooth agent shutting down")
                )
            except dbus.DBusException:
                pass

            del agent.pending[request_id]

        try:
            manager.UnregisterAgent(AGENT_PATH)

        except dbus.DBusException:
            pass


if __name__ == "__main__":
    main()

