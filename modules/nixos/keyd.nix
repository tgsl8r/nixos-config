# Key remapping below the compositor (works in the TTY, GDM, GNOME and sway alike).
# Tap/hold and chord remaps aren't possible with xkb, so they can't live in sway config.
_: {
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        # Copilot key (firmware sends Meta+Shift+F23) -> Right Meta
        "leftmeta+leftshift+f23" = "rightmeta";

        # Caps Lock: Escape when tapped, Control when held
        capslock = "overload(control, esc)";

        # Escape becomes Caps Lock
        esc = "capslock";
      };
    };
  };
}
