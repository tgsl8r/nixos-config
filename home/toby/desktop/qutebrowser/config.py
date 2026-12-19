# qutebrowser config. Settings live here only: autoconfig.yml (written by :set)
# is not loaded, so use :set for experiments and copy keepers into this file.
config.load_autoconfig(False)

# Colours: Bamboo light/dark from ~/.local/bin/theme's mode (theme.py). Sourced
# rather than imported so `:config-source` (run by `theme`) re-reads it.
config.source("theme.py")

c.fonts.default_family = "monospace"
c.fonts.default_size = "12pt"

startpage = (config.configdir / "startpage" / "index.html").as_uri()
c.url.start_pages = [startpage]
c.url.default_page = startpage

# footclient waits until the window closes, which qutebrowser needs
c.editor.command = ["footclient", "nvim", "{file}"]

c.colors.webpage.darkmode.enabled = False

# Tor browsing
# c.content.proxy = 'socks5://localhost:9050/'
c.url.searchengines = {
    "DEFAULT": "https://start.duckduckgo.com/?q={}",
    "aw": "https://wiki.archlinux.org/?search={}",
    "gh": "https://github.com/{unquoted}",
    "ghs": "https://github.com/search?q={}",
    "r": "https://www.reddit.com/r/{unquoted}",
    "rs": "https://www.reddit.com/search?q={}",
    "wiki": "https://en.wikipedia.org/wiki/{}",
    "gg": "https://www.google.com/search?q={}",
    "yt": "https://www.youtube.com/results?search_query={}",
}

# From the old autoconfig.yml
c.downloads.remove_finished = 5000
c.tabs.show = "multiple"
c.tabs.padding = {"top": 15, "bottom": 15, "left": 8, "right": 8}
c.statusbar.padding = {"top": 5, "bottom": 5, "left": 5, "right": 5}
config.bind("J", "tab-prev")
config.bind("K", "tab-next")

# Toggle the forced-colour stylesheet for all sites
config.bind(
    ",t",
    'config-cycle content.user_stylesheets ~/.config/qutebrowser/all-sites.css ""',
)

# pass (password-store) with fuzzel; qute-pass is bundled with qutebrowser
PASS = "spawn --userscript qute-pass --dmenu-invocation 'fuzzel --dmenu'"
config.bind(",pp", PASS)
config.bind(",pu", PASS + " --username-only")
config.bind(",pP", PASS + " --password-only")

# Play in mpv (yt-dlp for streaming sites)
config.bind(",m", "spawn mpv {url}")
config.bind(",M", "hint links spawn mpv {hint-url}")

# Open a downloaded file: pick with fuzzel, open with xdg-open
# (~/.config/qutebrowser/userscripts/open-download)
config.bind(",d", "spawn --userscript open-download")

# buku bookmarks (userscripts/buku-open, buku-add)
config.bind(",b", "spawn --userscript buku-open")
config.bind(",B", "spawn --userscript buku-open -t")
config.bind(",a", "spawn --userscript buku-add")

# Cycle inputs
config.bind("gi", "jseval -q -f ~/.config/qutebrowser/cycle-inputs.js")
