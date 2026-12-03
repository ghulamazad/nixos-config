-- MODUS visual configuration
-- Charcoal + muted sage

hl.config({
    general = {
        gaps_in = 5,
        gaps_out = 10,

        border_size = 2,

        col = {
            active_border = {
                colors = {
                    "rgba(A3B18AFF)",
                    "rgba(C2D0A9FF)",
                },
                angle = 45,
            },

            inactive_border = "rgba(414941CC)",
        },

        resize_on_border = true,
        allow_tearing = false,

        layout = "dwindle",
    },

    decoration = {
        rounding = 4,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = false,
        },

        blur = {
            enabled = false,
        },
    },

    dwindle = {
        preserve_split = true,
    },

    animations = {
        enabled = true,
    },

    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
    },
})

-- Animation curves

hl.curve("modusEase", {
    type = "bezier",
    points = {
        { 0.23, 1 },
        { 0.32, 1 },
    },
})

hl.curve("modusLinear", {
    type = "bezier",
    points = {
        { 0, 0 },
        { 1, 1 },
    },
})

hl.curve("modusQuick", {
    type = "bezier",
    points = {
        { 0.15, 0 },
        { 0.1, 1 },
    },
})

-- Animation definitions

hl.animation({
    leaf = "global",
    enabled = true,
    speed = 10,
    bezier = "default",
})

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 5,
    bezier = "modusEase",
})

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 4,
    bezier = "modusEase",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 4,
    bezier = "modusEase",
    style = "popin 85%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 2,
    bezier = "modusLinear",
    style = "popin 85%",
})

hl.animation({
    leaf = "fadeIn",
    enabled = true,
    speed = 2,
    bezier = "modusEase",
})

hl.animation({
    leaf = "fadeOut",
    enabled = true,
    speed = 2,
    bezier = "modusLinear",
})

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3,
    bezier = "modusQuick",
})

hl.animation({
    leaf = "layers",
    enabled = true,
    speed = 4,
    bezier = "modusEase",
})

hl.animation({
    leaf = "layersIn",
    enabled = true,
    speed = 4,
    bezier = "modusEase",
    style = "fade",
})

hl.animation({
    leaf = "layersOut",
    enabled = true,
    speed = 2,
    bezier = "modusLinear",
    style = "fade",
})

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 3,
    bezier = "modusEase",
    style = "fade",
})