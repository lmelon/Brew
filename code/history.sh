#!/bin/zsh

# Usage: ./history.sh [OPTIONS]
#   --with-version, -v: Compare including version numbers (default: compare by name only)

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/git_lib.sh"
. "$(dirname "$0")/info_lib.sh"

WITH_VERSION=false

for arg in "$@"; do
    case $arg in
        --with-version|-v)
            WITH_VERSION=true
            ;;
    esac
done

load_snapshots
NUM_COMMITS=${#_snapshot_commits[@]}

if [[ $NUM_COMMITS -lt 2 ]]; then
    echo "Error: Need at least 2 snapshots in git history" >&2
    exit 1
fi

selected=$(
    for ((i = 1; i < NUM_COMMITS; i++)); do
        start_commit=${_snapshot_commits[$((i + 1))]}
        end_commit=${_snapshot_commits[$i]}
        start_date="${${_snapshot_dates[$start_commit]/T/ }:0:16}"
        end_date="${${_snapshot_dates[$end_commit]/T/ }:0:16}"
        printf '%s\t%s\t%s\t%s → %s\n' "$i" "$start_commit" "$end_commit" "$start_date" "$end_date"
    done | fzf --delimiter=$'\t' --with-nth=4 \
        --preview-window 'right:70%' \
        --preview="WITH_VERSION=$WITH_VERSION $CODE/preview_delta.sh {2} {3}" \
        --header 'Enter: browse packages · preview loads delta on demand'
)

if [[ -z "$selected" ]]; then
    exit 0
fi

delta="${selected%%$'\t'*}"
if [[ "$WITH_VERSION" == "true" ]]; then
    exec "$CODE/info.sh" -"$delta" -v
else
    exec "$CODE/info.sh" -"$delta"
fi
