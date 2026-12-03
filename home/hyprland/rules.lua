-- MODUS window rules

-- XWayland compatibility:
-- prevent certain empty-class/title floating XWayland windows
-- from stealing focus.

hl.window_rule({
    name = "xwayland-empty-window-focus-fix",

    match = {
        class = "^$",
        title = "^$",
        xwayland = true,
        float = true,
        fullscreen = false,
        pin = false,
    },

    no_focus = true,
})

-- Fullscreen applications such as video players and presentations
-- should inhibit idle actions when an idle manager is configured.

hl.window_rule({
    name = "fullscreen-idle-inhibit",

    match = {
        class = ".*",
    },

    idle_inhibit = "fullscreen",
})