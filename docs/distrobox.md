# Distrobox: developing existing projects

The escape hatch from [development.md](development.md): a normal mutable Linux (Arch) in a rootless podman container, for projects not yet on a flake. Install toolchains with pacman/rustup/uv/npm as any upstream README says; nothing here needs Nix knowledge.

## What you get

- **`dev` box:** Arch with base-devel, git, ripgrep, fd, nvim, node, python. Declared in `home/toby/distrobox/default.nix`.
- **Same files, same paths:** the real home is mounted, so `~/projects/foo` is the same directory inside and out. git works on either side.
- **Separate `$HOME`** at `~/.local/share/distrobox/home` (shared by all boxes). Box toolchains (`~/.cargo`, `~/.rustup`, `~/.npm`), nvim plugins and Mason tools live there and never clash with the host's.
- **Your nvim config** (linked in, Mason enabled), a minimal zsh with vi keys and a `[dev]` prompt, `~/kb`.
- Wayland, audio, D-Bus and devices are shared: GUI apps, audio plugin hosts and USB devices work from inside.

## First time (after switching to this config)

```sh
distrobox assemble create --replace --file ~/.config/distrobox/containers.ini   # pulls Arch, a few minutes
distrobox enter dev
nvim                                                                              # first start installs plugins, parsers, LSPs
```

## Daily use

```sh
distrobox enter dev                 # in a tmux window; lands in the same directory
sudo pacman -S cmake rustup         # no password inside the box
rustup default stable               # language toolchains as usual
cargo build                         # or make, uv sync, npm install, ...
```

- One-off command from the host: `distrobox enter dev -- cargo test`.
- Edit with nvim **inside** the box, so LSPs see the box's compilers and headers. Host nvim doesn't (e.g. clangd can't find `/usr/include`).
- Host commands from inside: `distrobox-host-exec <cmd>` (e.g. `nix`, `notify-send`). Don't run `nix` in the box itself.
- A project's own Dockerfiles and compose files run on the host, not in the box: `docker build`, `docker compose up` (podman underneath, via podman-compose). Scripts calling the old `docker-compose` command need `docker compose` or `podman-compose` instead.

## A box per project

When a project needs versions that would conflict in `dev`, give it its own box:

- **Throwaway:** `distrobox create -n foo -i docker.io/library/archlinux:latest`, `distrobox enter foo`; `distrobox rm foo` when done.
- **Long-lived:** add `containers.foo = { ... }` next to `dev` in `home/toby/distrobox/default.nix` (any image, e.g. `docker.io/library/ubuntu:26.04` to follow apt instructions), switch, then `distrobox assemble create --file ~/.config/distrobox/containers.ini --name foo`.

All boxes share the box `$HOME`, so per-user installs (rustup toolchains, `~/.local/bin`) are visible in each one.

## Maintain

| Task | Command |
| --- | --- |
| Update packages | `sudo pacman -Syu` in the box |
| Rebuild from a fresh image (after changing its declaration, or when it's a mess) | `distrobox assemble create --replace --file ~/.config/distrobox/containers.ini` |
| List / stop / remove | `distrobox list` · `distrobox stop dev` · `distrobox rm dev` |
| Disk usage / clean images | `podman system df` · `podman image prune` |

Rebuilding drops pacman-installed packages but keeps the box `$HOME` (rustup, cargo, Mason, nvim plugins). Note what you installed (`pacman -Qe`) or add it to `additional_packages`.

## Moving a project to a flake

When the toolchain has settled, the box's install list is the flake's package list: start from a template ([templates.md](templates.md)), map the pacman packages to nixpkgs (search.nixos.org), and add the `.envrc`. After that the project builds on the host and the box is no longer needed for it.

## Gotchas

- Entering from outside the box `$HOME`, distrobox starts in `/run/host/...`; the box zshrc `cd`s to the real path. One-off `distrobox enter dev -- cmd` runs still see `/run/host/...` in `$PWD`.
- Host zsh switches to the box config when `$CONTAINER_ID` is set (`programs.zsh.envExtra`). Host environment variables still carry over.
- Build outputs that record absolute paths (e.g. `compile_commands.json` pointing at `/usr/include`) only make sense inside the box.
