# Usage

Day-to-day reference for the sway desktop and terminal setup on `malevich`. Everything here is configured in this repo. Generated files under `~/.config` are read-only links, so change the repo and switch (see the README).

| Area | Configured in |
| --- | --- |
| sway config | `home/toby/desktop/sway/` (plain files) |
| Session services (kanshi, swayidle, mako, cliphist, autotiling, foot server) | `home/toby/desktop/services.nix` |
| fuzzel, zathura, qutebrowser, mpv, imv, pass, gpg, default apps | `home/toby/desktop/apps.nix` (qutebrowser's files in `home/toby/desktop/qutebrowser/`) |
| Helper scripts | `home/toby/desktop/scripts/*.sh`, packaged by `scripts.nix` |
| Light/dark colours | `home/toby/desktop/colors/`, foot palettes in `home/toby/foot.nix` |
| sway itself, greetd login, portals, waylock PAM, udisks, bluetooth | `modules/nixos/sway.nix` |
| Lid switch, TLP, hibernate | `hosts/malevich/power.nix` |
| Key remapping (Caps = Esc/Ctrl, Copilot = Meta) | `modules/nixos/keyd.nix` |
| zsh, tmux, foot, neovim tools | `home/toby/shell/`, `home/toby/tmux/`, `home/toby/foot.nix`, `home/toby/nvim.nix` |

## sway keybindings

### Apps and menus

| Keys                 | Action                                                                             |
| -------------------- | ---------------------------------------------------------------------------------- |
| `Super+Return`       | Terminal (`footclient`)                                                            |
| `Super+Shift+Return` | Terminal attached to the `main` tmux session                                       |
| `Super+/`            | Drop-down terminal: toggle (started on first use)                                  |
| `Super+W`            | Browser (qutebrowser)                                                              |
| `Super+A`            | Launcher (fuzzel, desktop apps)                                                    |
| `Super+Shift+A`      | Launcher over every executable in `$PATH`                                          |
| `Super+Escape`       | System: power, sleep, log out, lock, idle inhibit, power profile, full charge      |
| `Super+M`            | Settings: btop, systemd, audio, Wi-Fi, Bluetooth TUIs as tmux tabs (floating)      |
| `Super+V`            | Clipboard history; the choice is copied back                                       |
| `Super+S`            | Screenshot: screen/window/selection → copy/edit/save (`~/Pictures/screenshots`)    |
| `Super+Space`        | System info notification: time, battery, volume, network, Bluetooth, workspaces    |
| `` Super+` ``        | Bring back the last dismissed notification                                         |
| ``Super+Shift+` ``   | Dismiss all notifications                                                          |
| `Super+Shift+T`      | Toggle light/dark theme (foot, neovim, sway, fuzzel, mako, zathura, qutebrowser)   |

### Windows

| Keys                              | Action                                                          |
| --------------------------------- | --------------------------------------------------------------- |
| `Super+Q`                         | Close window                                                    |
| `Super+H/J/K/L`                   | Focus left/down/up/right                                        |
| `Super+Shift+H/J/K/L`             | Move window left/down/up/right                                  |
| `Super+Ctrl+H/J/K/L`              | Shrink width / shrink height / grow height / grow width (10 px) |
| `Super+F`                         | Toggle floating                                                 |
| `Super+Shift+F`                   | Switch focus between tiled and floating windows                 |
| `Super+Z`                         | Fullscreen                                                      |
| `Super+Tab`                       | Toggle split / tabbed layout                                    |
| `Super+X`                         | Monocle: whole workspace as tabs; again restores the layout     |
| `Super+B` / `Super+U`             | Open the next window beside / below this one                    |
| `Super+O` / `Super+P`             | Focus child / parent container                                  |
| `Super` + left drag / right drag  | Move / resize a window                                          |
| `Super+-` / `Super+=`             | Inner gaps smaller / larger                                     |
| `Super+Shift+-` / `Super+Shift+=` | Outer gaps smaller / larger                                     |
| `Super+Backspace`                 | Reset gaps                                                      |
| `Super+Shift+D`                   | Send window to the scratchpad                                   |
| `Super+D`                         | Show/hide scratchpad windows (cycles if several)                |

### Arranging tiled windows

A workspace is a tree. Windows are leaves; containers lay out their children side by
side (`splith`), top to bottom (`splitv`) or as tabs. A new window opens next to the
focused one, inside the same container.

**Split direction.** Every window carries a direction for the *next* window opened next
to it: beside (`Super+B`, `splith`) or below (`Super+U`, `splitv`). sway does this by
wrapping the window in a new container of that direction, which is how nesting happens.

**autotiling** (a session service) sets that direction on every focus change: beside if
the window is wider than tall, below if taller. Left alone, windows spiral:

```
A, B, C, D  →  A | (B / (C | D))
```

To choose yourself, press `Super+B` or `Super+U` *just before* opening the window. Any
focus change in between and autotiling decides again.

Example, three columns with the right one split: open A, B, C (gives `A | (B / C)`),
focus A, `Super+B`, open D → `A | D | (B / C)`.

**Rearranging what is already open:**

- `Super+Shift+H/J/K/L` moves a window. Next to a neighbour, the first press moves it
  *into* the neighbour's container (autotiling wraps every window in one, so it joins
  that window in its split direction); the next press moves it past.
- `Super+P` / `Super+O` select the parent / child container, so moves, resizes,
  `Super+Tab` and `Super+Q` act on the whole group. autotiling's wrappers are invisible,
  so the first `Super+P` may seem to do nothing; press again. `Super+Q` on a container
  closes every window in it.
- `Super+Tab` tabs the focused window's container; `Super+X` tabs the whole workspace
  and puts the layout back when pressed again.

### Workspaces and outputs

| Keys                              | Action                                                                      |
| --------------------------------- | --------------------------------------------------------------------------- |
| `Super+1`…`Super+0`               | Go to workspace 1–9, 0 (pressing the current one goes back to the previous) |
| `Super+Shift+1`…`Super+Shift+0`   | Move window to workspace                                                    |
| `Super+]` / `Super+[`             | Focus the output to the right / left                                        |
| `Super+Shift+]` / `Super+Shift+[` | Move window to the output to the right / left                               |

### Session and hardware keys

| Keys                                    | Action                                                                 |
| --------------------------------------- | ---------------------------------------------------------------------- |
| `Super+Shift+R`                         | Reload the sway config                                                 |
| Volume up/down/mute, mic mute           | `tctl audio up/down/mute/micmute` (also on the lock screen)            |
| Brightness up/down                      | Screen brightness (`tctl brightness up/down`)                          |
| `Shift` + brightness up/down            | Keyboard backlight (`tctl brightness keyup/keydown`)                   |
| `Super+\|` (wherever `\|` is)           | Switch keyboard layout (us ↔ gb)                                       |
| `F11` (`XF86TouchpadOff`)               | Toggle the touchpad (off by default)                                   |
| `Super+Ctrl+Alt+←/→/↑/↓` (or `H/L/K/J`) | Media: previous / next / play-pause / stop                             |
| Lid closed                              | Built-in screen off. Suspends only on battery with no external display |

Idle: lock after 5 min, screens off after 5.5 min, suspend after 15 min on battery. Always locks before suspend.

Below sway, keyd maps Caps Lock to Escape (tap) / Ctrl (hold), Escape to Caps Lock, and the Copilot key to Right Super. This works everywhere, including the TTY.

## fuzzel (launcher and menus)

| Keys                               | Action                |
| ---------------------------------- | --------------------- |
| `Ctrl+J` / `Ctrl+K` (or `↓` / `↑`) | Next / previous entry |
| `Shift+J` / `Shift+K`              | Next / previous page  |
| `Return`                           | Choose                |
| `Esc`                              | Cancel                |

## qutebrowser

Settings live only in `home/toby/desktop/qutebrowser/config.py`. `autoconfig.yml` is not loaded, so `:set` changes last until restart; copy keepers into the repo. Colours: `theme.py`.

| Keys                  | Action                                                                  |
| --------------------- | ----------------------------------------------------------------------- |
| `J` / `K`             | Previous / next tab                                                     |
| `,pp` / `,pu` / `,pP` | Fill login / username only / password only from pass (pick with fuzzel) |
| `,m` / `,M`           | Play the page / a hinted link in mpv                                    |
| `,d`                  | Open a download (pick with fuzzel, open with xdg-open)                  |
| `,b` / `,B`           | Open a buku bookmark here / in a new tab (`bm menu`)                     |
| `,a`                  | Add the page to buku; pick tags in fuzzel (`bm add --menu`; Esc cancels) |
| `,t`                  | Toggle the forced-colour stylesheet (`all-sites.css`)                   |
| `gi`                  | Cycle through text inputs                                               |

## tmux

Prefix is `Ctrl+f` (`Ctrl+f Ctrl+f` sends a literal `Ctrl+f`). Window and pane handling comes from tmux-tilish (Alt keys; see its README: <https://github.com/jabirali/tmux-tilish>). `Alt+H/J/K/L` move between tmux panes only (no Vim split integration).

| Keys             | Action                                                          |
| ---------------- | --------------------------------------------------------------- |
| `Alt+q`          | Kill pane                                                       |
| `Alt+c`          | Copy mode (vi keys: `v` select, `y` copy)                       |
| prefix `H/J/K/L` | Resize pane (repeatable)                                        |
| prefix `b`       | Toggle the status bar                                           |
| prefix `g`       | Popup session for the current directory (press again to close) |
| prefix `G`       | Global popup session                                            |

Shell helpers: `tmux` with no arguments attaches to the last session or starts one; `tds` opens a session named after the current directory; `tmx` jumps between sessions with fzf; `ta`/`ts`/`tl`/`tkss`/`tksv` wrap attach/new/list/kill.

## Helper commands

On `PATH` from the user profile.

| Command                                               | What it does                                                                                                                                                                |
| ----------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `power`                                               | Power status (default). `watch`, `stat`, `top`; profiles `perf`, `bal`, `save`, `auto`; `run CMD` with a performance hold; `full` charge to 100% once; `limit [START STOP]` |
| `theme`                                               | Print the mode; `dark`, `light`, `toggle`; `apply` re-sends the current mode                                                                                                |
| `tctl`                                                | `audio up/down/mute/micmute`, `brightness up/down/keyup/keydown`                                                                                                            |
| `notif`                                               | `show`, `dismiss`, `clear`, `history` (mako); `info` system info notification                                                                                               |
| `idle-inhibit`                                        | `toggle` (default), `on`, `off`, `status`                                                                                                                                   |
| `lock`                                                | Lock now (extra arguments go to waylock, e.g. `-fork-on-lock`)                                                                                                              |
| `dropdown`                                            | Toggle the drop-down terminal                                                                                                                                               |
| `menusys`, `menuclip`, `menushot`                     | The menus above; `menushot AREA [ACTION]` skips the menus, e.g. `menushot selection copy`                                                                                   |
| `ff-backup`                                           | Back up / restore Firefox's open windows and tabs                                                                                                                           |
| `bm [CMD]`                                            | buku bookmarks: `find` (default; fzf, Enter opens), `tag`, `read` (to-read queue; `ctrl-r` marks read), `add [URL]`, `edit`, `rm`, `menu`, `tags`, `stats`, `backup`. `bm help` |
| `mnt [DEV]`                                           | Mount a removable drive with udisks (no sudo; unlocks LUKS first) and cd into it. No argument: pick with fzf. Tab completes drives                                          |
| `umnt [-e] [DEV\|DIR]`                               | Unmount a drive from `mnt` and lock it if LUKS; `-e` also powers it off for removal. No argument: pick with fzf. Tab completes mounted drives                               |
| `y [DIR]`                                             | yazi file manager; cds to its directory on quit                                                                                                                             |

## Session services

sway is started from the login screen (greetd with tuigreet, which logs straight into sway; it remembers the last user). NixOS's `/etc/sway/config.d/nixos.conf` imports the session environment into systemd and D-Bus, and starts `sway-session.target`, which pulls in `graphical-session.target` and these user units:

| Unit                                         | Program                                              |
| -------------------------------------------- | ---------------------------------------------------- |
| `kanshi.service`                             | Output layouts                                       |
| `swayidle.service`                           | Idle lock / screens off / suspend                    |
| `idle-inhibit.service`                       | Replaces `swayidle.service` while idle inhibit is on |
| `autotiling.service`                         | Alternating split direction                          |
| `cliphist.service`, `cliphist-images.service` | Clipboard history (text, images)                     |
| `polkit-gnome.service`                       | polkit password prompts                              |
| `foot.service`                               | foot server for `footclient`                         |

The units are bound to `sway-session.target` (polkit-gnome follows `graphical-session.target`, which it pulls in). mako has no unit: D-Bus starts it on the first notification.

```sh
# Overview
systemctl --user status sway-session.target
systemctl --user list-dependencies sway-session.target
systemctl --user --failed

# One service
systemctl --user status kanshi
systemctl --user restart swayidle
systemctl --user reload kanshi            # kanshictl reload
makoctl reload

# Environment the services see
systemctl --user show-environment

# Reload sway itself
swaymsg reload
```

Unit files are generated by home-manager: change the Nix module and switch; there's nothing to enable by hand.

System side:

```sh
systemctl status greetd keyd tlp tlp-pd iwd systemd-networkd bluetooth bolt udisks2
boltctl list                                # Thunderbolt/USB4 devices (dock); enroll once with boltctl enroll --policy auto UUID
networkctl                                  # links and their state (wired, wlan0)
```

logind (lid settings) is reloaded automatically when a switch changes its config.

## Logs

```sh
# sway's own output (the identifier depends on the login manager)
journalctl --user -b _COMM=sway
journalctl --user -b _COMM=sway -f        # follow

# A session service
journalctl --user -u kanshi -b
journalctl --user -u swayidle -u idle-inhibit -b
journalctl --user -u cliphist -u cliphist-images -b

# Everything in the user session since boot, errors only
journalctl --user -b -p err

# home-manager activation (the `theme` state step, file conflicts, ...)
journalctl -b -u home-manager-toby

# Suspend, resume, hibernate and lid events
journalctl -b -g 'PM: (suspend|hibernation)|Lid (closed|opened)|systemd-logind'
cat /sys/power/suspend_stats/last_hw_sleep    # µs in hardware sleep, last suspend

# System services
journalctl -b -u keyd
journalctl -b -u tlp -u tlp-pd
journalctl -b -u iwd -u systemd-networkd
journalctl -b -k -p warning                   # kernel warnings

# Previous boot
journalctl -b -1 -p err
```

Useful sway queries:

```sh
swaymsg -t get_outputs      # names and descriptions (kanshi matches)
swaymsg -t get_inputs       # input identifiers
swaymsg -t get_tree | jq '.. | objects | select(.focused?) | {app_id, name}'   # focused window's app_id
```
