# foot terminal.
{ config, ... }:
{
  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "monospace:size=12";
        pad = "2x2";
        # Light/dark is driven by the theme script, which writes this file
        # and signals running foot processes.
        include = "${config.xdg.stateHome}/theme/foot.ini";
      };

      url.launch = "xdg-open \${url}";

      mouse.hide-when-typing = "yes";

      # Colours: Bamboo (https://github.com/ribru17/bamboo.nvim)
      colors-dark = {
        background = "252623";
        foreground = "f1e9d2";
        selection-background = "5b5e5a";
        selection-foreground = "f1e9d2";
        cursor = "0f0800 fff8f0";

        regular0 = "1c1e1b";
        regular1 = "e75a7c";
        regular2 = "8fb573";
        regular3 = "dbb651";
        regular4 = "57a5e5";
        regular5 = "aaaaff";
        regular6 = "70c2be";
        regular7 = "f1e9dc";

        bright0 = "5b5e5a";
        bright1 = "e75a7c";
        bright2 = "8fb573";
        bright3 = "dbb651";
        bright4 = "57a5e5";
        bright5 = "aaaaff";
        bright6 = "70c2be";
        bright7 = "fff8f0";
      };

      colors-light = {
        background = "fafae0";
        foreground = "3a4238";
        selection-background = "a1a7a0";
        selection-foreground = "3a4238";
        cursor = "fff8f0 0f0800";

        regular0 = "dadac2";
        regular1 = "c72a3c";
        regular2 = "27850b";
        regular3 = "a77b00";
        regular4 = "1745d5";
        regular5 = "8a4adf";
        regular6 = "188a9e";
        regular7 = "3a4238";

        bright0 = "c7c7af";
        bright1 = "c72a3c";
        bright2 = "27850b";
        bright3 = "a77b00";
        bright4 = "1745d5";
        bright5 = "8a4adf";
        bright6 = "188a9e";
        bright7 = "252623";
      };
    };
  };

  home.sessionVariables.TERMINAL = "foot";
}
