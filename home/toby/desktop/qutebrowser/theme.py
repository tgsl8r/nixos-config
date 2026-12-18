# Bamboo colours for the qutebrowser UI, sourced from config.py.
# The mode comes from ~/.local/bin/theme (~/.local/state/theme/mode); `theme`
# runs `:config-source` in a running qutebrowser when the mode changes.
import os

PALETTES = {
    "dark": {  # Bamboo vulgaris
        "background": "#252623",
        "background-alt": "#2f312c",
        "background-attention": "#383b35",
        "current-line": "#383b35",
        "selection": "#dbb651",
        "selection-foreground": "#252623",
        "foreground": "#f1e9d2",
        "foreground-alt": "#838781",
        "foreground-attention": "#e75a7c",
        "comment": "#838781",
        "cyan": "#70c2be",
        "green": "#8fb573",
        "orange": "#ff9966",
        "blue": "#57a5e5",
        "purple": "#aaaaff",
        "red": "#e75a7c",
        "yellow": "#dbb651",
    },
    "light": {  # Bamboo light
        "background": "#fafae0",
        "background-alt": "#eaead0",
        "background-attention": "#e4e4cc",
        "current-line": "#dadac2",
        "selection": "#a77b00",
        "selection-foreground": "#fafae0",
        "foreground": "#3a4238",
        "foreground-alt": "#838781",
        "foreground-attention": "#c72a3c",
        "comment": "#838781",
        "cyan": "#188a9e",
        "green": "#27850b",
        "orange": "#df5926",
        "blue": "#1745d5",
        "purple": "#8a4adf",
        "red": "#c72a3c",
        "yellow": "#a77b00",
    },
}


def current_mode():
    state = os.environ.get("XDG_STATE_HOME") or os.path.expanduser("~/.local/state")
    try:
        with open(os.path.join(state, "theme", "mode")) as f:
            return "light" if f.read().strip() == "light" else "dark"
    except OSError:
        return "dark"


mode = current_mode()
p = PALETTES[mode]

# Pages that support it follow the mode (may need a restart on older QtWebEngine)
c.colors.webpage.preferred_color_scheme = mode
c.colors.webpage.bg = p["background"]

c.colors.completion.category.bg = p["background"]
c.colors.completion.category.border.bottom = p["selection"]
c.colors.completion.category.border.top = p["selection"]
c.colors.completion.category.fg = p["foreground"]
c.colors.completion.even.bg = p["background"]
c.colors.completion.odd.bg = p["background-alt"]
c.colors.completion.fg = p["foreground"]
c.colors.completion.item.selected.bg = p["selection"]
c.colors.completion.item.selected.border.bottom = p["selection"]
c.colors.completion.item.selected.border.top = p["selection"]
c.colors.completion.item.selected.fg = p["selection-foreground"]
c.colors.completion.item.selected.match.fg = p["selection-foreground"]
c.colors.completion.match.fg = p["orange"]
c.colors.completion.scrollbar.bg = p["background"]
c.colors.completion.scrollbar.fg = p["foreground"]

c.colors.downloads.bar.bg = p["background"]
c.colors.downloads.error.bg = p["background"]
c.colors.downloads.error.fg = p["red"]
c.colors.downloads.start.bg = p["background"]
c.colors.downloads.start.fg = p["foreground"]
c.colors.downloads.stop.bg = p["background"]
c.colors.downloads.stop.fg = p["green"]
c.colors.downloads.system.bg = "none"

c.colors.hints.bg = p["background"]
c.colors.hints.fg = p["purple"]
c.hints.border = "1px solid " + p["background-alt"]
c.colors.hints.match.fg = p["foreground-alt"]

c.colors.keyhint.bg = p["background"]
c.colors.keyhint.fg = p["purple"]
c.colors.keyhint.suffix.fg = p["selection"]

c.colors.messages.error.bg = p["background"]
c.colors.messages.error.border = p["background-alt"]
c.colors.messages.error.fg = p["red"]
c.colors.messages.info.bg = p["background"]
c.colors.messages.info.border = p["background-alt"]
c.colors.messages.info.fg = p["comment"]
c.colors.messages.warning.bg = p["background"]
c.colors.messages.warning.border = p["background-alt"]
c.colors.messages.warning.fg = p["red"]

c.colors.prompts.bg = p["background"]
c.colors.prompts.border = "1px solid " + p["background-alt"]
c.colors.prompts.fg = p["cyan"]
c.colors.prompts.selected.bg = p["selection"]
c.colors.prompts.selected.fg = p["selection-foreground"]

c.colors.statusbar.caret.bg = p["background"]
c.colors.statusbar.caret.fg = p["orange"]
c.colors.statusbar.caret.selection.bg = p["background"]
c.colors.statusbar.caret.selection.fg = p["orange"]
c.colors.statusbar.command.bg = p["background"]
c.colors.statusbar.command.fg = p["blue"]
c.colors.statusbar.command.private.bg = p["background"]
c.colors.statusbar.command.private.fg = p["foreground-alt"]
c.colors.statusbar.insert.bg = p["background-attention"]
c.colors.statusbar.insert.fg = p["foreground-attention"]
c.colors.statusbar.normal.bg = p["background"]
c.colors.statusbar.normal.fg = p["foreground"]
c.colors.statusbar.passthrough.bg = p["background"]
c.colors.statusbar.passthrough.fg = p["orange"]
c.colors.statusbar.private.bg = p["background-alt"]
c.colors.statusbar.private.fg = p["foreground-alt"]
c.colors.statusbar.progress.bg = p["foreground"]
c.colors.statusbar.url.error.fg = p["red"]
c.colors.statusbar.url.fg = p["foreground"]
c.colors.statusbar.url.hover.fg = p["cyan"]
c.colors.statusbar.url.success.http.fg = p["green"]
c.colors.statusbar.url.success.https.fg = p["green"]
c.colors.statusbar.url.warn.fg = p["yellow"]

c.colors.tabs.bar.bg = p["current-line"]
c.colors.tabs.even.bg = p["current-line"]
c.colors.tabs.even.fg = p["foreground"]
c.colors.tabs.odd.bg = p["current-line"]
c.colors.tabs.odd.fg = p["foreground"]
c.colors.tabs.indicator.error = p["red"]
c.colors.tabs.indicator.start = p["orange"]
c.colors.tabs.indicator.stop = p["green"]
c.colors.tabs.indicator.system = "none"
c.colors.tabs.selected.even.bg = p["background"]
c.colors.tabs.selected.even.fg = p["foreground"]
c.colors.tabs.selected.odd.bg = p["background"]
c.colors.tabs.selected.odd.fg = p["foreground"]
c.colors.tabs.pinned.even.bg = p["current-line"]
c.colors.tabs.pinned.even.fg = p["foreground"]
c.colors.tabs.pinned.odd.bg = p["current-line"]
c.colors.tabs.pinned.odd.fg = p["foreground"]
c.colors.tabs.pinned.selected.even.bg = p["background"]
c.colors.tabs.pinned.selected.even.fg = p["foreground"]
c.colors.tabs.pinned.selected.odd.bg = p["background"]
c.colors.tabs.pinned.selected.odd.fg = p["foreground"]
