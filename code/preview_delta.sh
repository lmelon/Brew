#!/bin/zsh

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/git_lib.sh"
. "$(dirname "$0")/info_lib.sh"

if [[ -n "$2" ]]; then
    start_commit="$1"
    end_commit="$2"
else
    read -r start_commit end_commit <<<"$(delta_commits "$1")"
fi

cache_file=$(ensure_delta_preview "$start_commit" "$end_commit" "${WITH_VERSION:-false}")
count=$(delta_cache_count "$cache_file")
print -r -- "+${count:-0} packages"
bat --style=header,grid,numbers "$cache_file"
