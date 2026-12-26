# sway: login (greetd), sway-session.target, portals, polkit, dconf, udisks.
# Its config and session services are in home/<user>/desktop.
{ config, pkgs, ... }:
{
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    # Native Wayland only (`xwayland disable` in the sway config)
    xwayland.enable = false;
    extraPackages = [ ];
  };

  # sway by default on every login; F3 picks another session (dwl)
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd sway --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
  };

  # waylock (the `lock` script) authenticates through PAM
  security.pam.services.waylock = { };

  # mnt/umnt (udisksctl), no automount
  services.udisks2.enable = true;

  # bluetui, notif
  hardware.bluetooth.enable = true;
}
