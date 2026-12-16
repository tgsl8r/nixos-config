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

    # nh: nicer rebuilds, and shows a package diff before switching
    nh = {
      enable = true;
      flake = "/home/${user}/nix-config";
    };
  };
}
