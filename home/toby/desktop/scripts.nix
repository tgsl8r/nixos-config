# Desktop helper scripts. strict = false for scripts written without `set -euo pipefail`.
# Programs from the system or the running session (bluetoothctl, wpctl,
# systemctl, tlpctl) come from the inherited PATH.
{
  config,
  lib,
  pkgs,
  ...
}:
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
  power = mk "power" {
    strict = true;
    exclude = [ "SC2012" ];
    deps = with pkgs; [
      gawk
      powertop
    ];
  };

  scripts = [
    lock
    idle-inhibit
    (mk "settings" {
      deps = [
        pkgs.foot
        config.programs.tmux.package
        config.programs.btop.package
        config.programs.wiremix.package
        pkgs.systemctl-tui
        pkgs.impala
        pkgs.bluetui
      ];
    })
    (mk "menusys" {
      deps = [
        pkgs.fuzzel
        pkgs.libnotify
        lock
        idle-inhibit
        power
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
        satty
        wl-clipboard
        gawk
        libnotify
        xdg-utils
      ];
    })
    (mk "notif" {
      exclude = [ "SC2001" ];
      deps = with pkgs; [
        mako
        libnotify
        jq
        gawk
        iproute2
        iw
      ];
    })
    (mk "tctl" {
      deps = with pkgs; [
        brightnessctl
        libnotify
        gawk
      ];
    })
    power
    (mk "bm" {
      strict = true;
      deps = with pkgs; [
        buku
        fzf
        fuzzel
        jq
        gawk
        sqlite
        wl-clipboard
        xdg-utils
        util-linux
      ];
    })
    (mk "vm" {
      strict = true;
      deps = with pkgs; [
        quickemu
        qemu-utils
        virt-viewer
        fzf
        socat
        gawk
        gnused
        util-linux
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
