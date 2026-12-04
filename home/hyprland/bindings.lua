
-- HJKL + arrow navigation

local mainMod = "SUPER"

local terminal = "ghostty"
local fileManager = "nautilus"
local browser = "brave-origin"

-- Call a function on a Quickshell IPC target.
local function qs(target, fn)
    return hl.dsp.exec_cmd("qs ipc call " .. target .. " " .. fn)
end

-------------------------------------------------------------------------------
-- Applications
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + Return",
    hl.dsp.exec_cmd(terminal)
)

hl.bind(
    mainMod .. " + SHIFT + F",
    hl.dsp.exec_cmd(fileManager .. " --new-window")
)

hl.bind(
    mainMod .. " + SHIFT + B",
    hl.dsp.exec_cmd(browser)
)

hl.bind(
    mainMod .. " + SHIFT + R",
    hl.dsp.reload_config()
)

-------------------------------------------------------------------------------
-- Quickshell
-------------------------------------------------------------------------------

-- Application launcher.
hl.bind(
    mainMod .. " + Space",
    qs("launcher", "toggle")
)

-- Power menu.
hl.bind(
    mainMod .. " + Escape",
    qs("launcher", "power")
)

-- Toggle the Quickshell bar.
hl.bind(
    mainMod .. " + SHIFT + Space",
    qs("bar", "toggle")
)

-------------------------------------------------------------------------------
-- Window management
-------------------------------------------------------------------------------

-- Close active window.
hl.bind(
    mainMod .. " + Q",
    hl.dsp.window.close()
)

-- Toggle floating.
hl.bind(
    mainMod .. " + T",
    hl.dsp.window.float({ action = "toggle" })
)

-- Toggle fullscreen.
hl.bind(
    mainMod .. " + F",
    hl.dsp.window.fullscreen({
        mode = "fullscreen",
        action = "toggle",
    })
)

-- Toggle Dwindle split direction.
hl.bind(
    mainMod .. " + code:51",
    hl.dsp.layout("togglesplit")
)

-------------------------------------------------------------------------------
-- Focus navigation
-------------------------------------------------------------------------------

local directions = {
    left = "l",
    right = "r",
    up = "u",
    down = "d",
}

-- Arrow keys.
for key, direction in pairs(directions) do
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ direction = direction })
    )
end

-- Vim-style navigation.
local vimDirections = {
    H = "l",
    L = "r",
    K = "u",
    J = "d",
}

for key, direction in pairs(vimDirections) do
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ direction = direction })
    )
end

-------------------------------------------------------------------------------
-- Move windows
-------------------------------------------------------------------------------

-- HJKL.
for key, direction in pairs(vimDirections) do
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.swap({ direction = direction })
    )
end

-- Arrow keys.
for key, direction in pairs(directions) do
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.swap({ direction = direction })
    )
end

-------------------------------------------------------------------------------
-- Resize windows
-------------------------------------------------------------------------------

-- US keyboard keycodes:
-- code:20 = minus
-- code:21 = equal

hl.bind(
    mainMod .. " + code:20",
    hl.dsp.window.resize({
        x = -100,
        y = 0,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + code:21",
    hl.dsp.window.resize({
        x = 100,
        y = 0,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + SHIFT + code:20",
    hl.dsp.window.resize({
        x = 0,
        y = -100,
        relative = true,
    })
)

hl.bind(
    mainMod .. " + SHIFT + code:21",
    hl.dsp.window.resize({
        x = 0,
        y = 100,
        relative = true,
    })
)

-------------------------------------------------------------------------------
-- ALT + TAB window cycling
-------------------------------------------------------------------------------

-- Both dispatchers must execute for one keypress.
hl.bind("ALT + TAB", function()
    hl.dispatch(hl.dsp.window.cycle_next())

    hl.dispatch(
        hl.dsp.window.alter_zorder({
            mode = "top",
        })
    )
end)

hl.bind("ALT + SHIFT + TAB", function()
    hl.dispatch(
        hl.dsp.window.cycle_next({
            next = false,
        })
    )

    hl.dispatch(
        hl.dsp.window.alter_zorder({
            mode = "top",
        })
    )
end)

-------------------------------------------------------------------------------
-- Workspaces 1-10
-------------------------------------------------------------------------------

for i = 1, 10 do
    local key = "code:" .. tostring(i + 9)

    -- Switch workspace.
    hl.bind(
        mainMod .. " + " .. key,
        hl.dsp.focus({ workspace = i })
    )

    -- Move active window to workspace.
    hl.bind(
        mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i })
    )
end

-------------------------------------------------------------------------------
-- Relative workspace navigation
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + TAB",
    hl.dsp.focus({ workspace = "m+1" })
)

hl.bind(
    mainMod .. " + SHIFT + TAB",
    hl.dsp.focus({ workspace = "m-1" })
)

hl.bind(
    mainMod .. " + mouse_down",
    hl.dsp.focus({ workspace = "m+1" })
)

hl.bind(
    mainMod .. " + mouse_up",
    hl.dsp.focus({ workspace = "m-1" })
)

-------------------------------------------------------------------------------
-- Mouse window management
-------------------------------------------------------------------------------

hl.bind(
    mainMod .. " + mouse:272",
    hl.dsp.window.drag(),
    { mouse = true }
)

hl.bind(
    mainMod .. " + mouse:273",
    hl.dsp.window.resize(),
    { mouse = true }
)

-------------------------------------------------------------------------------
-- Volume controls
-------------------------------------------------------------------------------

-- wpctl is provided by the PipeWire/WirePlumber audio stack.
-- Keep hardware keys usable while the screen is locked.

hl.bind(
    "XF86AudioRaiseVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"
    ),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioLowerVolume",
    hl.dsp.exec_cmd(
        "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"
    ),
    { locked = true, repeating = true }
)

hl.bind(
    "XF86AudioMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"
    ),
    { locked = true }
)

hl.bind(
    "XF86AudioMicMute",
    hl.dsp.exec_cmd(
        "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"
    ),
    { locked = true }
)
