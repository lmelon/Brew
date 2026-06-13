#!/bin/zsh

ensure_desc() {
    local entry="$1"
    mkdir -p "$BASE/desc"
    local desc_file="$BASE/desc/$entry.txt"

    if [[ ! -s $desc_file ]]; then
        local name=$(echo $entry | cut -d'@' -f1)

        local data=$(cat "$FORMULA_JSON" | jq -r ".[] | select(.name == \"$name\")")
        if [[ ! -z $data ]]; then
            echo $data | mustache "$CODE/desc.mustache" >$desc_file
        fi

        data=$(cat "$CASK_JSON" | jq -r ".[] | select(.token == \"$name\")")
        if [[ ! -z $data ]]; then
            echo $data | mustache "$CODE/cask.mustache" >$desc_file
        fi
    fi
}
