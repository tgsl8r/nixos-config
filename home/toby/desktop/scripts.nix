# Desktop helper scripts. strict = false for scripts written without `set -euo pipefail`.
# Programs from the system or the running session (swaymsg, nmcli, bluetoothctl, wpctl,
# systemctl, tlpctl) come from the inherited PATH.
{ lib, pkgs, ... }:
let
  mk =
    name:
    {
      deps ? [ ],
      strict ? false,
      exclude ? [ ],
    }:
    pkgs.writeShellApplication {
      inherit name;
      text = builtins.readFile ./scripts/${name}.sh;
      runtimeInputs = deps;
      excludeShellChecks = exclude;
      bashOptions = lib.optionals strict [
        "errexit"
        "nounset"
        "pipefail"
      ];
    };

  lock = mk "lock" { deps = [ pkgs.waylock ]; };
  idle-inhibit = mk "idle-inhibit" { deps = [ pkgs.libnotify ]; };

  scripts = [
    lock
    idle-inhibit
    (mk "dropdown" {
      deps = with pkgs; [
        jq
        foot
      ];
    })
    (mk "menusys" {
      # printf "$options" relies on \n escapes
      exclude = [ "SC2059" ];
      deps = [
        pkgs.fuzzel
        lock
        idle-inhibit
      ];
    })
    (mk "menunm" {
      deps = with pkgs; [
        fuzzel
        ripgrep
        gawk
        libnotify
      ];
    })
    (mk "menubt" {
      deps = with pkgs; [
        fuzzel
        ripgrep
        libnotify
      ];
    })
    (mk "menuclip" {
      deps = with pkgs; [
        fuzzel
        cliphist
        wl-clipboard
      ];
    })
    (mk "menushot" {
      deps = with pkgs; [
        fuzzel
        grim
        slurp
        swappy
        wl-clipboard
      ];
    })
    (mk "notif" {
      exclude = [ "SC2001" ];
      deps = with pkgs; [
        mako
        libnotify
        jq
        gawk
      ];
    })
    (mk "tctl" {
      deps = with pkgs; [
        brightnessctl
        libnotify
        gawk
      ];
    })
    (mk "power" {
      strict = true;
      exclude = [ "SC2012" ];
      deps = with pkgs; [
        gawk
        powertop
      ];
    })
    (mk "ff-backup" {
      strict = true;
      # awk programs in single quotes
      exclude = [ "SC2016" ];
      deps = with pkgs; [
        gnutar
        gawk
        procps
      ];
    })
  ];
in
{
  home.packages = scripts;
}
