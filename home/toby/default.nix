{ pkgs, ... }:
{
  # One module per topic; raw config files live next to the module that uses them.
  imports = [
    ./git.nix
  ];

  home = {
    stateVersion = "26.11"; # don't change

    packages = with pkgs; [
      # nix tooling
      nixd
      nixfmt
      statix
      deadnix
      nvd

      # terminal
      jq
      helix
      claude-code
    ];
  };
}
