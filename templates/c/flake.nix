{
  description = "hello: a C project built with make";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAll = f: lib.genAttrs systems (system: f system nixpkgs.legacyPackages.${system});
    in
    {
      packages = forAll (
        _: pkgs: {
          default = pkgs.stdenv.mkDerivation {
            pname = "hello";
            version = "0.1.0";
            src = ./.;
            # Libraries, e.g. openssl (add pkg-config to nativeBuildInputs)
            buildInputs = [ ];
            makeFlags = [ "PREFIX=${placeholder "out"}" ];
            doCheck = true;
          };
        }
      );

      devShells = forAll (
        system: pkgs: {
          default = pkgs.mkShell {
            # cc, make and the package's libraries
            inputsFrom = [ self.packages.${system}.default ];
            # `bear -- make` writes compile_commands.json for clangd
            packages = [ pkgs.bear ];
          };
        }
      );

      # `nix flake check` builds the package and runs `make check`
      checks = forAll (system: _: { inherit (self.packages.${system}) default; });

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
