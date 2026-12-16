# Packaged by ./default.nix with writeShellApplication, which adds the shebang,
# strict mode (errexit, nounset, pipefail) and the runtime PATH.
#
# theme: one light/dark switch for foot, neovim, sway, fuzzel, mako, zathura and
# qutebrowser (Bamboo), plus GTK's light/dark preference.
#
#   theme                 print the current mode
#   theme dark|light      switch everything to that mode
#   theme toggle          switch to the other mode
#   theme apply           re-send the current mode everywhere (e.g. after login)
#
# State: ~/.local/state/theme/mode. foot.ini includes ~/.local/state/theme/foot.ini,
# so new foot servers start in the right mode; running ones get SIGUSR1/SIGUSR2.
# sway, fuzzel, mako and zathura include ~/.local/state/theme/{sway,fuzzel.ini,mako,
# zathura}, copies of their colors-dark/colors-light files. A switch sends the sway
# colours with swaymsg, runs `makoctl reload` and asks running zathuras to re-read
# their config over D-Bus; fuzzel reads its file on every launch.
# qutebrowser's theme.py reads the mode file itself; a running qutebrowser gets
# `:config-source`. GTK: gsettings color-scheme (GTK4/libadwaita, and Firefox and
# others through the settings portal) and gtk-theme Adwaita/Adwaita-dark (GTK3).
# Running neovim instances are told to `set background=...` over their RPC sockets.
# neovim calls this script when 'background' changes there (see the nvim config),
# so the toggle works from either side. Switching to the mode already set is a
# no-op, which stops neovim -> theme -> neovim loops.

STATE_DIR=${XDG_STATE_HOME:-$HOME/.local/state}/theme
MODE_FILE=$STATE_DIR/mode
FOOT_FILE=$STATE_DIR/foot.ini
CONF=${XDG_CONFIG_HOME:-$HOME/.config}

# state file <- source per mode (missing sources are skipped)
copies() {
    printf '%s\n' \
        "sway       $CONF/sway/colors-$1" \
        "fuzzel.ini $CONF/fuzzel/colors-$1.ini" \
        "mako       $CONF/mako/colors-$1" \
        "zathura    $CONF/zathura/colors-$1"
}

current() {
    local m
    m=$(cat "$MODE_FILE" 2>/dev/null || true)
    [[ $m == light ]] && echo light || echo dark
}

write_state() {
    mkdir -p "$STATE_DIR"
    printf '%s\n' "$1" >"$MODE_FILE"
    printf '# Written by the theme script; do not edit.\ninitial-color-theme=%s\n' "$1" >"$FOOT_FILE"
    local name src
    while read -r name src; do
        if [[ -f $src ]]; then cp -f "$src" "$STATE_DIR/$name"; fi
    done < <(copies "$1")
}

state_complete() {
    local name src
    [[ -f $FOOT_FILE ]] || return 1
    while read -r name src; do
        [[ ! -f $src || -f $STATE_DIR/$name ]] || return 1
    done < <(copies "$(current)")
}

notify_sway() {
    local file=$STATE_DIR/sway cmds
    [[ -f $file ]] && command -v swaymsg >/dev/null || return 0
    # One command per line, comment lines dropped ('#' inside a line is a colour),
    # joined with ';' for a single call
    cmds=$(sed -e '/^[[:space:]]*#/d' -e '/^[[:space:]]*$/d' "$file" | paste -sd ';')
    [[ -n $cmds ]] && swaymsg -q -- "$cmds" >/dev/null 2>&1 || true
}

notify_mako() {
    command -v makoctl >/dev/null && pgrep -u "$USER" -x mako >/dev/null || return 0
    makoctl reload >/dev/null 2>&1 || true
}

notify_foot() {
    local sig=USR1
    [[ $1 == light ]] && sig=USR2
    # Signalling the server switches all its clients and future ones too.
    pkill "-$sig" -u "$USER" -x foot 2>/dev/null || true
}

notify_nvim() {
    local sock
    for sock in "${XDG_RUNTIME_DIR:-/run/user/$UID}"/nvim.*.0; do
        [[ -S $sock ]] || continue
        timeout 2 nvim --server "$sock" --remote-expr "execute('set background=$1')" \
            >/dev/null 2>&1 || true
    done
}

notify_zathura() {
    command -v busctl >/dev/null || return 0
    local name
    # Each running zathura owns org.pwmt.zathura.PID-<pid> on the session bus
    for name in $(busctl --user list --no-legend 2>/dev/null |
        awk '$1 ~ /^org\.pwmt\.zathura\.PID-/ {print $1}'); do
        timeout 2 busctl --user call "$name" /org/pwmt/zathura org.pwmt.zathura \
            SourceConfig >/dev/null 2>&1 || true
    done
}

notify_qutebrowser() {
    # Only if one is running: `qutebrowser :cmd` would otherwise start a new one
    pgrep -u "$USER" -x qutebrowser >/dev/null || return 0
    qutebrowser ':config-source' >/dev/null 2>&1 &
}

notify_gtk() {
    command -v gsettings >/dev/null || return 0
    local scheme=prefer-dark gtk=Adwaita-dark
    [[ $1 == light ]] && scheme=prefer-light gtk=Adwaita
    gsettings set org.gnome.desktop.interface color-scheme "$scheme" 2>/dev/null || true
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk" 2>/dev/null || true
}

switch() {
    local mode=$1 force=${2:-}
    [[ $mode == "$(current)" && -z $force ]] && state_complete && return 0
    write_state "$mode"
    notify_foot "$mode"
    notify_sway
    notify_mako
    notify_zathura
    notify_qutebrowser
    notify_gtk "$mode"
    command -v nvim >/dev/null && notify_nvim "$mode"
    return 0
}

case ${1:-get} in
    get)        current ;;
    dark|light) switch "$1" ;;
    toggle)     if [[ $(current) == dark ]]; then switch light; else switch dark; fi ;;
    apply)      switch "$(current)" force ;;
    -h|--help|help)
        cat <<'EOF'
theme                 print the current mode
theme dark|light      switch everything to that mode
theme toggle          switch to the other mode
theme apply           re-send the current mode everywhere (e.g. after login)
EOF
        ;;
    *)          echo "usage: theme [get|dark|light|toggle|apply]" >&2; exit 2 ;;
esac
