-- AETHER — Hyprland surfaces. Loaded only while the AETHER theme is active
-- (before ~/.config/hypr/*, so personal settings there still win).

-- Cursor at login. The theme-set hook only switches it live; without this,
-- Hyprland starts on "default" and syncs that back into gsettings.
hl.env("XCURSOR_THEME", "capitaine-cursors-light")

local active_border_color ={ colors = { "rgba(55d6ffcc)", "rgba(9b8cff80)" }, angle = 45 }
local inactive_border_color = "rgba(263544aa)"

hl.config({
  general = {
    border_size = 1,
    col = {
      active_border = active_border_color,
      inactive_border = inactive_border_color,
    },
  },

  decoration = {
    rounding = 14,
    -- Soft and wide rather than heavy.
    shadow = {
      enabled = true,
      range = 22,
      render_power = 3,
      color = "rgba(02040a88)",
      color_inactive = "rgba(02040a55)",
    },
    blur = {
      enabled = true,
      size = 6,
      passes = 2,
      vibrancy = 0.12,
    },
  },

  group = {
    col = {
      border_active = active_border_color,
      border_inactive = inactive_border_color,
    },
  },
})

-- Ghostty: translucency comes from Ghostty's own background-opacity (0.94,
-- set by install.sh), which keeps the text crisp, so Hyprland leaves the
-- focused terminal solid and only dims unfocused ones a touch. Omarchy 4.5
-- opts terminals in to its standard transparency in default/hypr/windows.lua,
-- which loads before this theme file. The Window Transparency setting
-- (opaque / glassy) and Super + Backspace still win: they load after the theme.
o.window("com.mitchellh.ghostty", { opacity = "1.0 0.97" })

-- Frosted glass behind the floating bar and notification cards. ignore_alpha
-- keeps the blur inside the visible (rounded) shape.
hl.layer_rule({ match = { namespace = "^(omarchy-bar|omarchy-notifications|omarchy-osd)$" }, blur = true, ignore_alpha = 0.3 })

-- AETHER shortcuts: Super + Ctrl + Alt + <key>, all free in Omarchy 4.5's
-- defaults. They exist only while AETHER is the active theme and are listed
-- in the keybindings menu (Super + K). Personal bindings in
-- ~/.config/hypr/bindings.lua load later; replace one with o.rebind there.
local aether = (os.getenv("HOME") or "") .. "/.local/bin/aether"

o.bind("SUPER + CTRL + ALT + M", "AETHER: media panel", { panel = "aether.media" })
o.bind("SUPER + CTRL + ALT + P", "AETHER: play / pause", { ipc = "media.playPause" })
o.bind("SUPER + CTRL + ALT + bracketleft", "AETHER: previous track", { ipc = "media.previous" })
o.bind("SUPER + CTRL + ALT + bracketright", "AETHER: next track", { ipc = "media.next" })
o.bind("SUPER + CTRL + ALT + L", "AETHER: preview lock screen", "omarchy-shell lock preview")
o.bind("SUPER + CTRL + ALT + S", "AETHER: restart shell", "omarchy restart shell")
o.bind("SUPER + CTRL + ALT + H", "AETHER: health check", "omarchy-launch-tui --app-id=TUI.float " .. aether .. " doctor --wait")
