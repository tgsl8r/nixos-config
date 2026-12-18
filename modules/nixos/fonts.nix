{ pkgs, ... }:
{
  fonts = {
    packages = with pkgs; [
      nerd-fonts.atkynson-mono
      # sans/serif and emoji fallback
      noto-fonts
      noto-fonts-color-emoji
    ];

    fontconfig.defaultFonts.monospace = [ "AtkynsonMono Nerd Font Mono" ];
  };
}
