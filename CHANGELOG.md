# Changelog

## Unreleased

- **Omarchy 4.5 support.** AETHER's copies of Omarchy's shell files were
  still from 4.0 and fell behind after the update:
  - Lock screen: Omarchy's 4.5 lock service (fingerprint retries, sleep
    handling, video wallpapers) with `LockView` updated to match. Held keys
    no longer flood the password field after waking, typing works again
    after a VT switch, a broken fingerprint reader is shown as such, and
    the texts follow the system language.
  - Media: Omarchy's 4.5 media service, so media keys reach it through 4.5's
    shell shortcuts. The media panel is now a real bar panel: it opens with
    `Super + Ctrl + 1` (first panel on the right) and
    `omarchy-shell shell toggle aether.media`.
  - Bar: rebuilt on 4.5's bar (glassy mode, dock, minimize, per-monitor
    workspaces, notch handling) with AETHER's floating rounded strip on top.
  - Workspaces: per-monitor workspaces like 4.5; the active workspace shows
    its layout glyph when it isn't plain tiling, and clicking it cycles the
    layout like `Super + L`.
- Ghostty's window opacity moved from your `~/.config/hypr/hyprland.lua` into
  the theme, using 4.5's terminal handling. Reinstalling puts your original
  line back. The Window Transparency setting and `Super + Backspace` work on
  terminals again.
- AETHER shortcuts (`Super + Ctrl + Alt` + M/P/[/]/L/S/H): media panel,
  play/pause, previous/next, lock-screen preview, restart shell, health check.
- New `aether` command: `update`, `doctor`, `restart`, `lock-preview`, `log`,
  and `aliases` to sync your own aliases to the repo on GitHub with a privacy
  check. It also has `aether-*` aliases.
- Everyday aliases for new terminals (`ll`, `gs`, `gl`, `cat` → `bat`,
  `mkcd`, …), only where the name is free.

- Clocks are correct the instant the laptop wakes. QML timers run on the
  monotonic clock, which stops during suspend, so the bar and lock-screen
  clocks showed the pre-sleep time for up to a minute. The bar now refreshes
  on logind's wake-up signal (event-driven `gdbus monitor`). The lock clock
  ticks each second while it is showing.
- Media panel is now a central control panel: one card per open media source,
  each with its own ◀ ❚❚ ▶ and seekable progress; "N sources · N playing"
  summary, Pause all, and Open Spotify when it isn't running. The bar shows
  only what is currently playing (+N badge when several play).
- Popups are 98% opaque (was 94%) so text behind them doesn't show through.
- Keep the AETHER cursor after a reboot. The theme-set hook only switched it
  for the running session, so Hyprland started on "default" at the next login
  and synced that back into gsettings. `theme/hyprland.lua` now sets
  `XCURSOR_THEME`.
- Fix the first prompt line ("┌─ ~") appearing twice in new Ghostty windows.
  Ghostty's prompt hook did a fresh-line after ble.sh had already drawn the
  first prompt. Under ble.sh it now uses Ghostty's no-fresh-line marker.
- README screenshots: desktop, terminal, lock screen, media panel,
  notification (`docs/screenshots/`).
- Lock screen clock uses 12-hour time with a small AM/PM. Set `use24h: true`
  near the top of `config/lockscreen/aether.lock/LockView.qml` for 24-hour.

## 0.1.0 — 2026-10-05

Initial release.

- Omarchy theme `aether`: palette, shell surface tokens, Hyprland borders,
  rounding, shadows and layer blur, Ghostty palette.
- Shell plugins:
  - `aether.bar`: floating glass bar.
  - `aether.workspaces`: cyan pill for the active workspace, dots or numbers
    for the rest.
  - `aether.media`: MPRIS controller with a panel. It reads MPRIS directly,
    because a replacement bar cannot reach Omarchy's media service. It
    follows the pinned player, then whatever is playing (Spotify first), then
    the one that played last.
  - `aether.lock`: cinematic lock view with radial atmosphere glows.
    Omarchy's authentication service is unchanged.
- GTK 3/4 + libadwaita overrides and cursor, applied by a theme-set hook only
  while AETHER is active.
- Bash: ble.sh autosuggestions/highlighting and a compact Starship prompt.
  Works wherever the repo is cloned.
- Procedural "Obsidian Horizon" desktop and lock wallpapers.
- `install.sh`, `uninstall.sh`, `backup.sh`, `restore.sh`. The uninstall →
  reinstall round trip restores personal config files byte-for-byte.
