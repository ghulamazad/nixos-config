//@ pragma UseQApplication
// Entry point of the Quickshell shell: wallpaper, top bar, the bar's dropdown
// panels, launcher and notification popups. Nothing else. Hyprland does all window management;
// If this process crashes, Hyprland keeps running, but the shell UI disappears.
// Restart manually with: systemctl --user restart quickshell.service
//
// `UseQApplication` is required for the tray's native right-click menus.
import Quickshell
import Quickshell.Io
import qs.launcher
import qs.modules
import qs.notifications
import qs.services

ShellRoot {
    Wallpaper {}
    Bar {}
    Launcher {}
    WifiPanel {}
    BluetoothPanel {}
    SoundPanel {}
    DisplayPanel {}
    SystemPanel {}
    BatteryPanel {}
    ClockPanel {}
    NotificationPopups {}

    // `qs ipc call <target> <function>` is how the Hyprland keybindings in
    // hypr/bindings.lua reach the shell. These names must match that file.
    IpcHandler {
        target: "launcher"
        function toggle(): void { UIState.toggleLauncher("apps"); }
        function power(): void { UIState.toggleLauncher("power"); }
    }

    IpcHandler {
        target: "bar"
        function toggle(): void { UIState.barVisible = !UIState.barVisible; }
    }
}
