# dwl: config, patches and rebuilding

dwl has no runtime config and no reload. Its `config.h` and patches are compiled in, so every change is a rebuild, a switch and a fresh login.

| What | Where |
| --- | --- |
| Config | `home/toby/desktop/dwl/config.h` |
| Patch series (applied in name order) | `home/toby/desktop/dwl/patches/*.patch` |
| Package override | `modules/nixos/dwl.nix` |
| Workbench for making and rebasing patches | `~/projects/dwl`, branch `nix` (not in this repo) |

**How the build works.** The nixpkgs dwl package fetches the pinned release (currently `v0.9`; check with `nix eval --raw .#nixosConfigurations.malevich.pkgs.dwl.version`). The override in `modules/nixos/dwl.nix` applies every patch, copies `config.h` over the source and builds without XWayland. Nix fails the build on any hunk that doesn't apply.

**The repo is the source of truth.** The workbench is disposable: it can be rebuilt from the patch series at any time (see [Set up the workbench](#set-up-the-workbench)).

## The patches

| # | Patch | From | Notes |
| --- | --- | --- | --- |
| 0001 | pertag | dwl-patches `pertag-20261215-666a0c4` | |
| 0002 | movestack | dwl-patches `movestack-0.8` | |
| 0003 | simpleborders | dwl-patches `simpleborders-20261115-5f12a5c` | |
| 0004 | customfloat | dwl-patches `customfloat_main-5f12a5c` | Fixed: x/y `-1` centres on the monitor (upstream left the window at 0,0) |
| 0005 | spawnorfocus | dwl-patches `spawnorfocus` | Fixed: upstream read the match string one past the end of the array |
| 0006 | hide-cursor-when-typing | dwl-patches `hide-cursor-when-typing` | One hand-merged hunk in `axisnotify` |
| 0007 | Lid switch | own | `lid_output` off while the lid is closed, unless it's the only output |
| 0008 | Light/dark colours | own | Palette from `~/.local/state/theme/mode`, re-read on `SIGUSR1` |
| 0009 | Centre floating windows | own | New floating windows no rule places (dialogs, fixed-size) open centred |

Upstream patches were applied with `--exclude=config.def.h`: we never build from `config.def.h`, so their options are set in our `config.h` instead.

## Change config.h only

No workbench needed.

```bash
$EDITOR home/toby/desktop/dwl/config.h
nix build .#nixosConfigurations.malevich.config.programs.dwl.package   # fast compile check
nixos-rebuild build --flake .#malevich && nvd diff /run/current-system result
nh os switch
```

Then log out and back in. To try it before switching, build it in the workbench and run it nested (see [Test in the workbench](#test-in-the-workbench)).

## Set up the workbench

Once per machine, or to start over. The branch is rebuilt from the series in this repo:

```bash
cd ~/projects
git clone https://codeberg.org/dwl/dwl
git clone --depth 1 https://codeberg.org/dwl/dwl-patches    # only needed to add upstream patches
cd dwl
git switch -c nix v0.9                                       # the version nixpkgs pins
git am ~/nix-config/home/toby/desktop/dwl/patches/*.patch
```

## Test in the workbench

```bash
cd ~/projects/dwl
cp ~/nix-config/home/toby/desktop/dwl/config.h .
nix develop ~/nix-config#nixosConfigurations.malevich.pkgs.dwl -c make WAYLAND_SCANNER=wayland-scanner
./dwl
```

- Inside a running session dwl opens as a window: keys, layouts, rules, colours. `pkill -USR1 -x dwl` re-reads the theme mode.
- The lid switch can only be tested in a real dwl session.
- `config.h` and the build output are in dwl's `.gitignore`, so they never end up in a patch.
- `make` needs `WAYLAND_SCANNER=wayland-scanner`, as the nixpkgs package passes it.

## Change the patches

Work on the `nix` branch, one commit per patch. Then [export](#export-and-rebuild).

**Add an upstream patch** from `dwl-patches/patches/<name>/`. Pick the file closest to our dwl version:

```bash
git am -3 --exclude=config.def.h ../dwl-patches/patches/<name>/<file>.patch
```

- `-3` falls back to a 3-way merge. Most upstream patches target other dwl versions, and plain `git am` refuses any context that doesn't match exactly.
- On a conflict: fix `dwl.c`, then `git add dwl.c && git am --continue`. `git am --abort` gives up.
- Add the options the patch put in `config.def.h` to our `config.h` (read them in the patch file).

**Write your own patch:** edit, build, test, then `git commit`. Add new options to `config.def.h` too, so the workbench still builds with the stock config.

**Fix an existing patch:** commit the fix as a fixup of that patch's commit, then fold it in:

```bash
git log --oneline v0.9..                    # find the commit
git add -p dwl.c                            # stage only the hunks for that patch
git commit --fixup=<commit>
git rebase --autosquash v0.9
```

**Remove a patch:** `git rebase -i v0.9` and drop its line, or `git revert` it and fold the revert in as above. Remove its options from `config.h`.

Before rewriting the branch, `git branch nix-backup` makes the way back `git reset --hard nix-backup`.

## Export and rebuild

```bash
cd ~/projects/dwl
git status                                  # must be clean: only commits are exported
rm -f ~/nix-config/home/toby/desktop/dwl/patches/*.patch
git format-patch --zero-commit --no-signature v0.9 -o ~/nix-config/home/toby/desktop/dwl/patches

cd ~/nix-config
git add -A home/toby/desktop/dwl/patches    # -A also stages deleted or renamed patches
nix build .#nixosConfigurations.malevich.config.programs.dwl.package
nix flake check
nixos-rebuild build --flake .#malevich && nvd diff /run/current-system result
nh os switch
```

- Delete the old files first. A changed commit subject means a new file name, and Nix would apply the stale copy too.
- `--zero-commit --no-signature` keep the files stable, so a rebase only shows the real changes in `git diff`.

## When nixpkgs updates dwl

After `nix flake update`, `nixos-rebuild build` fails in dwl's patch phase (`Hunk #n FAILED`), or in compile if wlroots' API changed. Rebase the series onto the new release:

```bash
nix eval --raw .#nixosConfigurations.malevich.pkgs.dwl.version     # e.g. 0.10

cd ~/projects/dwl
git branch nix-backup
git fetch --tags origin
git rebase --onto v0.10 v0.9 nix              # fix conflicts: git add, git rebase --continue
git diff v0.9 v0.10 -- config.def.h           # new or renamed options to copy into config.h
```

Then test in the workbench and export as above, with `v0.10` in place of `v0.9`. Also change `v0.9` in this file and in `modules/nixos/dwl.nix`.

Upstream patches you've already merged rarely need fetching again. If a conflict is in a patch you didn't write, a newer version of it in dwl-patches may help.

Until dwl is rebased you can't rebuild the system with the new lock file. Either keep the old `flake.lock` (`git checkout flake.lock`) or fix the series first.

## If a new build is broken

- Pick the previous generation in the boot menu, or `sudo nixos-rebuild switch --rollback`.
- A TTY always works (Ctrl+Alt+F2).
