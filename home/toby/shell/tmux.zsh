# tmux helpers

alias ta='tmux attach -t'
alias tad='tmux attach -d -t'
alias ts='tmux new-session -s'
alias tl='tmux list-sessions'
alias tksv='tmux kill-server'
alias tkss='tmux kill-session -t'

# Plain `tmux` attaches to the last session, or starts a new one if there is none.
# With arguments it is just tmux.
tmux() {
    if (( $# )); then
        command tmux "$@"
    else
        command tmux attach 2>/dev/null || command tmux new-session
    fi
}

# tds - create or attach to a session named after the current directory
tds() {
    # current directory without leading path
    local dir=${PWD##*/}
    # md5 hash for the full working directory path
    local md5=$(printf '%s' "$PWD" | md5sum | cut -d ' ' -f 1)
    # human friendly unique session name for this directory
    local session_name="${dir}-${md5:0:6}"
    # create or attach to the session
    tmux new -Ads "$session_name"
    # switch to session if new
    tmux switchc -t "$session_name"
}

# tmx - jump to a session with fzf, or create/switch to the named one
tmx() {
    [ -n "$ZLE_STATE" ] && trap 'zle reset-prompt' EXIT
    local tmux item
    # The tmux binary, not the wrapper function above
    tmux=${commands[tmux]}
    [[ -n $tmux ]] || { echo "tmux not found" >&2; return 1; }
    if [ -z "$1" ] ; then
        item="$($tmux list-sessions -F '#{session_name}' |\
            fzf --header jump-to-session --preview "$tmux capture-pane -pt {}")" || return 2
    else
        item="$1"
    fi
    (
        # Restore the standard std* file descriptors for tmux.
        # https://unix.stackexchange.com/a/512979/22339
        exec </dev/tty; exec <&1;
        if [ -z "$TMUX" ] ; then
            # Not inside tmux: attach, creating the session if needed.
            $tmux new-session -As "$item"
        else
            # Attempt to create a new session in case there none with that name.
            $tmux new-session -ds "$item" 2>/dev/null || true
            $tmux switch-client -t "$item"
        fi
    )
}
