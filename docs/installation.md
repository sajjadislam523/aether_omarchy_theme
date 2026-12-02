# Installation

## 1. Get the repo

```bash
git clone https://github.com/sajjadislam523/aether_omarchy_theme.git ~/aether   # any location works; keep it after installing
cd ~/aether
```

## 2. Run the installer

```bash
./install.sh
```

What it does, in order:

1. Checks it is running on Omarchy with Hyprland and omarchy-shell up.
2. Checks dependencies and reports anything missing.
3. Runs `backup.sh` → `backup/<timestamp>/` (+ `backup/latest`).
4. Installs `capitaine-cursors` with pacman if missing (one password prompt)
   and ble.sh into `~/.local/share/blesh` if missing.
5. Renders the wallpapers if they are not there yet, links the theme, installs
   the theme-set hook, and links the `aether` command into `~/.local/bin`.
6. Links and enables the shell plugins (bar, workspaces, media, lock).
   A pre-existing Spotify-only `spotify` bar module is swapped in place for
   `aether.media` (its file is kept).
7. Makes the marked `looknfeel.lua` / Ghostty / `.bashrc` edits. If an install
   from before Omarchy 4.5 had edited Ghostty's line in
   `~/.config/hypr/hyprland.lua`, the original line is put back (the
   Ghostty opacity now lives in the theme).
8. Applies the theme and reloads Hyprland, then lists every change.

Skip parts with `--no-packages`, `--no-shell`, `--no-lock`, `--no-bar`.

Requires Omarchy 4.5. Upgrading from an AETHER install made on Omarchy 4.0:
`git pull`, then run `./install.sh` again (safe to re-run).

## 3. Check it

```bash
aether doctor                        # one check of every part; see below
omarchy-shell lock preview           # look at the lock screen; click to dismiss
```

`aether doctor` (also `Super + Ctrl + Alt + H`) checks, and prints ✓ / ! / ✗
for each:

- Omarchy and Hyprland versions, and whether Omarchy is newer than the
  release AETHER was synced with
- the active theme is `aether`, the theme is linked, `hyprctl configerrors` is empty
- the bar is `aether.bar`; workspaces, media and lock plugins are linked and enabled
- the lock and media service files still match the installed Omarchy's
  (they differ after an Omarchy update until AETHER is re-synced)
- an open Ghostty window has Omarchy's `terminal` tag (needed for
  `Super + C / V` copy and paste), and no personal Ghostty rule overrides
  the theme's opacity
- ble.sh and the `aether` command are installed
- errors in the shell log from the last 10 minutes

It ends with "All good" or a count of problems and warnings.

Open a new terminal: the prompt should be two lines (`┌─ ~` / `└─❯`) and
typing part of a previous command should show the rest dimmed — press → or
End to accept. `ll`, `gs` and `aether --help` should work.

Try the shortcuts: `Super + Ctrl + Alt + M` opens the media panel,
`Super + Ctrl + Alt + L` previews the lock screen. All of them are listed
under `Super + K`.

Then lock for real once (`Super + Ctrl + L`, or `omarchy system lock`) and
unlock with your password.

## Wallpapers without numpy

The wallpapers need `python-numpy` and `imagemagick`
(`omarchy pkg add python-numpy imagemagick`). Without them the theme still
works; put any images in `theme/backgrounds/` and a `theme/lockscreen.png`
yourself, then `omarchy theme set aether`.

## Updating

```bash
aether update                 # git pull + theme set + shell restart + alias sync offer
ble-update                    # optional: update ble.sh
```

After `omarchy update`, run `aether doctor`. If it reports that the lock or
media service differs from Omarchy's, AETHER needs a re-sync with the new
Omarchy release (see "Keeping up with Omarchy updates" in `CLAUDE.md`).
