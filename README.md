# My Hyprland Config

## What you will find

```markdown
/hyprland.lua -> Main Config file
/config/ -> Subfolder of different configs (for cleaner structure)
    /config/animations.lua -> config for all animation related settings
    /config/autostart.lua -> all autostart applications are defined here
    /config/binds.lua -> all keybinds are set here
    /config/colors.lua -> color theme definitions
    /config/decorations.lua -> basic decoration settings
    /config/dock.lua -> built-in panel on/off for docked (KVM) + lid state (laptop only)
    /config/environment.lua -> main environment settings
    /config/inputs.lua -> touchpad configuration (laptop)
    /config/misc.lua -> miscellanious settings
    /config/monitors.lua -> monitor settings (layout, resolution, refreshrate etc.)
    /config/variables.lua -> definitions for config wide variables
    /config/windowrules.lua -> rules for window behaviour (floating/tiling etc.)
    /config/workspaces.lua -> workspace settigns
```

## System settings (laptop, outside this repo)

Lid close behaviour lives in systemd-logind, not in the Hyprland config
(`/etc/systemd/logind.conf`, under `[Login]`):

```ini
HandleLidSwitch=suspend              # sleep on lid close when on battery
HandleLidSwitchExternalPower=ignore  # stay awake on lid close when plugged in
HandleLidSwitchDocked=ignore         # stay awake on lid close when docked (KVM)
```

Restart with `sudo systemctl restart systemd-logind` after editing.
The desktop has no lid, so nothing to configure there.
