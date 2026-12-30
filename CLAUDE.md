# nix-config

Flake managing NixOS + home-manager. One host today (malevich); more hosts will be added under hosts/.

## Layout
- hosts/<host>/  host-specific config and hardware
- modules/nixos/ default.nix is the baseline for every host; other modules are opt-in, imported by hosts/<host>/default.nix
- home/<user>/   home-manager config

## Rules
- Definition of done: `nix flake check` passes, plus `nvd diff /run/current-system result` after `nixos-rebuild build --flake .#<host>`. Show me the diff summary.
- Never run switch/boot/sudo. I activate changes myself.
- `git add` new files before building (flakes ignore untracked files).
- Never run `git commit` or `git push`. I commit changes myself.
- Prefer an existing NixOS/home-manager module over adding a raw package.
- Look options up against the pinned nixpkgs (nixd, `nix eval`, or the module source
  in the store) before using them. Do not guess options or config fields. Check for renames and deprecations.
- No imperative fixes. A change isn't done until it's in this repo.
- Never put secrets in the repo.

## Gotchas
(add an entry each time a mistake repeats)
