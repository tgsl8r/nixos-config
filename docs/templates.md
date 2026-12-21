# Project templates

Starter flakes in `templates/`, exposed as this flake's `templates` output. Background on dev shells and direnv: [development.md](development.md).

| Template | Stack | Inside the shell | `nix build` / `nix flake check` |
| --- | --- | --- | --- |
| `rust` | cargo, rustc, clippy, rustfmt, rust-analyzer | `cargo run`, `cargo test`, `cargo clippy` | binary; runs `cargo test` |
| `go` | go, gopls, delve, golangci-lint | `go run .`, `go test ./...`, `golangci-lint run` | binary; runs `go test` |
| `python` | python 3.14, uv | `uv sync`, `uv run hello`, `pytest` | none (see Python below) |
| `c` | cc, make, bear | `make`, `make check`, `bear -- make` | binary; runs `make check` |
| `cpp` | c++, cmake, ninja | `cmake -B build -G Ninja`, `cmake --build build`, `ctest --test-dir build` | binary; runs ctest |
| `vite-react` | nodejs, npm | `npm install`, `npm run dev`, `npm run build`, `npm run lint` | static site (`dist/`); runs `tsc` + `vite build` |

Every flake has the same shape: `nixpkgs` pinned by `flake.lock`, `x86_64-linux` + `aarch64-darwin`, a `devShells.default`, `formatter` (`nix fmt`), and, except Python, `packages.default` + `checks`. Compiled templates build the dev shell from the package (`inputsFrom`), so a library added to the package is in the shell too.

## Spin off a project

```sh
mkdir foo && cd foo
nix flake init -t ~/nix-config#rust   # won't overwrite existing files
git init && git add -A                # flakes only see tracked files
direnv allow                          # first entry downloads the toolchain
```

Rename `hello` (`grep -rn hello .` finds every place):

| Template | Where |
| --- | --- |
| `rust` | `Cargo.toml` `name` (the flake reads it), then `cargo build` once to update `Cargo.lock` |
| `go` | `go.mod` module path, `pname` in `flake.nix`, `.gitignore` |
| `python` | `pyproject.toml` `name` + script, `src/hello/`, the test import, then `uv lock` |
| `c` | `BIN` in `Makefile`, `pname` in `flake.nix` |
| `cpp` | `project()` and the target in `CMakeLists.txt`, `pname` in `flake.nix` |
| `vite-react` | `package.json` `name` (the flake reads it), `<title>`, then `npm install` |

Also set `description` in `flake.nix`. Then `nix flake check` and the first commit, including `flake.lock`.

## Develop

- `cd` in: direnv loads the shell; nvim started there uses its tools. Without direnv: `nix develop`.
- Editing `flake.nix` or `flake.lock` reloads the shell on the next prompt.
- **Language dependencies** go through the language's own tool: `cargo add`, `go get`, `uv add`, `npm install <pkg>`.
- **Native libraries** (openssl, sqlite, ...) go in the package's `buildInputs`, with `pkgs.pkg-config` in `nativeBuildInputs` if the build looks them up that way. In Python and Vite, which have no package, put them in the shell's `packages`.
- **Extra tools** for the shell only (a CLI, a debugger) go in the shell's `packages`.
- **New files must be `git add`ed** before `nix build` / `nix flake check` see them.
- `nix build` → `./result`; `nix run` runs the binary; `nix flake check` builds and tests from a clean copy, the same as CI would.

Per template:

- **Rust:** toolchain is nixpkgs' rustc (it takes precedence over the user-wide rustup inside the project). For nightly or an exact version, switch to `rust-overlay` or `fenix` (see development.md).
- **Go:** `vendorHash = null` only works while there are no dependencies. After the first `go get`: set `vendorHash = lib.fakeHash;`, run `nix build`, paste the hash from the error. Repeat whenever `go.sum` changes.
- **Python:** uv owns `.venv` and `uv.lock`; `.envrc` puts `.venv/bin` on PATH. The shell pins uv to Nix's python (`UV_PYTHON`, downloads off), so keep `requires-python` and `.python-version` matching it. Compiled wheels find `libstdc++`/`zlib` through `LD_LIBRARY_PATH`; add libraries there if a wheel wants more. For a Nix package, use uv2nix or `buildPythonApplication` with nixpkgs' versions of the dependencies.
- **C:** `bear -- make` writes `compile_commands.json` for clangd (re-run after adding files). `make clean` removes `build/`.
- **C++:** CMake writes `build/compile_commands.json`, which clangd finds. Libraries go in `buildInputs` and are found by `find_package`.
- **Vite:** `nix build` reads `package-lock.json` directly (`importNpmLock`), so there is no hash to maintain. Commit the lockfile after every `npm install`.

## Maintain

| Task | Command |
| --- | --- |
| Update nixpkgs (toolchain, libraries) | `nix flake update`, then `nix flake check`; commit `flake.lock` |
| Move to a new NixOS release | change `nixos-26.11` in `inputs.nixpkgs.url`, then as above |
| Update language dependencies | `cargo update` · `go get -u ./... && go mod tidy` (then the vendorHash) · `uv lock --upgrade` · `npm update` (`npm outdated` to see majors) |
| Format the flake | `nix fmt` |
| Check the Mac build too | `nix flake check --all-systems` (evaluates only; building needs a Mac) |
| Reclaim space from an old project | `rm -rf .direnv` drops its GC root; then `nix-collect-garbage` |

Update nixpkgs and dependencies as separate commits, so a breakage points at one or the other. Keep projects roughly in step with this repo's nixpkgs to share store paths.

## Changing the templates

They live in `templates/<name>/` here and are plain files: edit them, `git add`, and try one out with `nix flake init -t ~/nix-config#<name>` in a temp directory, then `nix flake check`. Regenerate the lockfiles with the tools when bumping versions (`cargo generate-lockfile`, `uv lock`, `npm install --package-lock-only`). Projects already created from a template don't change.
