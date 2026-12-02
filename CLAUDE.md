# AETHER — context for Claude sessions

AETHER is a complete dark desktop theme for **Omarchy** (Arch Linux + Hyprland
with Lua config + omarchy-shell/Quickshell): an Omarchy theme plus four shell
plugins, GTK CSS, a bash prompt setup and generated wallpapers. Design
direction: obsidian glass, electric cyan `#55D6FF`, a little violet `#9B8CFF`,
hairline borders `#263544`. Calm and restrained, not neon. Full token table in
`README.md`. How the pieces fit together is in `docs/architecture.md`.

The local clone lives at `~/Projects/aether` and is **live**: `~/.config` symlinks
into it, so don't move or delete it without `./uninstall.sh` first.
Remote: https://github.com/sajjadislam523/aether_omarchy_theme (public).

## Layout

| Path | What | Applied by |
|---|---|---|
| `theme/` | Omarchy theme: `colors.toml`, `shell.toml`, `hyprland.lua`, `ghostty.conf`, `icons.theme` | **copied** on apply: `omarchy theme set aether` |
| `config/bar/aether.bar/` | floating bar (Omarchy 4.5 bar + inset/rounded `barStrip`); every other file in it is Omarchy's, unchanged | symlink → `omarchy restart shell` |
| `config/workspaces/aether.workspaces/` | workspace pill/dots on 4.5's per-monitor workspace logic | same |
| `config/media/aether.media/` | MPRIS media widget + panel (`BarWidget.qml`); `Service.qml` + `MediaModel.js` are Omarchy's, unchanged | same |
| `config/lockscreen/aether.lock/` | lock screen view (`LockView.qml`); `Service.qml` + `FingerprintModel.js` are Omarchy's, **unchanged** | same |
| `config/gtk/`, `config/hooks/aether-theme-set` | GTK CSS + cursor, linked only while the theme is `aether` | theme-set hook |
| `config/shell/` | `aether-pre.bash` (STARSHIP_CONFIG + ble.sh), `aether-post.bash` (aliases, ble faces, attach), `aliases.bash` (AETHER's, only free names), `user-aliases.bash` (the user's, synced by `aether aliases`), `starship.toml` | new terminal |
| `bin/aether` | CLI: `update`, `doctor`, `restart`, `lock-preview`, `log`, `aliases import/status/edit/push/sync`; linked to `~/.local/bin/aether` | install.sh |
| `scripts/generate-wallpapers.py` | procedural wallpapers → `theme/backgrounds/`, `theme/lockscreen.png`, `theme/preview.png` (gitignored) | `omarchy theme set aether` |
| `install.sh` / `uninstall.sh` / `backup.sh` / `restore.sh` | lifecycle; `backup/` is gitignored and holds the user's real configs | — |

## Applying and checking changes

- `theme/*` → `omarchy theme set aether` (the theme dir is copied to
  `~/.local/state/omarchy/current/theme/`; editing the repo alone does nothing).
- `config/*/aether.*` QML → `omarchy restart shell`. The shell's hot-reload
  watcher does **not** follow the plugin symlinks.
- Hyprland → `hyprctl reload && hyprctl configerrors` (must print nothing).
- Shell log: `journalctl --user -t omarchy-shell --since "-10s" | grep -v DEBUG`.
  Expected noise: `@plugins/bar/Bar.qml[1185]` handler-shadowed warning,
  portal registration warning, `Cannot open .../.face` (no avatar set).
- Lock screen: `omarchy-shell lock preview` then `omarchy-shell lock hidePreview`.
  **Never lock the session for real during testing**; the user must type the password.
- Visual checks: `grim -g "x,y wxh" <scratchpad>/file.png` and look at it.
- After changing install/uninstall: run `./uninstall.sh && ./install.sh` and
  diff the personal files against `backup/<oldest>/files/` (they must match byte-for-byte).

## Rules

- Load the `omarchy` skill before touching Hyprland/shell/theme config.
- **Never edit `/usr/share/omarchy/`** (package-owned). Reading it is how you learn APIs.
- `config/lockscreen/aether.lock/Service.qml` and `FingerprintModel.js` must stay identical to
  `/usr/share/omarchy/shell/plugins/lock/` (PAM/fingerprint/session
  lock). `aether doctor` checks this, and the media service, against the installed Omarchy. Only `LockView.qml` is ours, and it must keep every property, signal
  and the `passwordInput` TextInput behaviour the service relies on.
- Edits to personal files are marked so uninstall can reverse them:
  `-- AETHER` / `-- AETHER-ORIG: <original line>` in Lua, `# >>> AETHER … >>>`
  blocks in `.bashrc` and Ghostty config. Keep install and uninstall symmetric.
- Never overwrite a file AETHER didn't create (`link()` in install.sh refuses).
- Don't commit `backup/`, rendered wallpapers, or anything personal. Scan before
  committing: `git grep -n -I -E "/home/|$(whoami)|token|secret"`.
- Commit locally when work is done; **ask before `git push`**. Add a line to the
  `## Unreleased` section of `CHANGELOG.md` for user-visible changes.

## Gotchas learned the hard way

- **Replacement-bar trust model:** `aether.bar` is a third-party bar, so
  third-party widgets inside it get a *service-less* API.
  `bar.shell.firstPartyServiceFor(...)` returns null for them. AETHER widgets
  read Quickshell services directly (`Quickshell.Services.Mpris`,
  `Quickshell.Hyprland`, `Quickshell.Services.UPower`). First-party Omarchy
  widgets in the bar still get proxies, so they keep working.
- Clones replace built-ins through `"omarchy": { "clonedFrom": "omarchy.<x>" }`
  plus `omarchy plugin enable <id>`. Switch back with
  `omarchy plugin enable omarchy.<x>`, or `omarchy bar use <id>` / `omarchy bar reset` for bars.
- Qt `formatTime(d, "h")` is 24-hour unless `AP` is in the same format string.
  The lock clock computes the 12-hour hour itself (`use24h` property toggles it).
- `decoration:rounding` drives `Style.cornerRadius` for the whole shell. The
  personal `~/.config/hypr/looknfeel.lua` loads *after* the theme, so a
  personal rounding wins (install.sh rewrites it with markers).
- Hyprland Lua uses snake_case rule fields (`hl.layer_rule({ …, blur = true, ignore_alpha = 0.3 })`).
- Relative workspace dispatch: `hyprctl dispatch 'hl.dsp.focus({ workspace = "e+1" })'`.
- MPRIS position isn't pushed. The media panel polls `positionChanged()` once a
  second only while open and playing. Keep everything else event-driven.
- Testing media silently: `ffmpeg -f lavfi -i anullsrc=r=44100:cl=stereo -t 240 -metadata title=… x.ogg`,
  then `mpv --ao=null --no-video --no-terminal x.ogg`. Stop it with
  `kill $(pgrep -x mpv)`. **Not** `pkill -f '<pattern>'`, which matches the
  calling shell's own command line and kills it.
- Typing into a demo terminal: `wtype`, only after checking
  `hyprctl activewindow` is the demo window. Keystrokes go to whatever is focused.
- **Ghostty + ble.sh double prompt:** Ghostty's bash hook prints OSC `133;A`
  (fresh-line + prompt start) from PROMPT_COMMAND. On the *first* prompt
  ble.sh has already drawn the two-line prompt by then, so the fresh-line
  moved the cursor and the next redraw duplicated `┌─ ~`.
  `aether-post.bash` patches `__ghostty_precmd` to emit `133;P;k=i` instead.
  Ghostty defines that function only *after* `~/.bashrc`, hence the patch
  runs from a PROMPT_COMMAND entry queued ahead of `__ghostty_hook`. To
  reproduce Ghostty's startup in a recordable pty:
  `env TERM=xterm-ghostty GHOSTTY_BASH_INJECT=1 ENV=/usr/share/ghostty/shell-integration/bash/ghostty.bash script -q -c "bash --posix" log`.
- **Clocks after suspend:** QML Timers/`SystemClock` use the monotonic clock,
  which stops during sleep, so minute ticks fire late after resume. The
  system time itself is fine (RTC restored by the kernel). `aether.bar` runs
  `gdbus monitor` on `org.freedesktop.login1` and calls
  `omarchy-shell -q omarchy.clock refresh` on `PrepareForSleep (false,)`.
  `LockView` uses `SystemClock.Seconds`, enabled only while shown.
- Omarchy also ships an unrelated pacman package/app called `aether` (a
  wallpaper-to-theme generator). Different thing, same name.

## Screenshots (`docs/screenshots/`)

Take them on an empty workspace (7/8) with demo content only. Nothing personal:
no browser tab titles in the media widget or player list (use the silent mpv
track), no `ls -l` usernames (use `eza --icons`). The lock screen shows the
login name, which the user approved. Delete raw captures from the scratchpad afterwards.

## About the user's setup

- Shell is **bash** (ble.sh for autosuggestions, not zsh plugins). Terminal is
  Ghostty with **font size 8; never enlarge it**.
- Laptop panel 1366×768 at scale 1. Keep the bar uncrowded. The layout
  (clock centered, media at the start of the right section) was kept on purpose.
- Spotify opens with `Super + Shift + M` (Omarchy default binding). The user is
  happy with the generic MPRIS widget as is.
- Previous bar before AETHER: `<username>.bar` in `~/.config/omarchy/plugins/`
  (uninstall switches back to it). Old Spotify-only module:
  `~/.config/omarchy/bar/modules/spotify.qml`.

## Keeping up with Omarchy updates

Last synced with **Omarchy 4.5.0** (`SYNCED_OMARCHY` in `bin/aether`; bump it
after a re-sync). The cloned files (`aether.bar/` and its widgets, the lock and
media `Service.qml`/`*.js`, the workspaces logic) drift after `omarchy update`;
`aether doctor` flags the service files. To re-sync, copy
`/usr/share/omarchy/shell/plugins/{bar,lock,services/media}/` over the clones
(keep AETHER's `manifest.json` files), then re-apply AETHER's edits:

- `Bar.qml`: the `float*` properties after `barSize`; `+ root.floatEdgeGap` in
  `screenBarSizes` and `exclusiveZone`; the inset `x/y/width/height` of
  `barStrip` and its `barSurface` rectangle (radius, border, sheen); the
  `resumeWatch` gdbus Process before `component BarPanel`. Search for `AETHER`.
- `LockView.qml`: carry over new properties/signals the service sets on
  `LockView {}` (a missing one breaks the lock screen) and behaviour fixes
  from upstream's `plugins/lock/LockView.qml`.
- `aether.workspaces/Workspaces.qml`: the logic half mirrors upstream's
  `bar/widgets/Workspaces.qml`; the view half is AETHER's.
- `aether.media/BarWidget.qml` is AETHER's own; keep its `open/close/opened`
  panel contract in step with what `Bar.qml`'s `findPanelWidget` requires.

Then restart the shell and re-check (`aether doctor`, lock preview, media panel).
