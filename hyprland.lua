-- CachyOS Hyprland Configuration

require("config.animations")
require("config.autostart")
require("config.colors")
require("config.decorations")
require("config.variables")
require("config.environment")
require("config.inputs")
require("config.binds")
require("config.misc")
require("config.monitors")
require("config.dock")
require("config.windowrules")
require("config.workspaces")

-- Make all windows float by default
hl.window_rule({
  match = {
    class = ".*"
  },
  float = true
})

