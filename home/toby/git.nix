_: {
  programs.git = {
    enable = true;
    lfs.enable = true;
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
    ignores = [
      ".direnv/"
      "result"
      "result-*"
      ".DS_Store"
    ];
  };
}
