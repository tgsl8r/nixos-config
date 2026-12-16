{ pkgs, ... }:
{
  fonts = {
    packages = [ pkgs.nerd-fonts.atkynson-mono ];

    fontconfig.defaultFonts.monospace = [ "AtkynsonMono Nerd Font Mono" ];
  };
}
