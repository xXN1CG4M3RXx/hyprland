-- Window border colors, derived from the noctalia wallpaper accent (Dec 2026)
--
-- Reads the accent from noctalia's generated GTK CSS and shades it for the
-- active/inactive borders, so window outlines follow the current wallpaper.
-- Falls back to a neutral palette when the file is missing.
--
-- Noctalia triggers `hyprctl reload` on palette changes via the [hooks]
-- section in ~/.config/noctalia/config.toml, so the borders update
-- automatically when you change the wallpaper.

local function read_accent()
    local home = os.getenv("HOME") or ""
    local f = io.open(home .. "/.config/gtk-3.0/noctalia.css", "r")
    if not f then return nil end
    local content = f:read("*a")
    f:close()
    return content:match("@define%-color accent_color%s+#(%x%x%x%x%x%x)")
end

local function shade(hex, factor)
    local r = math.floor(tonumber(hex:sub(1, 2), 16) * factor)
    local g = math.floor(tonumber(hex:sub(3, 4), 16) * factor)
    local b = math.floor(tonumber(hex:sub(5, 6), 16) * factor)
    return string.format("%02x%02x%02x", r, g, b)
end

local accent = read_accent()

if accent then
    CACHYLGREEN = "rgba(" .. accent .. "ff)"              -- active border (accent)
    CACHYDGREEN = "rgba(" .. shade(accent, 0.55) .. "ff)" -- gradient end (darker)
    CACHYLBLUE  = "rgba(" .. accent .. "cc)"              -- group border active
    CACHYDBLUE  = "rgba(" .. shade(accent, 0.55) .. "ff)" -- group border locked
    CACHYGRAY   = "rgba(" .. accent .. "40)"              -- inactive border (subtle accent)
else
    -- Neutral fallback (no noctalia css available)
    CACHYLGREEN = "rgba(f2f2f2ff)"
    CACHYDGREEN = "rgba(8a8a8aff)"
    CACHYLBLUE  = "rgba(ffffffcc)"
    CACHYDBLUE  = "rgba(1a1a1aff)"
    CACHYGRAY   = "rgba(3d3d3dff)"
end

CACHYMGREEN = "rgba(bdbdbdff)"
CACHYMBLUE  = "rgba(2a2a2aff)"
CACHYWHITE  = "rgba(ffffffff)"
CACHYGREY   = "rgba(ddddddff)"
