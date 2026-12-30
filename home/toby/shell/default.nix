# zsh and in-terminal tools.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  projects = "${config.home.homeDirectory}/projects";
in
{
  programs = {
    zsh = {
      enable = true;
      dotDir = "${config.xdg.configHome}/zsh";

      history = {
        path = "${config.xdg.stateHome}/zsh/history";
        size = 10000;
        save = 10000;
        share = true;
        saveNoDups = true;
      };

      autocd = true;
      defaultKeymap = "viins";
      setOptions = [
        "NO_BEEP"
        "AUTO_PUSHD" # Push the current directory visited onto the stack
        "PUSHD_IGNORE_DUPS" # Do not add duplicate directories to the stack
        "PUSHD_SILENT" # Do not print the directory stack after pushd or popd
      ];

      # Directories `cd` searches (missing ones are skipped)
      cdpath = [
        projects
        "${projects}/tslater"
        "${projects}/obc"
      ];

      localVariables = {
        KEYTIMEOUT = 1;
        # `< file` views a file
        READNULLCMD = "less";
      };

      initContent = ''
        source ${./aliases.zsh}
        source ${./functions.zsh}
        source ${./completion.zsh}
        source ${./keybinds.zsh}
        source ${./git.zsh}
        source ${./tmux.zsh}
      '';

      syntaxHighlighting.enable = true;
    };

    starship = {
      enable = true;
      settings = lib.importTOML ./starship.toml;
    };

    fzf = {
      enable = true;
      defaultCommand = "fd --type f";
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    eza = {
      enable = true;
      icons = "auto";
      enableZshIntegration = false;
    };

    w3m = {
      enable = true;
      settings = {
        use_cookie = 1;
        accept_cookie = 1;
      };
    };

    fd.enable = true;
    ripgrep.enable = true;
    jq.enable = true;

    yazi = {
      enable = true;
      shellWrapperName = "y";
    };
  };

  home.packages = with pkgs; [
    zsh-completions

    # Used by the functions in functions.zsh
    bc # bcal
    _7zz # ex/mkex (7z, rar, iso)
    unzip # ex/mkex
    pv # dbak
    dialog # dbak
  ];
}
