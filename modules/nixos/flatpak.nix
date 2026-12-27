# Flatpak with flathub; apps are installed imperatively.
{ config, ... }:
{
  services.flatpak.enable = true;
  # GUI for browsing/installing flatpaks
  services.gnome.gnome-software.enable = true;

  systemd.services.flatpak-add-flathub = {
    description = "Add flathub flatpak remote";
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    path = [ config.services.flatpak.package ];
    script = "flatpak remote-add --system --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo";
    serviceConfig.Type = "oneshot";
  };
}
