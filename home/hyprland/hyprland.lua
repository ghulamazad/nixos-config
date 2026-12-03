-- MODUS Hyprland configuration
-- Hyprland 0.57.2
--
-- Hyprland owns window management.
-- User applications and desktop services are managed separately.

local config_home = os.getenv("XDG_CONFIG_HOME")
    or ((os.getenv("HOME") or "") .. "/.config")

package.path = config_home .. "/hypr/?.lua;" .. package.path

require("env")
require("monitors")
require("input")
require("looknfeel")
require("rules")
require("bindings")
require("autostart")

-- Optional machine-specific configuration.
pcall(require, "local")