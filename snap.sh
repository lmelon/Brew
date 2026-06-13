#!/bin/zsh
exec "$(cd "$(dirname "$0")" && pwd)/code/snap.sh" "$@"
