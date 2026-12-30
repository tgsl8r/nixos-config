{ lib, user, ... }:
{
  imports = [
    ./containers.nix
    ./dwl.nix
    ./flatpak.nix
    ./fonts.nix
    ./gaming.nix
    ./keyd.nix
    ./virtualisation.nix
  ];

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 30d";
    };
  };

  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "claude-code"
      "steam"
      "steam-unwrapped"
    ];

  programs = {
    git.enable = true;

    zsh = {
      enable = true;
      enableGlobalCompInit = false;
      # starship draws the prompt
      promptInit = "";
    };

    # nh: nicer rebuilds, and shows a package diff before switching
    nh = {
      enable = true;
      flake = "/home/${user}/nix-config";
    };
  };
}
