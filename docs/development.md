# Development environments

How per-project toolchains work on this setup ("the Nix way"), and what's still to do. Project templates and how to use them: [templates.md](templates.md). Existing projects in a distro container meanwhile: [distrobox.md](distrobox.md). Remaining work: PLAN.md phase 6.

## What's in place

- `programs.direnv` with nix-direnv (`home/toby/shell/default.nix`); `.direnv/` is in the global gitignore (`home/toby/git.nix`).
- User-wide: `gcc`, `gnumake`, `rustup`, and `python3` (with IPython) + `uv` for scripts (`home/toby/dev.nix`). uv never downloads Pythons; script dependencies go inline (`uv run --with pkg`, `# /// script` blocks), PyPI-only CLIs via `uv tool install`. Project-specific libraries and tools are meant to come from dev shells.
- nvim's own tools (LSPs, formatters) come *after* the user's PATH, so a project shell's pinned versions win when nvim is started inside the project.

## How it works

**1. A `devShell` in the project's `flake.nix`** declares what the project needs, pinned by the project's own `flake.lock`:

```nix
{
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { nixpkgs, ... }:
    let
      forAll = f: nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ]
        (system: f nixpkgs.legacyPackages.${system});
    in {
      devShells = forAll (pkgs: {
        default = pkgs.mkShell {
          packages = with pkgs; [ python313 uv nodejs_22 cmake pkg-config ];
          buildInputs = with pkgs; [ openssl ];   # libraries: headers + pkg-config paths are wired up
          env.RUST_BACKTRACE = "1";
          shellHook = ''echo "dev shell ready"'';
        };
      });
    };
}
```

`nix develop` enters it by hand. Nothing is installed globally: the tools live in `/nix/store` and are only on PATH inside the shell.

**2. direnv + nix-direnv.** A one-line `.envrc` in the project, then `direnv allow` once:

```sh
use flake
```

`cd` into the project loads the shell's environment into the current zsh, and leaving unloads it. nix-direnv caches the environment (re-evaluated only when `flake.nix`/`flake.lock` change, so entering is instant after the first time) and registers GC roots, so garbage collection doesn't delete a project's toolchain.

**3. Editors follow.** nvim started inside the project inherits the environment.

## Rough edges on NixOS

- **Prebuilt binaries.** pip wheels with compiled extensions, npm packages that download a binary, and tools that fetch their own toolchain expect a normal Linux layout (`/lib64` loader, `/usr/lib`) and fail on NixOS. Either get the thing from nixpkgs (pure), or enable `programs.nix-ld`, a compatibility layer that makes most prebuilt binaries work. Python + uv + wheels is the usual reason to enable it.
- **Projects you don't own.** You can't commit a flake to someone else's repo:
  - Keep the flake untracked and add it to `.git/info/exclude`. Flakes only see git-tracked files, so use `use flake path:.` in `.envrc`.
  - Or keep the flake elsewhere and point at it: `use flake ~/shells/foo`.
  - Or use a plain `shell.nix` with `use nix`.
- **First entry is slow:** evaluating the flake and downloading the toolchain. Cached afterwards.
- **Per-project pinning costs disk:** each project's `flake.lock` pins its own nixpkgs. Run `nix flake update` now and then to keep them close.

## Per language

- **Rust:** rustup (user-wide) stays the default. When a project needs an exact toolchain, its flake provides one via `rust-overlay` or `fenix` (stable, nightly or a pinned version, with rust-analyzer and rustfmt), and direnv puts it ahead of rustup on PATH. Native libraries a crate links (`openssl`, `libudev`, ...) go in `buildInputs` with `pkg-config`. The global gcc doesn't cover those.
- **Python:** either nixpkgs' `python3.withPackages` (pure, limited to what nixpkgs packages), or the shell provides `python` + `uv` and a normal `.venv` lives inside the project. The second is realistic for most projects and is where nix-ld is needed.
- **Node:** the shell provides `nodejs` and the package manager (`pnpm`/`yarn`); `node_modules` works as usual. Packages that download native binaries are a nix-ld case.
- **C/C++/CMake:** `cmake`, `ninja` and the libraries in the shell. clangd needs `compile_commands.json` as usual.

## Exploring a new project

Explore inside a flake from day one rather than in a container first; solidifying then means tightening that flake, with no translation step.

1. **Default: a scratch flake.** Start from a template (`nix flake init -t ...`) and edit the `packages` list as you go; direnv reloads on save. `nix shell nixpkgs#foo` tries a tool once without touching the flake.
2. **Prebuilt binaries: `programs.nix-ld`.** Covers most "only works on a normal distro" cases (wheels, downloaded binaries) without leaving the Nix setup.
3. **Escape hatch: rootless podman + distrobox** (`modules/nixos/containers.nix`, `home/toby/distrobox/`; manual: [distrobox.md](distrobox.md)). For vendor SDKs, stacks nixpkgs can't handle, or running an upstream project exactly as its docs describe. Distrobox shares `$HOME`, Wayland, audio and devices, so it suits terminal and GUI/audio work better than devcontainers. Results still get written back into a flake.

Why not containers first:
- Host nvim can't see a container's toolchain, so LSPs lose the project environment.
- Moving from container to flake means mapping apt names to nixpkgs and finding NixOS incompatibilities late, and projects tend to stay in the container.
- On the Mac, containers run in an aarch64 VM, which breaks "same `flake.nix` on both machines".

## Why it suits this setup

The same `flake.nix` works on the work Mac with only Nix installed (no nix-darwin needed for dev shells), so project environments are identical on both machines. That replaces mise, which only pinned versions, not whole package sets.

## To do (PLAN.md phase 6)

1. [x] **Flake templates** (`templates/`): rust, go, python (uv), c (make), cpp (CMake), vite-react. Manual: [templates.md](templates.md).
2. **`programs.nix-ld`:** enable it, likely when Python work starts.
3. **Shells for projects that aren't ours:** pick a convention (`~/shells/<project>` vs untracked flake + `.git/info/exclude`).
4. **Old mise tools:** pluginval and clap-validator (audio plugin validators) and node/python versions move into the relevant project shells.
5. [x] **Escape hatch:** podman + distrobox, set up early so existing projects can carry on ([distrobox.md](distrobox.md)).
6. **Optional:** `devenv` (higher-level layer with services such as postgres); `nix-index` + `comma` (`, cowsay` runs any tool once without installing it).
7. **Mac:** install Nix there (with or without nix-darwin) so the same shells work.
