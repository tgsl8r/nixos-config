{
  description = "hello: a Python project managed by uv";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAll = f: lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      # Nix provides python + uv; uv manages the dependencies in .venv (see .envrc)
      devShells = forAll (
        _: pkgs: {
          default = pkgs.mkShell {
            packages = [
              pkgs.python314
              pkgs.uv
            ];
            env = {
              UV_PYTHON = "${pkgs.python314}/bin/python";
              UV_PYTHON_DOWNLOADS = "never";
            }
            # Shared libraries that compiled wheels (numpy etc.) expect from a normal distro
            // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
              LD_LIBRARY_PATH = lib.makeLibraryPath [
                pkgs.stdenv.cc.cc.lib
                pkgs.zlib
              ];
            };
          };
        }
      );

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
