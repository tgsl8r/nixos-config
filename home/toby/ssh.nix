_: {
  programs.ssh = {
    enable = true;
    # Don't inherit home-manager's legacy defaults; set anything needed explicitly.
    enableDefaultConfig = false;

    settings."github.com" = {
      HostName = "github.com";
      PreferredAuthentications = "publickey";
      IdentityFile = "~/.ssh/tgs-gh";
    };
  };
}
