# dwl, configured and patched at build time from home/<user>/desktop/dwl (docs/dwl.md).
# Session: /etc/xdg/dwl-session, started from the greeter; services hang off dwl-session.target.
{
  config,
  lib,
  pkgs,
  user,
  ...
}:
let
  dir = ../../home + "/${user}/desktop/dwl";
  dwl = config.programs.dwl.package;

  startup = pkgs.writeShellApplication {
    name = "dwl-startup";
    text = builtins.readFile ./dwl-startup.sh;
    runtimeInputs = with pkgs; [
      dbus
      systemd
      coreutils
    ];
  };
in
{
  programs.dwl = {
    enable = true;
    package =
      (pkgs.dwl.override {
        configH = dir + "/config.h";
        enableXWayland = false;
      }).overrideAttrs
        (old: {
          # `git format-patch v0.9` series from ~/projects/dwl, applied in name order
          patches =
            (old.patches or [ ])
            ++ lib.filter (lib.hasSuffix ".patch") (lib.filesystem.listFilesRecursive (dir + "/patches"));
        });
  };

  # The module's script, replaced: our -s command, and the session stopped when dwl exits
  environment.etc."xdg/dwl-session".text = lib.mkForce ''
    #!${pkgs.runtimeShell}
    export XDG_CURRENT_DESKTOP=dwl XDG_SESSION_TYPE=wayland
    # dwl's and dwl-startup's errors to the journal (journalctl --user -t dwl) instead of the TTY
    ${lib.getExe dwl} -s ${lib.getExe startup} 2> >(${pkgs.systemd}/bin/systemd-cat -t dwl -p err)
    # Stops dwl-session.target (BindsTo) and every service PartOf graphical-session.target
    ${pkgs.systemd}/bin/systemctl --user stop graphical-session.target
  '';

  # What programs.sway brings and programs.dwl doesn't (wayland-session.nix), so dropping sway changes nothing
  security.polkit.enable = true;
  programs.dconf.enable = true;
  services.graphical-desktop.enable = true;
  services.xserver.desktopManager.runXdgAutostartIfNone = true;
  xdg.portal = {
    wlr.enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
}
