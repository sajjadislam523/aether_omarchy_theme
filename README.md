# AETHER

**Obsidian glass · electric cyan · a little violet · floating surfaces.**

A desktop theme for Omarchy — [sajjadislam523/aether_omarchy_theme](https://github.com/sajjadislam523/aether_omarchy_theme)

AETHER is a complete dark desktop theme for [Omarchy](https://omarchy.org)
(Arch Linux + Hyprland + omarchy-shell). It aims for something calm, precise
and cinematic rather than neon: near-black surfaces, a single cyan accent,
violet used sparingly, hairline borders and soft depth.

| Component | What AETHER does | Implemented with |
|---|---|---|
| Palette | One token set used everywhere | `theme/colors.toml`, `theme/shell.toml` |
| Top bar | Floating, rounded glass bar with a hairline border and blur | `aether.bar` shell plugin + Hyprland layer rule |
| Workspaces | Cyan pill for the active workspace, dots (or `01 02 03`) for the rest | `aether.workspaces` shell plugin |
| Media | Central control panel for every MPRIS player (Spotify, browsers, VLC, mpv…): the bar shows only what is playing; the panel has a card with controls and progress per source | `aether.media` shell plugin |
| Windows | 14px rounding, 1px cyan→violet active border, soft wide shadows | `theme/hyprland.lua` |
| Lock screen | Thin clock, letter-spaced date, glass auth panel, dedicated darker wallpaper, slow atmospheric glow | `aether.lock` shell plugin (visual only — authentication is Omarchy's, unchanged) |
| Notifications, menus, popups, polkit | Glass cards, 1px `#263544` border, cyan selection | `theme/shell.toml` |
| GTK 3/4 + libadwaita | Near-black surfaces, cyan accent, hairline popovers | `config/gtk/*.css` (linked only while AETHER is active) |
| Terminal | Ghostty palette tuned for long sessions, 94% background opacity | `theme/ghostty.conf` |
| Shell | Bash autosuggestions + syntax highlighting (ble.sh), compact Starship prompt | `config/shell/` |
| Cursor | Capitaine Cursors (light) | `capitaine-cursors` package |
| Wallpapers | "Obsidian Horizon", desktop + lock variants, rendered locally | `scripts/generate-wallpapers.py` |

## Screenshots

![AETHER desktop: floating glass bar over the Obsidian Horizon wallpaper](docs/screenshots/desktop.png)

**Terminal:** Ghostty with the AETHER palette, the compact Starship prompt,
ble.sh syntax highlighting and a dimmed autosuggestion (`git l…`).

![Ghostty with the AETHER prompt and autosuggestions](docs/screenshots/terminal.png)

**Lock screen:** thin 12-hour clock, glass authentication panel, battery and
now-playing status, and a dedicated darker wallpaper.

![AETHER lock screen](docs/screenshots/lockscreen.png)

| Media panel | Notification |
|---|---|
| ![Media panel with artwork, progress and controls](docs/screenshots/media-panel.png) | ![Notification card](docs/screenshots/notification.png) |

*Captured on a 1366×768 laptop panel at scale 1. Preview the lock screen on
your own machine with `omarchy-shell lock preview` (click to dismiss).*

## Design tokens

| Token | Value | Use |
|---|---|---|
| base | `#070A0F` | desktop, deepest background |
| deep | `#0B1017` | bar, windows, menus |
| floating | `#101720` | popups, notifications, lock panel |
| elevated | `#151E29` | tooltips, raised controls |
| border | `#263544` | every hairline |
| text / secondary / muted | `#E8F0F7` / `#8A9AAA` / `#566574` | |
| cyan / bright cyan | `#55D6FF` / `#8BE7FF` | identity accent, active states |
| violet | `#9B8CFF` | secondary accent, sparingly |
| success / warning / error | `#58E6A5` / `#FFD166` / `#FF667D` | state only |

Radii follow Hyprland's `decoration:rounding` (14px) for windows, bar, popups,
notifications and menus; small controls use 8–12px. Motion is 120–180ms for
controls, ~180ms for panels, and slow (7–9s) only for the lock-screen glow.

## Requirements

- Omarchy 4.5 (Hyprland ≥ 0.55 with Lua config, omarchy-shell / Quickshell)
- `jq`, `curl`, `tar`, `starship`, `ghostty` (all present on a stock Omarchy)
- `python-numpy` and `imagemagick` to render the wallpapers
- JetBrainsMono Nerd Font (Omarchy default) for terminal and bar glyphs
- Installed by `install.sh` if missing: `capitaine-cursors` (official repo, asks
  for your password once), [ble.sh](https://github.com/akinomyoga/ble.sh)
  (downloaded into `~/.local/share/blesh`, no root)

## Install

```bash
git clone https://github.com/sajjadislam523/aether_omarchy_theme.git ~/aether
cd ~/aether
./install.sh
```

The repo can live anywhere; `~/aether` is only a suggestion. Paths are
resolved at install time, and the files under `~/.config` point back into the
clone, so keep it after installing.

Options: `--no-packages`, `--no-shell`, `--no-lock`, `--no-bar`. The installer
backs up first, symlinks repo files into place, never overwrites a file it
did not create, and prints everything it changed. It is safe to re-run.

## Uninstall / restore

```bash
./uninstall.sh            # switch every component back, remove AETHER's edits
./uninstall.sh --purge    # …and delete ~/.local/share/blesh
./restore.sh [backup/…]   # file-level rollback to a snapshot (default: latest)
```

Backups live in `backup/<timestamp>/` (git-ignored): the files AETHER touches,
your previous theme, wallpaper and GNOME interface settings.

## Turning individual parts off

| Part | Off | On again |
|---|---|---|
| Whole theme | `omarchy theme set <other>` (GTK CSS and cursor revert automatically) | `omarchy theme set aether` |
| Floating bar | `omarchy bar reset` | `omarchy bar use aether.bar` |
| Workspaces | `omarchy plugin enable omarchy.workspaces` | `omarchy plugin enable aether.workspaces` |
| Media widget | `omarchy plugin enable omarchy.media` | `omarchy plugin enable aether.media` |
| Lock screen | `omarchy plugin enable omarchy.lock` | `omarchy plugin enable aether.lock` |
| Autosuggestions | `AETHER_NO_BLESH=1` in your environment, or delete the two `AETHER` blocks in `~/.bashrc` | re-run `./install.sh` |
| Prompt | `unset STARSHIP_CONFIG` (or remove the `AETHER (pre)` block) | re-run `./install.sh` |

## Configuration

- **Workspace style:** in `~/.config/omarchy/shell.json` set
  `{ "id": "aether.workspaces", "style": "numbers" }` for `01 02 03`.
- **Media title width:** `{ "id": "aether.media", "maxWidth": 200 }`.
- **Bar geometry:** `floatEdgeGap`, `floatSideGap`, `floatBorderWidth` near
  the top of `config/bar/aether.bar/Bar.qml`.
- **Colors:** edit `theme/colors.toml` / `theme/shell.toml`, then
  `omarchy theme set aether` (the theme is copied on apply, not live-linked).
- **Shell plugin edits** (`config/*/aether.*`) apply after `omarchy restart shell`.

## Shortcuts

Active while AETHER is the theme, and listed with everything else under
`Super + K`. All are `Super + Ctrl + Alt` plus a key, which Omarchy 4.5 leaves free.

| Keys | Action |
|---|---|
| `Super + Ctrl + Alt + M` | Media panel |
| `Super + Ctrl + Alt + P` | Play / pause |
| `Super + Ctrl + Alt + [` / `]` | Previous / next track |
| `Super + Ctrl + Alt + L` | Preview the lock screen (nothing is locked; click to dismiss) |
| `Super + Ctrl + Alt + S` | Restart the shell (bar, lock, media) |
| `Super + Ctrl + Alt + H` | Health check (`aether doctor`) in a floating terminal |

The media panel is also a numbered bar panel, so with the media widget first in
the bar's right section `Super + Ctrl + 1` opens it as well. Change a key with
`o.rebind(…)` in `~/.config/hypr/bindings.lua`.

## The `aether` command

`install.sh` links `aether` into `~/.local/bin`:

| Command | Alias | What it does |
|---|---|---|
| `aether update` | `aether-update` | `git pull`, re-apply the theme, restart the shell, check Hyprland, then offer to sync your aliases |
| `aether doctor` | `aether-doctor` | Checks the theme, plugins, links, Hyprland errors, Ghostty's `terminal` tag, drift from Omarchy's own files, and the shell log |
| `aether restart` | `aether-restart` | `omarchy restart shell` |
| `aether lock-preview` | `aether-lock-preview` | Shows the lock screen without locking |
| `aether log [-f]` | `aether-log` | omarchy-shell log without DEBUG noise |
| `aether aliases …` | `aether-aliases` | See below |

## Aliases

New terminals get a small set of aliases. They are only added where the name
is free, so Omarchy's `ls`, `lt`, `g`, `gcm`, … and your own aliases are not
replaced:

| | |
|---|---|
| Listings | `ll`, `la`, `l` (eza with icons), `cat` → `bat` |
| Git | `gs`, `ga`, `gd`, `gds`, `gl`, `gp`, `gpl`, `gco`, `gb` |
| Everyday | `grep`/`ip` in color, `df`/`du`/`free` human-readable, `ports`, `cls`, `reload`, `update` (`omarchy update`), `mkcd <dir>` |

**Your own aliases travel with the theme.** They are kept in
`config/shell/user-aliases.bash` in this repo and loaded in every terminal:

```bash
aether aliases import   # copy the alias lines from ~/.bashrc and ~/.bash_aliases
aether aliases status   # what changed since the last sync
aether aliases push     # check for personal data, commit and push (asks first)
aether aliases sync     # import + push
```

`aether update` runs the import too, and asks whether to push when something
changed. The repo is public, so an alias containing a home path, your user
name, an email or IP address, or anything that looks like a token or password
is left out of the import, and `push` refuses until such a line is removed.

## Media (MPRIS)

A central control panel for everything that plays media: Spotify, browser
tabs (YouTube, Instagram…), VLC, mpv and any other MPRIS player.

- **Bar:** shows only what is playing right now, as a note icon and the title.
  A small `+1` badge appears when several things play at once. Hovering
  reveals ◀ ❚❚ ▶. With nothing playing it is a dim note. Right-click
  play/pauses (it resumes the last player when everything is paused),
  middle-click skips, scroll goes previous/next.
- **Panel (left-click):** one card per open source, each with artwork,
  title, artist, app, its own ◀ ❚❚ ▶ and a seekable progress bar. Playing
  cards are highlighted with a small equaliser. Cards stay in a fixed order,
  so they don't jump when you pause one. The header shows "N sources · N
  playing" and a **Pause all** button. **Open Spotify** appears while Spotify
  isn't running.

Playback positions are refreshed once a second only while the panel is open
and something is playing; everything else is event-driven.

Why not Omarchy's media service? A replacement bar (which `aether.bar` is)
hands third-party widgets a restricted API without access to built-in
services. The cloned media service is still loaded, so media keys, the OSD and
`omarchy-shell media …` IPC behave exactly as before.

## Lock screen

`aether.lock` replaces only `LockView.qml`. `Service.qml` (with its
`FingerprintModel.js`) — PAM password and
fingerprint flows, session lock, idle wake — is byte-for-byte Omarchy's, so
security behaviour is unchanged. Put a square image at `~/.face` to replace
the initial in the avatar. The dedicated wallpaper is `theme/lockscreen.png`;
other themes fall back to their (blurred) desktop wallpaper.

## Wallpapers

`scripts/generate-wallpapers.py [--width W --height H]` renders the desktop
(`theme/backgrounds/1-obsidian-horizon.png`), lock (`theme/lockscreen.png`) and
picker preview. Procedural, no downloaded artwork. Add more desktop images to
`theme/backgrounds/` and cycle with `omarchy theme bg next`.

## Updating

```bash
aether update
```

which is the same as:

```bash
cd ~/aether && git pull
omarchy theme set aether      # theme/ is copied when applied
omarchy restart shell         # shell plugins are read at shell start
```

After an `omarchy update`, run `aether doctor`: it says when Omarchy's own
lock or media service changed and AETHER needs a re-sync.

## Troubleshooting

See [docs/troubleshooting.md](docs/troubleshooting.md). Quick checks:
`hyprctl configerrors`, `journalctl --user -t omarchy-shell -n 50`,
`omarchy plugin list | grep aether`.

## Known limitations

See [docs/compatibility.md](docs/compatibility.md). In short: Omarchy-only;
the bar has no drop shadow (Hyprland does not shadow layer surfaces); Qt
popups cannot be blurred; the shell UI font stays the monospace system font;
the icon theme stays Yaru-blue (no outline icon theme in the official repos).

## Contributing

Issues and pull requests are welcome at
[sajjadislam523/aether_omarchy_theme](https://github.com/sajjadislam523/aether_omarchy_theme). Please test changes with
`./uninstall.sh && ./install.sh`, check `hyprctl configerrors` and the shell
log, and preview lock-screen changes with `omarchy-shell lock preview` before
locking for real. Do not commit the `backup/` folder or rendered wallpapers.
Screenshots belong in `docs/screenshots/`. Take them on an empty workspace
with demo content, so nothing personal (browser tabs, file listings) shows.

## License

MIT — see [LICENSE](LICENSE). Shell plugin files derived from Omarchy keep
Omarchy's MIT license.
