# Zkratky z Omarchy bashe ($OMARCHY_PATH/default/bash/aliases) přenesené do fish
status is-interactive; or return

if command -q eza
    alias ls 'eza -lh --group-directories-first --icons=auto'
    alias lsa 'ls -a'
    alias lt 'eza --tree --level=2 --long --icons --git'
    alias lta 'lt -a'
end
alias ff "fzf --preview 'bat --style=numbers --color=always {}'"
alias decompress 'tar -xzf'

abbr -a .. 'cd ..'
abbr -a ... 'cd ../..'
abbr -a .... 'cd ../../..'
abbr -a g git
abbr -a gcm 'git commit -m'
abbr -a gcam 'git commit -a -m'
abbr -a gcad 'git commit -a --amend'
abbr -a d docker
abbr -a h herdr
abbr -a t 'tmux attach || tmux new -s Work'
alias cx 'printf "\033[2J\033[3J\033[H"; and claude --permission-mode auto'
