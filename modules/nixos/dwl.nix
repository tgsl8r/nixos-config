# dwl, configured and patched at build time from home/<user>/desktop/dwl.
# Package only for now; the session and programs.dwl.enable come in phase 7b.
{
  lib,
  pkgs,
  user,
  ...
}:
let
  dir = ../../home + "/${user}/desktop/dwl";
in
{
  programs.dwl.package =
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
}
