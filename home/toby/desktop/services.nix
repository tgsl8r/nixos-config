# Session services, bound to graphical-session.target via wayland.systemd.target (session.nix).
{ config, pkgs, ... }:
let
  lock = "${config.home.profileDirectory}/bin/lock -fork-on-lock";
  state = "${config.xdg.stateHome}/theme";
  # swayidle runs commands with only bash on PATH
  wlopm = "${pkgs.wlopm}/bin/wlopm";
in
{
  services = {
    # Notifications: D-Bus activated on the first notification
    mako = {
      enable = true;
      settings = {
        font = "monospace 12";
        anchor = "top-right";
        margin = 8;
        padding = 10;
        border-size = 0;
        border-radius = 0;
        width = 400;
        height = 150;
        icons = 0;
        sort = "-time";
        layer = "overlay";
        default-timeout = 5000;
        ignore-timeout = 1;
        max-visible = 5;
        # Colours and format from the theme script; global options only
        include = "${state}/mako";
        # tctl volume/brightness OSD: bar line only, brief, kept out of history
        "app-name=tctl" = {
          format = "%b";
          default-timeout = 1500;
          history = 0;
        };
        # notif info: no app name, room for one line per output, kept out of history
        "app-name=notif" = {
          format = "<b>%s</b>\\n%b";
          height = 400;
          history = 0;
        };
        # poweralertd: body only, the title is just the battery model
        "app-name=poweralertd" = {
          format = "%b";
        };
        "urgency=critical" = {
          border-size = 2;
          default-timeout = 0;
        };
      };
    };

    # Output layouts. Find descriptions with: nix run nixpkgs#wlr-randr
    kanshi = {
      enable = true;
      settings = [
        {
          # Built-in 14" 1920x1200
          output = {
            criteria = "eDP-1";
            mode = "1920x1200@60Hz";
            scale = 1.0;
          };
        }
        {
          # Desk ultrawide, matched by description
          output = {
            criteria = "AOC U34E2M *";
            mode = "3440x1440";
            scale = 1.0;
          };
        }
        {
          profile.name = "laptop";
          profile.outputs = [
            {
              criteria = "eDP-1";
              status = "enable";
              position = "0,0";
            }
          ];
        }
        {
          # Laptop on the left, bottom edges aligned (1440 - 1200 = 240)
          profile.name = "desk";
          profile.outputs = [
            {
              criteria = "eDP-1";
              status = "enable";
              position = "0,240";
            }
            {
              criteria = "AOC U34E2M *";
              status = "enable";
              position = "1920,0";
            }
          ];
        }
        {
          # Any other single external display: to the right
          profile.name = "other";
          profile.outputs = [
            {
              criteria = "eDP-1";
              status = "enable";
              position = "0,0";
            }
            {
              criteria = "*";
              status = "enable";
              position = "1920,0";
            }
          ];
        }
      ];
    };

    # Idle: lock, screens off, suspend on battery. Lid suspend is logind's (host power.nix).
    swayidle = {
      enable = true;
      timeouts = [
        {
          timeout = 300;
          command = lock;
        }
        {
          timeout = 330;
          command = ''${wlopm} --off "*"'';
          resumeCommand = ''${wlopm} --on "*"'';
        }
        {
          timeout = 900;
          command = ''[ "$(${pkgs.coreutils}/bin/cat /sys/class/power_supply/AC/online)" = 0 ] && ${pkgs.systemd}/bin/systemctl suspend-then-hibernate'';
        }
      ];
      events = {
        before-sleep = lock;
        inherit lock;
      };
    };

    cliphist = {
      enable = true;
      allowImages = true;
    };

    # Battery and AC notifications from UPower (enabled in the host power.nix)
    # Line power ignored: the battery's charging/discharging notification covers plug/unplug
    poweralertd = {
      enable = true;
      extraArgs = [
        "-i"
        "line power"
      ];
    };

    # polkit password prompts
    polkit-gnome.enable = true;
  };

  # `idle-inhibit on` swaps swayidle for this: no idle timeouts, still locks before sleep
  systemd.user.services.idle-inhibit = {
    Unit = {
      Description = "swayidle with idle timeouts off (idle-inhibit)";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
      Conflicts = [ "swayidle.service" ];
    };
    Service = {
      ExecStart = "${pkgs.swayidle}/bin/swayidle -w -C /dev/null before-sleep '${lock}' lock '${lock}'";
      Restart = "on-failure";
    };
  };

  programs.foot.server.enable = true;
}
