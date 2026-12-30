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
├── modules/nixos/
│   ├── default.nix           # baseline applied to every host
│   └── <topic>.nix           # opt-in modules, imported by hosts/<host>/default.nix
├── home/<user>/
│   ├── default.nix           # home-manager entry point: imports one module per topic
│   ├── <topic>.nix | <topic>/ # e.g. git.nix, shell/; raw config files sit next to their module
│   └── desktop/              # dwl session, services, apps, helper scripts
├── templates/<name>/         # project flake templates (`nix flake init -t`)
├── docs/usage.md             # keybindings, helper commands, services, logs
├── docs/dwl.md               # dwl config and patches: change, export, rebuild, rebase
├── docs/templates.md         # project templates: spin off, develop, maintain
├── docs/distrobox.md         # existing projects in a distro container (escape hatch)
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
   - System-wide or host-level: `hosts/<host>/default.nix`, or a module in `modules/nixos/` (baseline in `default.nix`; anything optional in its own file, imported by each host that wants it).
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
  - home-manager options, e.g. finding `programs.git.lfs.enable`:
    ```
    nix repl
    :lf .
    hm = (nixosConfigurations.malevich.options.home-manager.users.type.getSubOptions [])
    hm.programs.git.lfs.<tab>
    hm.programs.git.lfs.enable.description
    ```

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

The config must be a writable checkout. `vim.pack` writes `nvim-pack-lock.json` into the config directory, which a read-only `/nix/store` link would break. Cloning it is part of [New machine setup](#new-machine-setup).

To update plugins, run `:lua vim.pack.update()` in neovim, then commit the lockfile in the nvim repo.

The nvim wrapper sets `NVIM_NO_MASON=1`, so the config uses the Nix-provided tools on its PATH instead of Mason. Elsewhere (the Mac) Mason installs them as before. Rust is the exception: rust-analyzer and nightly rustfmt come from rustup (installed by Nix, which patches downloaded toolchains to run on NixOS).

### Update the system

```bash
nix flake update
nixos-rebuild build --flake .#malevich
nvd diff /run/current-system result     # review what changed
nh os switch
git commit -am "flake: update inputs"
```

If an update breaks something, roll back with `git checkout flake.lock` and rebuild, or use `--rollback` to undo the activation.

If the update moves dwl to a new version, the build can fail in dwl's patch phase. Rebase the patch series first: [docs/dwl.md](docs/dwl.md#when-nixpkgs-updates-dwl).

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

## New machine setup

Everything the flake can't do: cloning, keys and secrets, and per-user tool state. Secrets never go in this repo; copy them from the old machine or a backup.

### 1. Install and first switch

1. Install NixOS (the graphical installer is fine) and set the user's password.
2. Get the config (HTTPS, as there's no SSH key yet). `nh` expects it at `~/nix-config`:
   ```bash
   nix-shell -p git --run 'git clone https://github.com/tgsl8r/nixos-config.git ~/nix-config'
   ```
   For a new host, add it (see [Adding a new host](#adding-a-new-host-later)). When reinstalling an existing host, copy the installer's new `/etc/nixos/hardware-configuration.nix` over `hosts/<host>/hardware-configuration.nix` (the disk UUIDs change), and update the LUKS device names in `hosts/<host>/default.nix` and `power.nix` (`boot.resumeDevice`). Then `git add` the changes.
3. First switch (no `nh` yet; the installer's config may not have flakes enabled):
   ```bash
   cd ~/nix-config
   sudo nixos-rebuild switch --flake .#<host> --option experimental-features 'nix-command flakes'
   ```
4. Reboot. That picks up zsh as the login shell, the new initrd (hibernate resume) and the login screen.

### 2. Keys and secrets

**SSH (GitHub).** `home/toby/ssh.nix` points `github.com` at `~/.ssh/tgs-gh`. Copy the key pair from the old machine, or make a new one and add the `.pub` to GitHub:
```bash
install -d -m 700 ~/.ssh
cp /path/to/tgs-gh /path/to/tgs-gh.pub ~/.ssh/ && chmod 600 ~/.ssh/tgs-gh
# or: ssh-keygen -t ed25519 -f ~/.ssh/tgs-gh
ssh -T git@github.com
git -C ~/nix-config remote set-url origin git@github.com:tgsl8r/nixos-config.git
```
No SSH agent runs: the key has no passphrase, so ssh reads it directly. If it gets one, enable home-manager's `services.ssh-agent`.

**GPG.** home-manager sets `GNUPGHOME=~/.local/share/gnupg` and runs gpg-agent with pinentry-qt. On the old machine export the keys and trust, then import them here:
```bash
# old machine
gpg --export-secret-keys --armor > secret-keys.asc
gpg --export-ownertrust > ownertrust.txt
# new machine (new shell, so GNUPGHOME is set)
gpg --import secret-keys.asc
gpg --import-ownertrust ownertrust.txt
shred -u secret-keys.asc
```

**pass.** The store lives in `~/.local/share/password-store` (`PASSWORD_STORE_DIR`, set by home-manager). Arch's default was `~/.password-store`, so copy from there or clone the store's git remote:
```bash
git clone <store-remote> ~/.local/share/password-store   # or copy the old ~/.password-store
pass                                                     # should list entries; decrypting needs the GPG key
```
qutebrowser's `,pp` uses this store.

### 3. Editor and toolchains

```bash
# neovim config (its own repo, shared with the Mac)
git clone git@github.com:tgsl8r/nvim.git ~/.config/nvim   # https://github.com/tgsl8r/nvim.git works without the SSH key
nvim   # first start installs the plugins pinned in nvim-pack-lock.json and compiles treesitter parsers

# Rust (rustup is installed by Nix; toolchains are per-user state)
rustup default stable
rustup component add rust-analyzer
rustup toolchain install nightly --component rustfmt   # nvim format-on-save uses `rustfmt +nightly`
```

### 4. Check the machine

- Desktop: log in and go through [docs/usage.md](docs/usage.md) (menus, theme toggle, lock, idle, kanshi).
- Power (malevich): `sudo tlp-stat -p -b` shows no warnings, charge thresholds 75/80, driver `amd-pstate-epp`; `tlpctl list` works.
- Hibernate: `systemctl hibernate`, then check it resumes into the session.
- Firefox tabs from the old machine, if wanted: `ff-backup backup` there, `ff-backup restore` here.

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
- **Unfree package refused:** add its name to `nixpkgs.config.allowUnfreePackages` in the module that uses it (the list merges across modules).

## Adding a new host (later)

1. Install NixOS on the machine and copy its `hardware-configuration.nix` to `hosts/<newhost>/`.
2. Create `hosts/<newhost>/default.nix`. Keep it thin: import the `modules/nixos/<topic>.nix` modules it needs.
3. Add `nixosConfigurations.<newhost> = mkHost { hostname = "<newhost>"; user = "<user>"; };` and a matching entry in `checks`.
4. `nix flake check` builds every host, so module changes are caught on every host that imports them.
