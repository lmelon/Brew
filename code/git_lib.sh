#!/bin/zsh

FORMULA_GIT_PATH="db/index/formula.txt"

list_snapshot_dates() {
    git -C "$ROOT" log --format=%cs --reverse -- "$FORMULA_GIT_PATH" \
        | awk '!seen[$0]++'
}

snapshot_hash_at_date() {
    local date="$1"
    git -C "$ROOT" log -1 --format=%H --before="${date} 23:59:59" -- "$FORMULA_GIT_PATH"
}

snapshot_at_date() {
    local hash=$(snapshot_hash_at_date "$1")
    [[ -n "$hash" ]] || return 1
    git -C "$ROOT" show "${hash}:${FORMULA_GIT_PATH}"
}
