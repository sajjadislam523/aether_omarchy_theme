# Troubleshooting

## Start here

```bash
aether doctor        # or Super + Ctrl + Alt + H
```

It checks every AETHER part and says what to run for anything it flags
(see [installation.md](installation.md#3-check-it) for the full list).
`aether log` shows the shell log without DEBUG noise; `aether log -f` follows it.

## After an Omarchy update something broke

AETHER ships copies of a few Omarchy shell files (bar, lock and media
services, workspaces logic). A new Omarchy release can change what those
copies must look like. Omarchy 4.5 did this: media keys and the media panel
hotkey stopped reaching AETHER's media service, and the lock screen view no
longer matched the lock service.

1. `aether update`: pulls the latest AETHER, which may already be re-synced.
2. `aether doctor`: a ✗ on "differs from Omarchy's …" means this AETHER
   version predates your Omarchy. Until it is re-synced, switch the affected
   part back to Omarchy's own: `omarchy plugin enable omarchy.lock` /
   `omarchy.media`, or `omarchy bar reset`.

## Super + C / Super + V don't copy or paste in the terminal

Since Omarchy 4.5 these send `Ctrl + Shift + C / V` to windows tagged
`terminal` (and `Ctrl + C / V` elsewhere). `aether doctor` checks that Ghostty
has the tag while a Ghostty window is open. If it is missing, look for a
personal window rule for `com.mitchellh.ghostty` in `~/.config/hypr/*.lua`.

## A shortcut stopped working after the Omarchy update

Omarchy 4.5 moved several defaults: Activity to `Super + Shift + T`, Network
to `Super + Ctrl + N`, Calculator to `Super + Shift + Q`; Nightlight has no
key any more. `Super + K` lists what every key does now. To put one back,
add it to `~/.config/hypr/bindings.lua`, for example
`o.rebind("SUPER + CTRL + T", "Activity", { tui = "btop" })`.

AETHER's own keys are `Super + Ctrl + Alt` + M / P / [ / ] / L / S / H, and
exist only while the AETHER theme is active.

## Terminal transparency looks doubled, or Super + Backspace does nothing

AETHER makes Ghostty's background translucent (Ghostty's
`background-opacity`) and keeps the focused window itself solid. A personal
Ghostty opacity rule in `~/.config/hypr/hyprland.lua` loads after the theme
and overrides that. `aether doctor` prints it; delete it to get AETHER's look.

## Aliases

- An alias is missing: AETHER only defines a name nobody else has, so an
  Omarchy alias or one of yours with the same name wins. `type <name>` shows
  which one you get.
- `aether aliases import` skipped an alias: it looked personal (a path, your
  user name, an email or IP address, a token or password). The repo is
  public, so keep it in `~/.bashrc` only.
- `aether aliases push` failed to push: GitHub had newer commits and the
  rebase stopped. Finish it in the repo (`git status`), then push again.

## Something in the shell looks wrong or is missing

```bash
journalctl --user -t omarchy-shell -n 80 | grep -v DEBUG
omarchy restart shell
```

Edits to files under `config/*/aether.*` are behind a symlink, which the
shell's file watcher does not follow — restart the shell after editing.

To isolate a plugin, switch it back to the built-in:
`omarchy plugin enable omarchy.media` (or `.workspaces`, `.lock`),
`omarchy bar reset` for the bar.

## Hyprland errors after install

```bash
hyprctl reload; hyprctl configerrors
```

The theme's rules live in `~/.local/state/omarchy/current/theme/hyprland.lua`
(copied from `theme/hyprland.lua`). Switching to another theme removes them.

## Locked out / lock screen does not accept input

The authentication service is Omarchy's own, so this should not happen. If it
does, go back to the stock lock view from a TTY. Hyprland keeps the session
locked (`allow_session_lock_restore`), and a restarted shell re-takes the
lock with the stock view:

1. `Ctrl + Alt + F3`, log in.
2. Switch the lock back to Omarchy's and restart the shell inside the
   Hyprland session:
   ```bash
   rm ~/.config/omarchy/plugins/aether.lock
   jq '.disabledPlugins -= ["omarchy.lock"] | .plugins -= [{"id":"aether.lock"}]' \
     ~/.config/omarchy/shell.json > /tmp/s.json && mv /tmp/s.json ~/.config/omarchy/shell.json
   hyprctl -i 0 dispatch 'hl.dsp.exec_cmd("omarchy restart shell")'
   ```
3. Return with `Ctrl + Alt + F1` (or F2) and unlock on the stock screen.

## Autosuggestions / highlighting missing

- Only in interactive bash in a real terminal. `echo $BLE_VERSION` should
  print a version.
- Start a shell without it: `AETHER_NO_BLESH=1 bash`.
- ble.sh reinstall: `rm -rf ~/.local/share/blesh && ./install.sh --no-bar --no-lock`.

## Prompt looks like the old one

`echo $STARSHIP_CONFIG` should point to `.../aether/config/shell/starship.toml`.
Open a new terminal after installing.

## Cursor did not change everywhere

Already-running apps keep their cursor until restarted. AETHER sets
`XCURSOR_THEME` in `theme/hyprland.lua`, so Hyprland and XWayland apps start
with the AETHER cursor at login; GTK apps follow the GNOME setting the hook
changes.

## Cursor back to default after a reboot

`echo $XCURSOR_THEME` should print `capitaine-cursors-light`. If it is empty,
re-apply the theme with `omarchy theme set aether` and log out and back in.

## GTK app still looks stock

Restart the app. AETHER links `~/.config/gtk-4.0/gtk.css` and
`~/.config/gtk-3.0/gtk.css` only if those files did not already exist — the
hook prints `aether: leaving existing … in place` otherwise. Apps with their
own theming (Chromium, Electron, Qt) do not read these files.

## Restore everything from a snapshot

```bash
./uninstall.sh
./restore.sh backup/<timestamp>
```
