{
  description = "hello: a Go project";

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
          default = pkgs.buildGoModule {
            pname = "hello";
            version = "0.1.0";
            src = ./.;
            # null while go.mod has no dependencies; then lib.fakeHash and paste the hash from the error
            vendorHash = null;
          };
        }
      );

      devShells = forAll (
        system: pkgs: {
          default = pkgs.mkShell {
            # go and the package's libraries
            inputsFrom = [ self.packages.${system}.default ];
            packages = with pkgs; [
              gopls
              delve
              golangci-lint
            ];
          };
        }
      );

      # `nix flake check` builds the package, which runs `go test`
      checks = forAll (system: _: { inherit (self.packages.${system}) default; });

      formatter = forAll (_: pkgs: pkgs.nixfmt-tree);
    };
}
