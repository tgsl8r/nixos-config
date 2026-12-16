{ lib, user, ... }:
{
  imports = [
    ./keyd.nix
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

  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [ "claude-code" ];

  programs = {
    git.enable = true;

    # zsh is configured per user by home-manager; this provides the login shell,
    # /etc/shells and completions for system packages.
    zsh = {
      enable = true;
      # home-manager runs compinit; running it here too would double startup cost.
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
