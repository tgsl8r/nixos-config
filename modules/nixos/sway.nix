# sway: session entry for the display manager, sway-session.target, portals, polkit,
# dconf. Its config and session services are in home/<user>/desktop.
_: {
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    # Native Wayland only (`xwayland disable` in the sway config)
    xwayland.enable = false;
    # Tools come from home-manager instead of the default foot/swaylock/dmenu set
    extraPackages = [ ];
  };

  # waylock (the `lock` script) authenticates through PAM
  security.pam.services.waylock = { };

  # bluetui, notif
  hardware.bluetooth.enable = true;
}
