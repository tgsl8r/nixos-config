# nix-config

Declarative configuration for my machines: NixOS + home-manager, managed as a flake.

| Host | Role | Notes |
|---|---|---|
| `malevich` | Workstation | NixOS 26.11, home-manager as a NixOS module |

The whole system lives in this repo. `/etc/nixos` is not used. If a fix isn't in this repo, it isn't done.

## Layout

```
nix-config/
├── flake.nix                 # inputs (nixpkgs, home-manager) + outputs (hosts, checks, formatter)
├── flake.lock                # pinned input revisions
├── hosts/<host>/
│   ├── default.nix           # host-specific NixOS config
│   └── hardware-configuration.nix
├── modules/nixos/            # shared NixOS modules (applied to every host)
├── home/<user>/
│   ├── default.nix           # home-manager entry point: imports one module per topic
│   └── <topic>.nix           # e.g. git.nix; raw config files sit next to their module
├── PLAN.md                   # dotfiles migration plan (temporary)
├── CLAUDE.md                 # instructions for Claude Code
└── .claude/                  # Claude Code settings + hooks
```

## Cheat sheet

| Task | Command |
|---|---|
| Check everything (format, lint, eval, build) | `nix flake check` |
| Build without activating | `nixos-rebuild build --flake .#malevich` |
| See what a build changes | `nvd diff /run/current-system result` |
| Apply (system + home) | `nh os switch` |
| Apply, without nh | `nixos-rebuild switch --flake .#malevich --sudo` |
| Apply on next boot only (risky changes) | `nh os boot` |
| Try a change, not persisted across reboot | `nixos-rebuild test --flake .#malevich --sudo` |
| Roll back to previous generation | `sudo nixos-rebuild switch --rollback` |
| List generations | `nixos-rebuild list-generations` |
| Update all inputs | `nix flake update` |
| Update one input | `nix flake update nixpkgs` |
| Format all Nix files | `nix fmt` |
| Lint | `statix check .` and `deadnix .` |
| Try a tool without installing it | `nix shell nixpkgs#ripgrep` |
| Run a tool once | `nix run nixpkgs#cowsay -- hello` |
| Search packages | `nix search nixpkgs ripgrep` |
| Explore the config interactively | `nix repl`, then `:lf .` |
| Free disk space | `nh clean all --keep 5` |
| Check home-manager activation | `systemctl status home-manager-<user>.service` |

Run commands from the repo root. To run them from anywhere, use `~/nix-config#malevich` instead of `.#malevich`. `nh` already knows where the flake is.

## Everyday workflows

### Change something

1. Edit the relevant file:
   - System-wide or host-level: `hosts/<host>/default.nix`, or a shared module in `modules/nixos/`.
   - User-level (dotfiles, CLI tools, git, shell, editor): the topic module in `home/<user>/`. A new topic gets its own file, imported from `home/<user>/default.nix`.
2. `git add`. **Flakes ignore untracked files.**
3. `nix flake check` (or at least `nixos-rebuild build --flake .#malevich`).
4. `nh os switch`. It shows the package diff, then asks for sudo.
5. Commit once the switch succeeds. `main` should always be a config that has actually booted.

### Add a program

Check first whether a module exists, because it manages both the package and its config:

```nix
# home/<user>/default.nix
programs.ripgrep.enable = true;       # module exists → prefer this
home.packages = [ pkgs.hyperfine ];   # no module → plain package
```

System services and system-wide packages go in the NixOS config instead (`services.*`, `environment.systemPackages`).

Find options with:
- `man configuration.nix` / `man home-configuration.nix`
- https://search.nixos.org/options and https://home-manager-options.extranix.com
- `nix repl` → `:lf .` → `nixosConfigurations.malevich.config.<tab>`

### Manage dotfiles

- Prefer `programs.<name>.*` options when they exist.
- Otherwise link a file from the repo:
  ```nix
  xdg.configFile."foo/config.toml".source = ./foo/config.toml;
  home.file.".bar".text = "...";
  ```
- Managed files are read-only symlinks into `/nix/store`. Edit them here, not in place. That also means `git config --global` and in-app settings writers won't persist.

### Neovim config

The neovim config is **not** managed by this repo. It lives in its own repo (shared with machines that don't run Nix) and is cloned by hand. home-manager provides neovim and the tools it uses (language servers, formatters, debug adapters, tree-sitter), and leaves `~/.config/nvim` alone.

The config must be a writable checkout. `vim.pack` writes `nvim-pack-lock.json` into the config directory, which a read-only `/nix/store` link would break.

On a new machine, after the first switch:

```bash
git clone https://github.com/tgsl8r/nvim.git ~/.config/nvim   # or git@github.com:tgsl8r/nvim.git once an SSH key is set up
nvim   # the first start installs the plugins pinned in nvim-pack-lock.json
```

To update plugins, run `:lua vim.pack.update()` in neovim, then commit the lockfile in the nvim repo.

The nvim wrapper sets `NVIM_NO_MASON=1`, so the config uses the Nix-provided tools on its PATH instead of Mason. Elsewhere (the Mac) Mason installs them as before.

Rust is the exception: toolchains come from rustup (installed by Nix, which patches downloaded toolchains to run on NixOS). Once per machine:

```bash
rustup default stable
rustup component add rust-analyzer
rustup toolchain install nightly --component rustfmt   # format-on-save uses `rustfmt +nightly`
```

### Update the system

```bash
nix flake update
nixos-rebuild build --flake .#malevich
nvd diff /run/current-system result     # review what changed
nh os switch
git commit -am "flake: update inputs"
```

If an update breaks something, roll back with `git checkout flake.lock` and rebuild, or use `--rollback` to undo the activation.

### Roll back

- **Running system:** `sudo nixos-rebuild switch --rollback`.
- **System won't boot or is broken:** choose an older generation in the boot menu, then fix the config and rebuild.
- **Config:** `git revert <commit>`, then rebuild.

Rolling back the system doesn't revert the repo. Fix the repo too, or the next rebuild reapplies the bad change.

### Upgrade to a new NixOS release

1. Read the release notes, especially the backward-incompatibilities section.
2. Bump the branches in `flake.nix` (`nixos-YY.MM` and `release-YY.MM`), then run `nix flake update`.
3. Build, diff, switch. Use `nh os boot` if the kernel or desktop changed a lot.
4. **Do not** change `system.stateVersion` or `home.stateVersion`. They record what release your data was created with, not what you're running.

## Using Claude Code here

Run `claude` from the repo root. Guardrails:

- **Sudo needs a password, which is the real safety boundary.** Claude runs as me, so it can edit, build and check but can't activate. Keep `wheelNeedsPassword` at its default.
- `.claude/settings.json` lets Claude run checks and builds without prompting. Input updates need approval. Switching, sudo, garbage collection, comitting, and pushing are denied.
- A PostToolUse hook (`.claude/hooks/nix-lint.sh`) runs `nixfmt` and `statix` on every `.nix` file Claude edits and feeds errors back to it.
- `CLAUDE.md` holds the rules and definition of done. **When Claude repeats a mistake, add it to the Gotchas section, or better, turn it into a check.**

Typical loop: Claude edits, then runs `nix flake check` and `nixos-rebuild build`. It shows the nvd diff, I run `nh os switch`, and I commit.

## Rules

- No imperative changes (`/etc` edits, `nix-env -i`, manual systemd units). They drift and get lost.
- No secrets in this repo. Everything the flake references is copied into the world-readable `/nix/store`. Secrets will go through sops-nix later.
- Commit `flake.lock` with every input update.
- One logical change per commit.

## Gotchas

- **`path ... does not exist` during a build:** the file is untracked. Run `git add` on it.
- **`Git tree ... is dirty`:** harmless warning that there are uncommitted changes.
- **`Permission denied` creating `/nix/var/nix/profiles/system-...`:** you ran `switch` without root. Use `--sudo` or `nh os switch`. Don't `sudo nixos-rebuild` the whole command, because root may refuse a repo owned by you.
- **`could not find a flake.nix file`:** you're not in the repo. `cd ~/nix-config` or use `~/nix-config#malevich`.
- **`conflicting definition values` for `home.homeDirectory`:** don't set `home.username` or `home.homeDirectory` when home-manager runs as a NixOS module. They come from `users.users.<name>`.
- **Home-manager fails because a file already exists** (e.g. `~/.gitconfig`): delete or move the old file, or set `home-manager.backupFileExtension = "backup";`.
- **`home-manager-<user>.service` not found:** the running system predates the home-manager config, or `home-manager.users` names the wrong user. Check with:
  ```bash
  nix eval .#nixosConfigurations.malevich.config.home-manager.users --apply builtins.attrNames
  ```
- **Shell, `PATH` or alias changes not showing:** open a new terminal. `home.sessionVariables` may need a re-login.
- **Unfree package refused:** add it to `nixpkgs.config.allowUnfreePredicate` in `modules/nixos/`.

## Adding a new host (later)

1. Install NixOS on the machine and copy its `hardware-configuration.nix` to `hosts/<newhost>/`.
2. Create `hosts/<newhost>/default.nix`. Keep it thin and reuse `modules/`.
3. Add `nixosConfigurations.<newhost> = mkHost { hostname = "<newhost>"; user = "<user>"; };` and a matching entry in `checks`.
4. `nix flake check` builds every host, so shared-module changes are caught everywhere.
