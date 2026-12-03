-- Environment variables

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

-- Prefer native Wayland for Qt applications,
-- with X11 fallback when required.
hl.env("QT_QPA_PLATFORM", "wayland;xcb")