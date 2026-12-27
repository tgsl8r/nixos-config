# Desktop apps, default applications and XDG user dirs.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  state = "${config.xdg.stateHome}/theme";
in
{
  programs = {
    fuzzel = {
      enable = true;
      settings = {
        main = {
          # Colours from the theme script
          include = "${state}/fuzzel.ini";
          font = "monospace:size=12";
          icons-enabled = "no";
          prompt = ''"󰲋 "'';
          dpi-aware = "no";
          use-bold = "no";
          anchor = "top-left";
          x-margin = 8;
          y-margin = 8;
          inner-pad = 5;
          vertical-pad = 10;
          horizontal-pad = 10;
        };
        dmenu.exit-immediately-if-empty = "yes";
        border = {
          width = 0;
          radius = 0;
        };
        key-bindings = {
          delete-line-forward = "none";
          next = "Down Control+j";
          prev = "Up Control+k";
          next-page = "Shift+j";
          prev-page = "Shift+k";
        };
      };
    };

    zathura = {
      enable = true;
      # Colours from the theme script, which also reloads running instances
      extraConfig = "include ${state}/zathura";
      options = {
        statusbar-h-padding = 0;
        statusbar-v-padding = 0;
        page-padding = 1;
        selection-clipboard = "clipboard";
      };
      mappings = {
        u = "scroll half-up";
        d = "scroll half-down";
        D = "toggle_page_mode";
        r = "reload";
        R = "rotate";
        K = "zoom in";
        J = "zoom out";
        i = "recolor";
        p = "print";
        g = "goto top";
      };
    };

    qutebrowser = {
      enable = true;
      extraConfig = builtins.readFile ./qutebrowser/config.py;
    };

    mpv.enable = true;
    yt-dlp.enable = true;
    imv.enable = true;
    satty = {
      enable = true;
      # Ctrl+S saves next to menushot's saves; Enter copies; both exit
      settings.general = {
        output-filename = "~/Pictures/screenshots/edit-%Y%m%d-%H%M%S.png";
        copy-command = "${pkgs.wl-clipboard}/bin/wl-copy";
        early-exit = [
          "copy"
          "save"
        ];
        # Default is empty in 0.22.0, despite the README
        actions-on-enter = [ "save-to-clipboard" ];
      };
    };

    password-store = {
      enable = true;
      # wl-clipboard for `pass -c`; no X11 or passmenu (qute-pass uses fuzzel)
      package = pkgs.pass.override {
        x11Support = false;
        waylandSupport = true;
        dmenuSupport = false;
      };
    };
    gpg = {
      enable = true;
      homedir = "${config.xdg.dataHome}/gnupg";
    };
    # Settings menu tabs (Super+M)
    wiremix.enable = true;
    btop = {
      enable = true;
      # Terminal's 16 colours and background, so it follows foot's light/dark
      settings = {
        color_theme = "TTY";
        theme_background = false;
      };
    };
  };

  services.gpg-agent = {
    enable = true;
    pinentry.package = pkgs.pinentry-qt;
  };

  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    playerctl
    brightnessctl
    libnotify
    # Settings menu tabs (Super+M)
    impala
    bluetui
    systemctl-tui
    # Bookmarks; qutebrowser userscripts buku-open/buku-add
    buku
  ];

  xdg = {
    configFile = {
      "qutebrowser/theme.py".source = ./qutebrowser/theme.py;
      "qutebrowser/startpage".source = ./qutebrowser/startpage;
      "qutebrowser/all-sites.css".source = ./qutebrowser/all-sites.css;
      "qutebrowser/cycle-inputs.js".source = ./qutebrowser/cycle-inputs.js;
      "qutebrowser/userscripts/open-download" = {
        source = ./qutebrowser/userscripts/open-download;
        executable = true;
      };
      "qutebrowser/userscripts/buku-open" = {
        source = ./qutebrowser/userscripts/buku-open;
        executable = true;
      };
      "qutebrowser/userscripts/buku-add" = {
        source = ./qutebrowser/userscripts/buku-add;
        executable = true;
      };
    };

    userDirs = {
      enable = true;
      createDirectories = true;
    };

    mimeApps.enable = true;
    mimeApps.defaultApplications =
      let
        browser = "org.qutebrowser.qutebrowser.desktop";
        pdf = "org.pwmt.zathura.desktop";
        images = "imv.desktop";
        video = "mpv.desktop";
        all = app: types: lib.genAttrs types (_: app);
      in
      all pdf [
        "application/pdf"
        "application/epub+zip"
      ]
      // all browser [
        "x-scheme-handler/http"
        "x-scheme-handler/https"
        "text/html"
        "application/xhtml+xml"
      ]
      // all images [
        "image/png"
        "image/jpeg"
        "image/gif"
        "image/webp"
        "image/bmp"
        "image/tiff"
      ]
      // all video [
        "video/mp4"
        "video/x-matroska"
        "video/webm"
        "video/quicktime"
        "video/x-msvideo"
        "video/mpeg"
        "video/ogg"
      ];
  };
}
