# User-wide build toolchains. Project-specific libraries and tools go in dev shells.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # C
    gcc
    gnumake

    # Rust
    rustup

    # Python: global REPL/scripts; script deps via `uv run --with`
    (python3.withPackages (ps: [ ps.ipython ]))
  ];

  programs = {
    helix.enable = true;

    claude-code = {
      enable = true;
      # Merge declared settings into ~/.claude/settings.json; Claude Code also writes it
      mutableSettings = true;
    };

    uv = {
      enable = true;
      # Always use the Nix python above (or a dev shell's), never a downloaded one
      settings = {
        python-downloads = "never";
        python-preference = "only-system";
      };
    };
  };
}
