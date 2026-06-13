#!/bin/zsh

. "$(dirname "$0")/env.sh"

rg --color=always --line-number --no-heading --smart-case "${*:-}" $BASE/desc/* |
    fzf --ansi \
        --color "hl:-1:underline,hl+:-1:underline:reverse" \
        --delimiter : \
        --preview 'bat --color=always {1} --highlight-line {2}' \
        --preview-window 'up,70%,border-bottom,+{2}+3/3,~3' \
        --bind 'enter:become(bat {1} +{2})'
