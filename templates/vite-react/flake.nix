{
  description = "hello: a TypeScript + React app built with Vite";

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
      npm = lib.importJSON ./package.json;
    in
    {
      # The built static site (dist/)
      packages = forAll (
        _: pkgs: {
          default = pkgs.buildNpmPackage {
            pname = npm.name;
            inherit (npm) version;
            src = ./.;
            # Dependencies come from package-lock.json, so there is no hash to update
            npmDeps = pkgs.importNpmLock { npmRoot = ./.; };
            inherit (pkgs.importNpmLock) npmConfigHook;
            installPhase = ''
              runHook preInstall
              cp -r dist $out
              runHook postInstall
            '';
          };
        }
      );

      devShells = forAll (
        _: pkgs: {
          default = pkgs.mkShell {
            # nodejs ships npm
            packages = [ pkgs.nodejs ];
          };
        }
      );

      # `nix flake check` builds the site (tsc + vite build)
      checks = forAll (system: _: { inherit (self.packages.${system}) default; });

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
