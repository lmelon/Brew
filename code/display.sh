#!/bin/zsh

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/desc_lib.sh"

ensure_desc "$1"
bat --style=header,grid,numbers "$BASE/desc/$1.txt"
