{
  description = "hello: a Rust project";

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
      cargo = lib.importTOML ./Cargo.toml;
    in
    {
      packages = forAll (
        _: pkgs: {
          default = pkgs.rustPlatform.buildRustPackage {
            pname = cargo.package.name;
            inherit (cargo.package) version;
            src = ./.;
            cargoLock.lockFile = ./Cargo.lock;
            # Native libraries a crate links, e.g. openssl (add pkg-config to nativeBuildInputs)
            buildInputs = [ ];
          };
        }
      );

      devShells = forAll (
        system: pkgs: {
          default = pkgs.mkShell {
            # cargo, rustc and the package's libraries
            inputsFrom = [ self.packages.${system}.default ];
            packages = with pkgs; [
              rust-analyzer
              clippy
              rustfmt
            ];
            env.RUST_SRC_PATH = "${pkgs.rustPlatform.rustLibSrc}";
          };
        }
      );

      # `nix flake check` builds the package, which runs `cargo test`
      checks = forAll (system: _: { inherit (self.packages.${system}) default; });

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
