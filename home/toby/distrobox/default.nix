# Distrobox: mutable distro containers for projects not yet on a flake (docs/distrobox.md)
{ config, ... }:
let
  # One $HOME shared by all boxes, apart from the real one (still mounted), so box toolchains don't clash with the host's
  boxHome = ".local/share/distrobox/home";
in
{
  programs.distrobox = {
    enable = true;
    settings = {
      container_manager = "podman";
      container_user_custom_home = "${config.home.homeDirectory}/${boxHome}";
      # The box home's links below point into the store
      container_additional_volumes = "/nix/store:/nix/store:ro";
    };

    # `distrobox assemble create --replace --file ~/.config/distrobox/containers.ini`
    containers.dev = {
      image = "docker.io/library/archlinux:latest";
      pull = true;
      entry = false;
      additional_packages = [
        "base-devel git ripgrep fd unzip wget"
        # nvim + what Mason and nvim-treesitter need
        "neovim tree-sitter-cli nodejs npm python"
      ];
    };
    # Would build boxes at every login; they're built by hand instead
    enableSystemdUnit = false;
  };

  # Host zsh config is shared via the real home; inside a box, read the box home's instead
  programs.zsh.envExtra = ''
    if [[ -n $CONTAINER_ID ]]; then ZDOTDIR=$HOME; fi
  '';

  home.file = {
    "${boxHome}/.zshrc".source = ./zshrc;
    # Same nvim config as the host; plugins and Mason tools stay in the box home
    "${boxHome}/.config/nvim".source =
      config.lib.file.mkOutOfStoreSymlink "${config.xdg.configHome}/nvim";
    # Notes vault the nvim config opens at ~/kb
    "${boxHome}/kb".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/kb";
  };
}
