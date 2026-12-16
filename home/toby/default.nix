{ pkgs, ... }:
{
  imports = [
    ./git.nix
    ./shell
    ./ssh.nix
  ];

  xdg.enable = true;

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
