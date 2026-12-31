# Baseline for every host; other modules here are opt-in, imported per host.
{ user, ... }:
{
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

  # Merges across modules; list unfree packages next to where they are used
  nixpkgs.config.allowUnfreePackages = [ "claude-code" ];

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
