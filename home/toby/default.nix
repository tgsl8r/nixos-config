{ pkgs, user, ... }:
{
  home.stateVersion = "26.11"; # don't change

   programs.git = {
      enable = true;
      settings = {
        user = {
          name = "Toby Slater";
          email = "toby@tgs.onl";
        };
        init.defaultBranch = "main";

        core.editor = "nvim";
        alias = {
          st = "status -sb";
          lg = "log --oneline --graph --decorate";
        };
      };

      # Global gitignore
      ignores = [ ".direnv/" "result" "result-*" ".DS_Store" ];
    };

  home.packages = with pkgs; [
    nixd nixfmt statix deadnix nvd jq # nix tooling
    claude-code
  ];
}
