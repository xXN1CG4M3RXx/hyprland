# Hyprland Config

A clean, macOS-inspired Hyprland setup: tiling by default, a floating
terminal, wallpaper-driven window borders, and smooth spring animations.

## Structure

```
hyprland.lua          -> entry point (requires the modules below)
config/
  animations.lua      -> curves, springs, window/workspace animations
  autostart.lua       -> apps started with the compositor
  binds.lua           -> keybindings
  colors.lua          -> window border colors (wallpaper accent)
  decorations.lua     -> gaps, borders, rounding, blur, shadows
  dock.lua            -> dynamic monitor/panel handling
  environment.lua     -> env vars (UWSM handles most)
  inputs.lua          -> input + touchpad gestures
  misc.lua            -> layout, swallow, misc options
  monitors.lua        -> monitor layout
  variables.lua       -> shared variables (apps, workspaces)
  windowrules.lua     -> per-app window rules
  workspaces.lua      -> workspace rules
```

## Key behaviors

- **Tiling by default** — windows tile; the terminal (kitty) is the one
  floating exception (see `config/windowrules.lua`).
- **Borders follow the wallpaper** — `config/colors.lua` reads the accent
  color from the GTK CSS that [noctalia](https://noctalia.dev) generates
  from the current wallpaper, and shades it for active/inactive borders.
  Noctalia triggers a `hyprctl reload` on palette changes (see the
  `[hooks]` section in the noctalia config), so borders update
  automatically. Without noctalia, a neutral fallback palette is used.
- **Notch-bar alignment** — outer window gaps match the bar's side margins,
  so tiled windows line up with the top bar.

## Requirements

- Hyprland with Lua config support (0.5x+)
- [noctalia](https://noctalia.dev) for wallpaper-driven accent colors
  (optional — falls back to a neutral palette)

## Notes

- This is a Lua-based config (`hyprland.lua`), not `hyprland.conf`.
- `hyprctl reload` re-reads everything, including the wallpaper accent.
