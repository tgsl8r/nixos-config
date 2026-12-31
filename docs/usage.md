# Usage

Day-to-day reference for the dwl desktop and terminal setup on `malevich`. Everything here is configured in this repo. Generated files under `~/.config` are read-only links, so change the repo and switch (see the README).

| Area | Configured in |
| --- | --- |
| dwl: keys, rules, colours, input (compiled in) | `home/toby/desktop/dwl/config.h`; patches in `home/toby/desktop/dwl/patches/`. Changing them: [dwl.md](dwl.md) |
| dwl session (startup, `dwl-session.target`, portals, polkit), greetd login, waylock PAM, udisks, bluetooth | `modules/nixos/dwl.nix`, `modules/nixos/dwl-startup.sh` |
| Session services (kanshi, swayidle, mako, cliphist, foot server) | `home/toby/desktop/services.nix` |
| fuzzel, zathura, qutebrowser, mpv, imv, pass, gpg, default apps | `home/toby/desktop/apps.nix` (qutebrowser's files in `home/toby/desktop/qutebrowser/`) |
| Helper scripts | `home/toby/desktop/scripts/*.sh`, packaged by `scripts.nix` |
| Light/dark colours | `home/toby/desktop/colors/`, dwl's in `config.h`, foot palettes in `home/toby/foot.nix` |
| Lid switch, TLP, hibernate | `hosts/malevich/power.nix` |
| Key remapping (Caps = Esc/Ctrl, Copilot = Meta) | `modules/nixos/keyd.nix` |
| quickemu VMs, SPICE USB redirection, KVM MSRs; flatpak | `modules/nixos/virtualisation.nix`, `modules/nixos/flatpak.nix` |
| zsh, tmux, foot, neovim tools | `home/toby/shell/`, `home/toby/tmux/`, `home/toby/foot.nix`, `home/toby/nvim.nix` |

**Logging in.** The greeter (tuigreet) starts dwl; there is no session menu.

## How dwl arranges windows

dwl has no containers, splits or titlebars. Each output tiles its windows in one of two layouts:

- **Tile** (`[]=`): a *master* area on the left and a *stack* on the right. The master width is a fraction of the screen (`Super+H/L`); the master area holds one window by default (`Super+Shift+H/L` for fewer/more). New windows open as master and push the others down the stack.
- **Monocle** (`[M]`, shown as the window count, e.g. `[3]`): every window full size, one at a time. `Super+J/K` steps through them.

`Super+C` / `Super+X` pick tile / monocle.

Windows move through one list: `Super+J/K` focuses the next/previous, `Super+Shift+J/K` moves the window down/up, and `Super+I` swaps it with the master (or brings the next one up if it already is).

**Tags instead of workspaces.** Each window has one or more tags (1–9, 0), and each output shows one or more tags at a time. `Super+N` views a tag; `Super+Ctrl+N` adds or removes tag N from the view, so two tags' windows tile together. `Super+Shift+N` moves the window to tag N; `Super+Ctrl+Shift+N` adds or removes tag N on the window, which then shows up under both. Each tag keeps its own layout and master settings. `Super+Tab` views every tag at once; `Super+N` goes back to one. Pressing the tag you're on does nothing.

**Floating.** `Super+F`, or a rule in `config.h`: python3, imv and mpv windows float; the settings window floats at half the screen, centred. `Super` + drag moves or resizes any window.

Borders: 2 px, gold on the focused window, none when a window is alone on its output.

## dwl keybindings

`Super` is the Windows key (or Copilot, through keyd). This is the full list in `home/toby/desktop/dwl/config.h`.

### Apps and menus

| Keys                 | Action                                                                             |
| -------------------- | ---------------------------------------------------------------------------------- |
| `Super+Return`       | Terminal (`footclient`)                                                            |
| `Super+Shift+Return` | Terminal attached to the `main` tmux session                                       |
| `Super+W`            | Browser (qutebrowser)                                                              |
| `Super+E`            | File manager (yazi in foot)                                                        |
| `Super+A`            | Launcher (fuzzel, desktop apps)                                                    |
| `Super+Shift+A`      | Launcher over every executable in `$PATH`                                          |
| `Super+Escape`       | System: power, sleep, log out, lock, idle inhibit, power profile, full charge      |
| `Super+M`            | Settings: btop, systemd, audio, Wi-Fi, Bluetooth TUIs as tmux tabs (floating); focuses it if open |
| `Super+V`            | Clipboard history; the choice is copied back                                       |
| `Super+S`            | Screenshot: focused output/selection → copy/edit/save (`~/Pictures/screenshots`)   |
| `Super+Space`        | System info notification: time, battery, volume, network, Bluetooth, tags          |
| `` Super+` ``        | Bring back the last dismissed notification                                         |
| ``Super+Shift+` ``   | Dismiss all notifications                                                          |
| `Super+T`            | Toggle light/dark theme (foot, neovim, dwl, fuzzel, mako, zathura, qutebrowser)    |

### Windows and layouts

| Keys                             | Action                                                    |
| -------------------------------- | --------------------------------------------------------- |
| `Super+Q`                        | Close window                                              |
| `Super+J` / `Super+K`            | Focus next / previous window                              |
| `Super+Shift+J` / `Super+Shift+K` | Move window down / up the stack                          |
| `Super+I`                        | Swap with the master                                      |
| `Super+H` / `Super+L`            | Master area narrower / wider (5%)                         |
| `Super+Shift+H` / `Super+Shift+L` | One window fewer / more in the master area               |
| `Super+C`                        | Tile layout                                               |
| `Super+X`                        | Monocle layout                                            |
| `Super+F`                        | Toggle floating                                           |
| `Super+Z`                        | Fullscreen                                                |
| `Super` + left drag / right drag | Move / resize a window (a tiled one starts floating)      |
| `Super` + middle click           | Toggle floating                                           |

### Tags and outputs

| Keys                              | Action                                         |
| --------------------------------- | ---------------------------------------------- |
| `Super+1`…`Super+0`               | View tag 1–9, 0                                |
| `Super+Ctrl+1`…`Super+Ctrl+0`     | Add / remove a tag from the view               |
| `Super+Shift+1`…`Super+Shift+0`   | Move window to tag                             |
| `Super+Ctrl+Shift+1`…`0`          | Add / remove a tag on the window               |
| `Super+Tab`                       | View all tags                                  |
| `Super+Shift+Tab`                 | Put the window on all tags (it shows everywhere) |
| `Super+]` / `Super+[`             | Focus the output to the right / left           |
| `Super+Shift+]` / `Super+Shift+[` | Move window to the output to the right / left  |

### Session and hardware keys

| Keys                                    | Action                                                                 |
| --------------------------------------- | ---------------------------------------------------------------------- |
| Volume up/down/mute, mic mute           | `tctl audio up/down/mute/micmute`                                      |
| Brightness up/down                      | Screen brightness (`tctl brightness up/down`)                          |
| `Shift` + brightness up/down            | Keyboard backlight (`tctl brightness keyup/keydown`)                   |
| `Super+Ctrl+Alt+←/→/↑/↓` (or `H/L/K/J`) | Media: previous / next / play-pause / stop                             |
| `Ctrl+Alt+Backspace`                    | Quit dwl (ends the session)                                            |
| `Ctrl+Alt+F1`…`F12`                     | Switch to a TTY                                                        |
| Lid closed                              | Built-in screen off if another output is on (dwl). Suspends only on battery with no external display (logind) |

None of these work on the lock screen (dwl ignores its bindings while locked).

dwl has no config reload: a change to `config.h` is a rebuild, a switch and a new login ([dwl.md](dwl.md)).

Idle: lock after 5 min, screens off after 5.5 min, suspend after 15 min on battery. Always locks before suspend.

Keyboard: US layout, repeat after 250 ms at 60/s, `Insert` is Compose, `PrtSc` and `Menu` act as Super. Below dwl, keyd maps Caps Lock to Escape (tap) / Ctrl (hold), Escape to Caps Lock, and the Copilot key to Right Super. This works everywhere, including the TTY. The touchpad uses dwl's defaults (tap to click, two-finger scroll, off while typing).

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
| `settings`                                            | Open the settings window (does nothing if it's open; `Super+M` also focuses it)                                                                                             |
| `tctl`                                                | `audio up/down/mute/micmute`, `brightness up/down/keyup/keydown`                                                                                                            |
| `notif`                                               | `show`, `dismiss`, `clear`, `history` (mako); `info` system info notification                                                                                               |
| `idle-inhibit`                                        | `toggle` (default), `on`, `off`, `status`                                                                                                                                   |
| `lock`                                                | Lock now (extra arguments go to waylock, e.g. `-fork-on-lock`)                                                                                                              |
| `menusys`, `menuclip`, `menushot`                     | The menus above; `menushot focused\|selection [copy\|edit\|save]` skips the menus, e.g. `menushot selection copy` |
| `ff-backup`                                           | Back up / restore Firefox's open windows and tabs                                                                                                                           |
| `vm [CMD] [NAME]`                                     | quickemu VMs in `~/vms` (`VMS_DIR`): fzf picker with preview by default; `start`, `stop`, `kill`, `snapshot`, `new`, `delete`, `list`. `vm help` |
| `bm [CMD]`                                            | buku bookmarks: `find` (default; fzf, Enter opens), `tag`, `read` (to-read queue; `ctrl-r` marks read), `add [URL]`, `edit`, `rm`, `menu`, `tags`, `stats`, `backup`. `bm help` |
| `mnt [DEV]`                                           | Mount a removable drive with udisks (no sudo; unlocks LUKS first) and cd into it. No argument: pick with fzf. Tab completes drives                                          |
| `umnt [-e] [DEV\|DIR]`                               | Unmount a drive from `mnt` and lock it if LUKS; `-e` also powers it off for removal. No argument: pick with fzf. Tab completes mounted drives                               |
| `y [DIR]`                                             | yazi file manager; cds to its directory on quit                                                                                                                             |

## Session services

`/etc/xdg/dwl-session` starts dwl with `dwl-startup` (`modules/nixos/dwl-startup.sh`) as its startup command. That script:

1. clears what a previous session may have left (failed units, a still-active `graphical-session.target`),
2. imports the session environment (`WAYLAND_DISPLAY`, `XDG_CURRENT_DESKTOP=dwl`, `XDG_SESSION_TYPE`) into systemd and D-Bus,
3. starts `dwl-session.target`, which pulls in `graphical-session.target` and these user units,
4. keeps dwl's status in `$XDG_RUNTIME_DIR/dwl/status` (below).

| Unit                                          | Program                                              |
| --------------------------------------------- | ---------------------------------------------------- |
| `kanshi.service`                              | Output layouts                                       |
| `swayidle.service`                            | Idle lock / screens off (`wlopm`) / suspend          |
| `idle-inhibit.service`                        | Replaces `swayidle.service` while idle inhibit is on |
| `cliphist.service`, `cliphist-images.service` | Clipboard history (text, images)                     |
| `polkit-gnome.service`                        | polkit password prompts                              |
| `foot.service`                                | foot server for `footclient`                         |

The units hang off `graphical-session.target`, which `dwl-session.target` pulls in. When dwl exits, the session script stops `graphical-session.target` and with it every unit. mako has no unit: D-Bus starts it on the first notification.

```sh
# Overview
systemctl --user status dwl-session.target
systemctl --user list-dependencies graphical-session.target
systemctl --user --failed

# One service
systemctl --user status kanshi
systemctl --user restart swayidle
systemctl --user reload kanshi            # kanshictl reload
makoctl reload

# Environment the services see
systemctl --user show-environment
```

Unit files are generated by home-manager: change the Nix module and switch; there's nothing to enable by hand.

**dwl's status.** dwl reports its state on every change, and `dwl-startup` keeps the latest in `$XDG_RUNTIME_DIR/dwl/status`: seven lines per output (`title`, `appid`, `fullscreen`, `floating`, `selmon`, `tags`, `layout`). `selmon 1` marks the focused output; `tags` is four bitmasks over tags 1–9, 0 (occupied, viewed, the focused window's, urgent). `notif info` and `menushot` read it. The file appears with the first change after login.

System side:

```sh
systemctl status greetd keyd tlp tlp-pd iwd systemd-networkd bluetooth bolt udisks2
boltctl list                                # Thunderbolt/USB4 devices (dock); enroll once with boltctl enroll --policy auto UUID
networkctl                                  # links and their state (wired, wlan0)
```

logind (lid settings) is reloaded automatically when a switch changes its config.

## Virtualisation

`vm` wraps the commands below for VMs in `~/vms`: Enter boots with remote-viewer (or reopens it), `ctrl-o` ACPI power-off, `ctrl-k` kill, `ctrl-s` snapshots, `ctrl-n` new VM from quickget's list, `ctrl-x` delete.

quickemu runs each VM from a `.conf` that sits next to its disk, so run these from `~/vms` when using them directly. Use `--display spice` to get USB redirection, clipboard sharing and the shared folder. The default `gtk` display has none of them.

```sh
quickget ubuntu 24.04                              # download the ISO and write ubuntu-24.04.conf
quickget windows 11                                # also works for macos, fedora, ... (`quickget` lists them)
quickemu --vm ubuntu-24.04.conf --display spice --viewer remote-viewer   # boot; USB: File > USB device selection
quickemu --vm ubuntu-24.04.conf --snapshot create clean                  # snapshot (VM off); `apply clean` to restore
quickemu --vm ubuntu-24.04.conf --kill             # force off
```

The shared folder is `~/Public`. Change it with `--public-dir DIR` or `public_dir=` in the `.conf`. Guests reach it through SPICE WebDAV, or 9p on Linux guests. SSH into a guest with `ssh -p 22220 user@localhost`; quickemu prints the actual port at boot.

## Logs

```sh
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

```sh
# dwl's own errors (and dwl-startup's), from the session script
journalctl --user -b -t dwl
```

Useful queries:

```sh
cat $XDG_RUNTIME_DIR/dwl/status    # focused window's app_id (for rules in config.h), tags, layout
wlopm                              # output names and power state (kanshi matches names or descriptions)
```
