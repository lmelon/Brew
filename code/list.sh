#!/bin/zsh

# Preview URLs: Cmd+Shift+click in Ghostty, or press ctrl-o to open homepage
. "$(dirname "$0")/env.sh"

brew list | fzf --ansi \
    --preview-window 'right:70%' \
    --preview="$CODE/display.sh {}" \
    --bind "ctrl-o:execute-silent($CODE/open_homepage.sh {})" \
    --header 'ctrl-o: open homepage'
