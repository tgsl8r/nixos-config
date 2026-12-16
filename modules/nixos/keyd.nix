# Key remapping below the compositor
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
