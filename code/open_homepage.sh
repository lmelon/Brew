#!/bin/zsh

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/desc_lib.sh"

ensure_desc "$1"
DESC_FILE="$BASE/desc/$1.txt"

url=$(grep -m1 '^Homepage:' "$DESC_FILE" | cut -d' ' -f2-)
if [[ -z "$url" ]]; then
    url=$(grep -m1 '^URL:' "$DESC_FILE" | cut -d' ' -f2-)
fi

if [[ -n "$url" ]]; then
    open "$url"
fi
