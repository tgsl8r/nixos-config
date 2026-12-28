# Session-wide settings: the light/dark colour files the theme script copies, cursor/GTK,
# and the target session services hang off.
{ pkgs, ... }:
let
  colors = app: file: {
    "${app}/colors-dark${file}".source = ./colors/${app}-dark${file};
    "${app}/colors-light${file}".source = ./colors/${app}-light${file};
  };
in
{
  xdg.configFile = colors "mako" "" // colors "zathura" "" // colors "fuzzel" ".ini";

  # dwl-session.target pulls in graphical-session.target
  wayland.systemd.target = "graphical-session.target";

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
