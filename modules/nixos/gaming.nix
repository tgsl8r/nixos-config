# Steam with Proton; GE-Proton and protontricks for problem games.
{ pkgs, ... }:
{
  nixpkgs.config.allowUnfreePackages = [
    "steam"
    "steam-unwrapped"
  ];

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
      protontricks.enable = true;
    };
    # Use per game with launch option `gamemoderun %command%`
    gamemode.enable = true;
  };
}
