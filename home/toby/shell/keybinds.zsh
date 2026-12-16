# Vi mode itself is set by programs.zsh.defaultKeymap.

# Edit the command line in $EDITOR with `v` in normal mode
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd v edit-command-line

bindkey -v '^?' backward-delete-char
bindkey -M viins "^A" beginning-of-line
bindkey -M vicmd "^A" beginning-of-line
bindkey -M viins "^E" end-of-line
bindkey -M vicmd "^E" end-of-line
