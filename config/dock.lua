-- Dynamic built-in panel handling for docked / KVM setups.
--
-- Behaviour on laptops:
--   * external monitor(s) connected (e.g. via a KVM switch) AND lid closed
--       -> built-in panel disabled (turned off)
--   * lid open, or no external monitors connected
--       -> built-in panel enabled
--
-- Sleep behaviour on lid close is handled by systemd-logind, not Hyprland:
-- /etc/systemd/logind.conf -> HandleLidSwitch=suspend (on battery),
-- HandleLidSwitchExternalPower=ignore (stay awake when plugged in),
-- HandleLidSwitchDocked=ignore (stay awake when docked, e.g. KVM).
--
-- On desktops (no internal panel) everything in this file is an inert
-- no-op, so the same config can be synced to a PC.
--
-- Runs on config load (so hyprctl reload re-applies it) and reacts to
-- monitor add/remove events and the lid switch.

local INTERNAL      = LAPTOPMONITOR or "eDP-1"
local INTERNAL_SPEC = { mode = "1920x1200@60.0", position = "3840x0", scale = 1.5 }
local DEBUG         = false -- set to true to append state changes to /tmp/hypr_dock_debug.log

local function log(fmt, ...)
    if not DEBUG then return end
    local line = string.format(fmt, ...):gsub("'", "'\\''")
    hl.exec_cmd("sh -c \"echo '" .. os.date("%H:%M:%S ") .. line .. "' >> /tmp/hypr_dock_debug.log\"")
end

local function cmd_output(cmd)
    local handle = io.popen(cmd)
    if not handle then return nil end
    local output = handle:read("*a") or ""
    handle:close()
    return output
end

-- All monitors, including disabled ones: keeps detection working while the
-- internal panel itself is currently disabled.
local function all_monitors()
    local ok, monitors = pcall(hl.get_monitors, { all = true })
    if ok and type(monitors) == "table" and next(monitors) then
        return monitors
    end
    return hl.get_monitors() or {}
end

-- /proc/acpi/button/lid/<LID>/state contains "state: closed" / "state: open".
-- Treated as "open" when the file cannot be read (e.g. desktops).
local function lid_is_closed()
    local output = cmd_output("cat /proc/acpi/button/lid/*/state 2>/dev/null") or ""
    return output:find("state:%s*closed") ~= nil
end

local function has_lid()
    local output = cmd_output("ls /proc/acpi/button/lid/*/state 2>/dev/null") or ""
    return output ~= ""
end

local function has_external_monitors()
    for _, monitor in ipairs(all_monitors()) do
        -- Ignore the built-in panel, the transient FALLBACK output Hyprland
        -- creates while no real output exists, and disabled outputs.
        if monitor.name ~= INTERNAL
            and monitor.name ~= "FALLBACK"
            and not monitor.disabled
        then
            return true
        end
    end
    return false
end

local function set_internal(disabled)
    local spec = { output = INTERNAL, disabled = disabled }
    if not disabled then
        for key, value in pairs(INTERNAL_SPEC) do
            spec[key] = value
        end
    end
    hl.monitor(spec)
end

local function apply()
    local external = has_external_monitors()
    local closed   = lid_is_closed()
    local disable  = external and closed
    set_internal(disable)
    log("apply: external=%s lid_closed=%s internal_disabled=%s lid_raw='%s'",
        tostring(external), tostring(closed), tostring(disable),
        ((cmd_output("cat /proc/acpi/button/lid/*/state 2>/dev/null") or ""):gsub("%s+", " ")))
end

-- Lid switch binds only make sense on machines that have a lid
if has_lid() then
    hl.bind("switch:on:Lid Switch",  apply, { locked = true })
    hl.bind("switch:off:Lid Switch", apply, { locked = true })
end

-- React to (un)plugging monitors, e.g. switching the KVM
hl.on("monitor.added",   apply)
hl.on("monitor.removed", apply)

-- Apply once on load (also covers hyprctl reload)
apply()
