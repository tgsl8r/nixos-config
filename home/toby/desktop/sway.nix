# sway config (plain files) and the light/dark colour files the theme script copies.
# sway itself, its session and sway-session.target come from modules/nixos/sway.nix.
{ pkgs, ... }:
let
  colors = app: file: {
    "${app}/colors-dark${file}".source = ./colors/${app}-dark${file};
    "${app}/colors-light${file}".source = ./colors/${app}-light${file};
  };
in
{
  xdg.configFile = {
    "sway/config".source = ./sway/config;
    "sway/config.d".source = ./sway/config.d;
  }
  // colors "sway" ""
  // colors "mako" ""
  // colors "zathura" ""
  // colors "fuzzel" ".ini";

  # Session services run under sway and dwl: both session targets pull in graphical-session.target
  wayland.systemd.target = "graphical-session.target";

  # Keep in step with `seat * xcursor_theme` in sway/config.d/input
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
  };
  gtk.enable = true;
  dconf.settings."org/gnome/desktop/interface" = {
    cursor-theme = "Adwaita";
    cursor-size = 24;
  };
}
