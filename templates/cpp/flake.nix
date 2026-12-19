{
  description = "hello: a C++ project built with CMake";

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
            nativeBuildInputs = with pkgs; [
              cmake
              ninja
            ];
            # Libraries, e.g. fmt or openssl (found by find_package)
            buildInputs = [ ];
            doCheck = true;
          };
        }
      );

      devShells = forAll (
        system: pkgs: {
          default = pkgs.mkShell {
            # c++, cmake, ninja and the package's libraries
            inputsFrom = [ self.packages.${system}.default ];
          };
        }
      );

      # `nix flake check` builds the package and runs ctest
      checks = forAll (system: _: { inherit (self.packages.${system}) default; });

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
