# Plan: migrate old dotfiles to home-manager

The old dotfiles (an Arch/CachyOS bare repo) are temporarily in `dotfiles/`, which is gitignored. They are being moved into this flake in phases: the in-terminal experience first, then sway to replace GNOME. Delete `dotfiles/` when the migration is done.

## Decisions

- **Hybrid configs.** Use home-manager modules for plumbing (packages, integrations, env), and keep larger configs as plain files sourced or included from the module.
- **Toolchains go the Nix way.** Use direnv + nix-direnv and per-project dev shells. No mise. Revisit only if that causes friction.
- **Prune hard.** Drop anything Arch-specific or unused (lists below).
- **The neovim config stays in its own repo** (`tgsl8r/nvim`). It is shared with a work Mac that doesn't run Nix.
  - It is cloned by hand into `~/.config/nvim`, as documented in the README. home-manager doesn't manage that directory.
  - `vim.pack` writes `nvim-pack-lock.json` into the config dir, so the config must be a writable checkout, not a store path.
  - nix-config provides nvim and its tools: language servers, formatters, linters, debug adapters, tree-sitter and a C compiler, via `programs.neovim.extraPackages`.
  - Changes to the nvim repo happen on a `nix` branch. Toby reviews it, tests it on the Mac, and merges.
- **No tmux-navigate.** tilish's own Alt+hjkl pane movement is enough, without Vim split integration.
- **SSH.** home-manager takes over `~/.ssh/config`. Set `home-manager.backupFileExtension` so existing files are moved aside rather than blocking activation.

## Phases

Each phase is done when `nix flake check` passes, `nixos-rebuild build --flake .#malevich` succeeds, and the `nvd diff` summary has been shown. Toby switches and commits.

### Phase 0: Housekeeping
- [x] Add `dotfiles/` to `.gitignore`.
- [x] Split `home/toby/default.nix` into per-topic modules. Raw config files go next to the module that uses them.
- [x] README: how to set up the nvim config.

### Phase 1: Shell + SSH
- NixOS: `programs.zsh.enable` and `users.users.toby.shell = pkgs.zsh`. Takes effect at the next login.
- home-manager `programs.zsh`:
  - `dotDir` set to `~/.config/zsh` (must be an absolute path).
  - History in `~/.local/state/zsh/history`.
  - `syntaxHighlighting` enabled.
  - `completionInit` set to put the zcompdump in `~/.cache/zsh`.
  - `cdpath`: `~/projects`, `~/projects/tslater`, `~/projects/obc`.
- Plain files, sourced: aliases, functions, completion zstyles, `git.zsh`. Fold the useful aliases from `tmux.zsh` in.
- Modules: `xdg.enable`, `programs.starship` (settings via `lib.importTOML` of the existing toml), `programs.fzf`, `programs.direnv` + nix-direnv.
- Packages that the functions need: fd, ripgrep, jq, eza, bc, p7zip, unzip, pv, dialog.
- `programs.ssh` with `enableDefaultConfig = false` and a `github.com` entry under `programs.ssh.settings`. `matchBlocks` is deprecated in the pinned home-manager. Toby adds the key file later.
- `home-manager.backupFileExtension` in the flake.
- **Pruned:**
  - pacman/paru aliases, `fpac`/`fpar`.
  - `dot`, `vz`, `c`, `shactivate`.
  - todo.sh aliases, lynx functions (`ddg`, `wikipedia`), `pp`/`wp`.
  - mise, pyenv, cargo, ghcup and Go PATH entries; `/usr/share` paths; `~/.cache/repos` cdpath.
  - The sway autostart in `.zprofile` (back in phase 5).
  - The cmus and pass packages.

### Phase 2: foot + theme switching
- `programs.foot` with the existing settings and the Bamboo `colors-dark`/`colors-light` palettes. Plain `foot` under GNOME. Server mode and `footclient` come with sway.
- Font: `nerd-fonts.atkynson-mono`, with `fonts.fontconfig.defaultFonts.monospace` set at system level. That replaces the old `/etc/fonts/local.conf`.
- Package the `theme` script with `writeShellApplication` so it's on PATH. Steps for sway, mako, fuzzel, zathura and qutebrowser skip themselves while those programs are missing.
- Check how foot treats a missing `include=` file (the state file doesn't exist before the first `theme` run). If needed, add a user service that runs `theme apply` at login.

### Phase 3: tmux
- `programs.tmux` with plugins from nixpkgs: sensible, tmux-fzf, tilish, minimal-tmux-status.
- Keep the existing `tmux.conf`, minus TPM and `@tilish-navigate`.
- Check where `@tilish-*` options and the `M-q` override end up relative to the plugin `run-shell` lines.

### Phase 4: neovim
- nix-config: `programs.neovim` (`defaultEditor`), with `extraPackages` containing:
  - **C/C++:** clang-tools, neocmakelsp, gersemi.
  - **Python:** pyright, ty, ruff, black, isort, mypy, flake8.
  - **JS/TS and web:** vtsls, vscode-langservers-extracted, oxlint, prettierd, emmet-language-server, tailwindcss-language-server.
  - **Shell:** shellcheck, shfmt, bash-language-server.
  - **Other:** lua-language-server, gopls, rust-analyzer, jq.
  - **Debug adapters:** vscode-js-debug, lldb.
  - **Treesitter builds:** tree-sitter and a C compiler.
- nvim repo, on the `nix` branch:
  - Run Mason only when not on Nix. On Nix, enable the servers that are on PATH.
  - Same for mason-nvim-dap.
  - Plugin URLs `git@github.com:` → `https://`.
  - Find the `theme` script on PATH instead of at `~/.local/bin/theme`.

### Phase 5: sway + desktop (later)
- sway, mako, fuzzel, kanshi, swayidle, cliphist, autotiling, and the systemd user units.
- `~/.local/bin` scripts packaged with `writeShellApplication`.
- ssh-agent (GNOME keyring provides it until then), foot server mode, the login autostart.
- Replace GNOME/GDM.
