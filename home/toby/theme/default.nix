# Light/dark switching shared by foot, neovim, GNOME/GTK and (later) the sway desktop.
# The script keeps its state in ~/.local/state/theme; see theme.sh for details.
{ lib, pkgs, ... }:
let
  theme = pkgs.writeShellApplication {
    name = "theme";
    text = builtins.readFile ./theme.sh;
    runtimeInputs = with pkgs; [
      coreutils
      gnused
      gawk
      procps # pgrep, pkill
      systemd # busctl
      glib # gsettings
    ];
    # Programs it signals (nvim, swaymsg, makoctl, qutebrowser) are found on the
    # user's PATH, and skipped when they aren't installed.
  };
in
{
  home.packages = [ theme ];

  # foot.ini includes ~/.local/state/theme/foot.ini and won't start without it.
  # Switching to the current mode is a no-op when the state is complete, so this only
  # writes missing state (first run, or after a new colour file is added).
  home.activation.themeState = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${lib.getExe theme} "$(${lib.getExe theme} get)"
  '';
}
