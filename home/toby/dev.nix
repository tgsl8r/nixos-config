# User-wide build toolchains. Project-specific libraries and tools go in dev shells.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # C
    gcc
    gnumake

    # Rust
    rustup
  ];
}
