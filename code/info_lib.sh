#!/bin/zsh

#!/bin/zsh

typeset -a _snapshot_commits
typeset -A _snapshot_dates

load_snapshots() {
    (( ${#_snapshot_commits[@]} > 0 )) && return 0

    while IFS=' ' read -r hash date; do
        _snapshot_commits+=("$hash")
        _snapshot_dates[$hash]=$date
    done < <(git -C "$ROOT" log --format='%H %cI' -- "$FORMULA_GIT_PATH")
}

delta_commits() {
    local n=$1
    load_snapshots
    local num=${#_snapshot_commits[@]}

    local start_index=$((n + 1))
    local end_index=$n

    if [[ $start_index -gt $num ]] || [[ $end_index -gt $num ]] || [[ $n -lt 1 ]]; then
        return 1
    fi

    echo "${_snapshot_commits[$start_index]} ${_snapshot_commits[$end_index]}"
}

commit_date() {
    load_snapshots
    echo "${_snapshot_dates[$1]}"
}

format_commit_date() {
    print -r -- "${${1/T/ }:0:16}"
}

new_packages_between_files() {
    local start_file=$1 end_file=$2 with_version=$3

    if [[ "$with_version" == "true" ]]; then
        comm -13 "$start_file" "$end_file"
        return
    fi

    local start_names end_names new_names
    start_names=$(mktemp)
    end_names=$(mktemp)
    new_names=$(mktemp)

    sed 's/@[^@]*$//' "$start_file" | sort >"$start_names"
    sed 's/@[^@]*$//' "$end_file" | sort >"$end_names"
    comm -13 "$start_names" "$end_names" >"$new_names"

    awk '
        BEGIN {
            while ((getline name < "'"$new_names"'") > 0) {
                new_names[name] = 1
            }
            close("'"$new_names"'")
        }
        {
            entry = $0
            name = entry
            sub(/@[^@]*$/, "", name)
            if (name in new_names) {
                print entry
            }
        }
    ' "$end_file"

    rm -f "$start_names" "$end_names" "$new_names"
}

new_packages_between() {
    local start_commit=$1 end_commit=$2 with_version=$3
    local start_tmp end_tmp
    start_tmp=$(mktemp)
    end_tmp=$(mktemp)

    snapshot_at_commit "$start_commit" >"$start_tmp" || return 1
    snapshot_at_commit "$end_commit" >"$end_tmp" || return 1
    new_packages_between_files "$start_tmp" "$end_tmp" "$with_version"
    local ret=$?
    rm -f "$start_tmp" "$end_tmp"
    return $ret
}

delta_cache_file() {
    local start_commit=$1 end_commit=$2 with_version=$3
    local cache_file="$BASE/delta/${start_commit}_${end_commit}"
    [[ "$with_version" == "true" ]] && cache_file+=".v"
    echo "${cache_file}.txt"
}

ensure_delta_preview() {
    local start_commit=$1 end_commit=$2 with_version=$3
    mkdir -p "$BASE/delta"
    local cache_file
    cache_file=$(delta_cache_file "$start_commit" "$end_commit" "$with_version")

    if [[ ! -s $cache_file ]]; then
        new_packages_between "$start_commit" "$end_commit" "$with_version" >"$cache_file"
        wc -l <"$cache_file" | tr -d ' ' >"${cache_file%.txt}.count"
    fi

    echo "$cache_file"
}

delta_cache_count() {
    local cache_file=$1
    local count_file="${cache_file%.txt}.count"
    if [[ ! -s $count_file && -s $cache_file ]]; then
        wc -l <"$cache_file" | tr -d ' ' >"$count_file"
    fi
    [[ -s $count_file ]] && cat "$count_file"
}
