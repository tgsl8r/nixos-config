{ pkgs, ... }:
{
  imports = [
    ./desktop
    ./dev.nix
    ./distrobox
    ./foot.nix
    ./git.nix
    ./nvim.nix
    ./shell
    ./ssh.nix
    ./theme
    ./tmux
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
