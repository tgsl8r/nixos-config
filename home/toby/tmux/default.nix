# tmux. Order in the generated tmux.conf: home-manager's settings, tmux.conf,
# then each plugin (its @options first), then extraConfig.
{ lib, pkgs, ... }:
{
  programs.tmux = {
    enable = true;
    # C-f C-f sends a literal C-f
    prefix = "C-f";
    baseIndex = 1;
    keyMode = "vi";
    mouse = true;
    # tmux's own terminfo inside; foot's true colour is declared in tmux.conf
    terminal = "tmux-256color";
    # sensible would set 0, but leaves home-manager's default of 10 alone
    escapeTime = 0;

    plugins = with pkgs.tmuxPlugins; [
      sensible
      tmux-fzf
      {
        plugin = tilish;
        extraConfig = ''
          # Off: app launching belongs to the compositor (Super-based binds), not tmux.
          set -g @tilish-dmenu 'off'
          set -g @tilish-default 'main-vertical'
          set -g @tilish-shiftnum '!@#$%^&*()'
        '';
      }
      {
        plugin = minimal-tmux-status;
        extraConfig = ''
          set -g @minimal-tmux-bg "#878787"
          set -g @minimal-tmux-justify "left"
          set -g @minimal-tmux-indicator-str " ‡ "
          set -g @minimal-tmux-indicator true
          set -g @minimal-tmux-status "top"
          set -g @minimal-tmux-status-right-extra " | %y/%m/%d %H:%M"
        '';
      }
    ];

    # Overrides that must come after the plugins
    extraConfig = ''
      bind-key -n 'M-q' kill-pane
    '';
  };

  # Between home-manager's settings (mkBefore) and the plugins (default order)
  xdg.configFile."tmux/tmux.conf".text = lib.mkOrder 600 (builtins.readFile ./tmux.conf);
}
