
# ░█▀█░█░░░▀█▀░█▀█░█▀▀░█▀▀░█▀▀░
# ░█▀█░█░░░░█░░█▀█░▀▀█░█▀▀░▀▀█░
# ░▀░▀░▀▀▀░▀▀▀░▀░▀░▀▀▀░▀▀▀░▀▀▀░


## User
# Trailing space: expand aliases after sudo too
alias sudo="sudo "

## Navigation
# Dir stack
alias d='dirs -v'
for index ({0..9}) alias "$index"="cd +${index}"; unset index

## Applications
# Icons come from programs.eza.icons, which aliases `eza` itself
alias l="eza -lah"
alias lt="eza -laTh"
alias lg="eza -lah --git --git-repos-no-status"
alias v="nvim"
