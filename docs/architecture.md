# Architecture

AETHER is built entirely from Omarchy's supported extension points, so an
`omarchy update` never overwrites it and nothing in `/usr/share/omarchy` is
modified.

```
aether_omarchy_theme/  (cloned to e.g. ~/aether)
├── theme/  ──symlink──▶ ~/.config/omarchy/themes/aether
│   ├── colors.toml        palette → Omarchy generates btop, browser, editors, alacritty/kitty/foot…
│   ├── shell.toml         omarchy-shell surfaces: bar, popups, notifications, menus, polkit, lock
│   ├── hyprland.lua       rounding, 1px gradient border, shadows, layer blur
│   ├── ghostty.conf       terminal palette
│   ├── icons.theme        Yaru-blue
│   ├── backgrounds/       desktop wallpaper(s)       ┐ rendered by
│   ├── lockscreen.png     lock wallpaper             │ scripts/generate-wallpapers.py
│   └── preview.png        theme-picker thumbnail     ┘
├── config/
│   ├── bar/aether.bar/            ┐
│   ├── workspaces/aether.workspaces│ symlinked into ~/.config/omarchy/plugins/
│   ├── media/aether.media/        │ and enabled as clones of the built-ins
│   ├── lockscreen/aether.lock/    ┘
│   ├── gtk/gtk-{3,4}.0.css        linked to ~/.config/gtk-*/gtk.css by the hook
│   ├── hooks/aether-theme-set     copied to ~/.config/omarchy/hooks/theme-set.d/aether
│   └── shell/                     aether-pre.bash, aether-post.bash, starship.toml
└── scripts/generate-wallpapers.py
```

## How each layer is applied

**Theme.** `omarchy theme set aether` copies `theme/` into
`~/.local/state/omarchy/current/theme/`, fills in any app config the theme
does not ship from Omarchy's templates, pushes `colors.toml`/`shell.toml` to
the running shell, reloads Hyprland, restarts terminals and sets the
wallpaper. Edits under `theme/` therefore need `omarchy theme set aether`.

**Shell plugins.** omarchy-shell (Quickshell) loads user plugins from
`~/.config/omarchy/plugins/<id>/`. Each AETHER plugin declares
`"omarchy": { "clonedFrom": "omarchy.<x>" }`, which makes the shell route the
built-in id (IPC targets, service lookups) to the clone once it is enabled,
and disables the original. Switching back is `omarchy plugin enable omarchy.<x>`.

- `aether.bar` — Omarchy's bar engine (synced with 4.5) with the bar strip
  inset from the screen edges, a rounded surface, hairline border and top
  sheen. Since 4.5 the bar window spans its screen and only the strip is
  drawn and takes input, so the inset is on `barStrip`; the exclusive zone
  and the published bar size include the gap. Radius follows `decoration:rounding`.
- `aether.workspaces` — Omarchy 4.5's per-monitor workspace logic (each
  monitor owns 1–10 as a block of ten) with AETHER's pill/dots/numbers view.
  Event-driven via `Quickshell.Hyprland`; registers the `omarchy.workspaces`
  IPC target the layout commands refresh.
- `aether.media` — a new `BarWidget.qml` that reads MPRIS directly via
  `Quickshell.Services.Mpris`, plus Omarchy's media `Service.qml` and
  `MediaModel.js` unchanged (media keys, OSD, `media` IPC). The widget cannot
  use that service: a replacement bar gives third-party widgets a service-less
  API (see below). It exposes `open()`/`close()`/`opened`, the contract 4.5's
  bar uses for panel hotkeys and `omarchy-shell shell toggle aether.media`.
- `aether.lock` — Omarchy's lock `Service.qml` and `FingerprintModel.js`
  (PAM, fingerprint, `WlSessionLock`) unchanged, plus a new `LockView.qml`.

**Replacement-bar trust model.** Omarchy treats any bar other than its own
as untrusted. First-party widgets inside it still get proxies for the idle,
night-light, notification and media services, but third-party widgets get
an API without services. AETHER's own widgets therefore talk to Hyprland,
MPRIS and UPower directly.

**Theme hook.** Omarchy runs `~/.config/omarchy/hooks/theme-set.d/*` after
every theme change. AETHER's hook links the GTK CSS and sets the cursor only
when the theme is `aether`, and undoes exactly that otherwise — so other
themes are never tinted cyan.

**Theme keybindings and terminal opacity.** `theme/hyprland.lua` also sets
Ghostty's window opacity (1.0 focused / 0.97 unfocused; translucency comes
from Ghostty's own `background-opacity`) and AETHER's Super + Ctrl + Alt
shortcuts. Both live in the theme, so they exist only while AETHER is active.
Omarchy 4.5 loads the theme after its defaults (`default/hypr/windows.lua`
tags terminals and makes them transparent) and before the user's files and
the Window Transparency toggles, so personal choices still win.

**Personal config edits.** Small, marked edits that must live in personal
files because those load after the theme:

| File | Edit | Marker |
|---|---|---|
| `~/.config/hypr/looknfeel.lua` | personal `rounding` → 14 | `-- AETHER` / `-- AETHER-ORIG:` |
| `~/.config/ghostty/config` | `background-opacity = 0.94` | `# >>> AETHER >>>` block |
| `~/.bashrc` | source `aether-pre.bash` before Omarchy's rc, `aether-post.bash` at the end | `# >>> AETHER (pre/post) >>>` blocks |
| `~/.local/bin/aether` | link to `bin/aether` | symlink into the repo |

Installs made before Omarchy 4.5 also edited Ghostty's window rule in
`~/.config/hypr/hyprland.lua`; `install.sh` now puts that line back.
`uninstall.sh` reverses everything by marker, leaving your other edits alone.

**Shell aliases.** `aether-post.bash` sources `config/shell/aliases.bash`
(AETHER's aliases, only for names not already taken) and then
`config/shell/user-aliases.bash`, the user's own aliases. `aether aliases
import` copies `alias` lines from `~/.bashrc` and `~/.bash_aliases` into that
file's managed block; `aether aliases push` checks it for personal data,
commits only that file and pushes after confirmation.

## Runtime cost

No daemons or timers are added. Bar widgets react to Hyprland/MPRIS/UPower
signals. The only timers are the media panel's 1s position refresh (only
while the panel is open and playing) and the lock screen's opacity
"breathing" (only while the lock is visible). Blur is limited to the bar,
notifications and OSD via `ignore_alpha`.
