#!/bin/zsh

# Preview URLs: Cmd+Shift+click in Ghostty, or press ctrl-o to open homepage
# Usage: ./info.sh [OPTIONS]
#   --with-version, -v: Compare including version numbers (default: compare by name only)
#   -N: Compare delta N (e.g., -1 = last two versions, -2 = previous delta, etc.)

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/git_lib.sh"

WITH_VERSION=false
DELTA_NUM=""

for arg in "$@"; do
    case $arg in
        --with-version|-v)
            WITH_VERSION=true
            ;;
        -[0-9]*)
            DELTA_NUM="${arg#-}"
            ;;
    esac
done

if [[ -n "$DELTA_NUM" ]]; then
    COMMITS=($(list_snapshot_commits))
    NUM_COMMITS=${#COMMITS[@]}

    if [[ $NUM_COMMITS -lt 2 ]]; then
        echo "Error: Need at least 2 snapshots in git history" >&2
        exit 1
    fi

    END_INDEX=$DELTA_NUM
    START_INDEX=$((DELTA_NUM + 1))

    if [[ $START_INDEX -gt $NUM_COMMITS ]] || [[ $END_INDEX -gt $NUM_COMMITS ]]; then
        echo "Error: Not enough snapshots available. Delta -$DELTA_NUM requires at least $((DELTA_NUM + 1)) versions." >&2
        exit 1
    fi

    START_COMMIT=${COMMITS[$START_INDEX]}
    END_COMMIT=${COMMITS[$END_INDEX]}

    if [[ -z "$START_COMMIT" ]] || [[ -z "$END_COMMIT" ]]; then
        echo "Error: Invalid version selection." >&2
        exit 1
    fi
else
    START_DATE=$(list_snapshot_dates | tail -r | tail -n +2 | fzf)
    if [[ -z "$START_DATE" ]]; then
        echo "Error: No start date selected." >&2
        exit 1
    fi
    END_DATE=$(list_snapshot_dates | awk -v start="$START_DATE" '$0 > start' | fzf --tac)
    if [[ -z "$END_DATE" ]]; then
        echo "Error: No end date selected." >&2
        exit 1
    fi
fi

START_TMP=$(mktemp)
END_TMP=$(mktemp)
trap 'rm -f "$START_TMP" "$END_TMP"' EXIT

if [[ -n "$DELTA_NUM" ]]; then
    if ! snapshot_at_commit "$START_COMMIT" >"$START_TMP"; then
        echo "Error: No snapshot found for start version: $START_COMMIT" >&2
        exit 1
    fi

    if ! snapshot_at_commit "$END_COMMIT" >"$END_TMP"; then
        echo "Error: No snapshot found for end version: $END_COMMIT" >&2
        exit 1
    fi
else
    if ! snapshot_at_date "$START_DATE" >"$START_TMP"; then
        echo "Error: No snapshot found for start date: $START_DATE" >&2
        exit 1
    fi

    if ! snapshot_at_date "$END_DATE" >"$END_TMP"; then
        echo "Error: No snapshot found for end date: $END_DATE" >&2
        exit 1
    fi
fi

if [[ "$WITH_VERSION" == "true" ]]; then
    comm -13 "$START_TMP" "$END_TMP" | fzf --ansi \
        --preview-window 'right:70%' \
        --preview="$CODE/display.sh {}" \
        --bind "ctrl-o:execute-silent($CODE/open_homepage.sh {})" \
        --header 'ctrl-o: open homepage'
else
    START_NAMES=$(mktemp)
    END_NAMES=$(mktemp)
    NEW_NAMES=$(mktemp)
    trap 'rm -f "$START_TMP" "$END_TMP" "$START_NAMES" "$END_NAMES" "$NEW_NAMES"' EXIT

    sed 's/@[^@]*$//' "$START_TMP" | sort >"$START_NAMES"
    sed 's/@[^@]*$//' "$END_TMP" | sort >"$END_NAMES"
    comm -13 "$START_NAMES" "$END_NAMES" >"$NEW_NAMES"

    awk '
        BEGIN {
            while ((getline name < "'"$NEW_NAMES"'") > 0) {
                new_names[name] = 1
            }
            close("'"$NEW_NAMES"'")
        }
        {
            entry = $0
            name = entry
            sub(/@[^@]*$/, "", name)
            if (name in new_names) {
                print entry
            }
        }
    ' "$END_TMP" | fzf --ansi \
        --preview-window 'right:70%' \
        --preview="$CODE/display.sh {}" \
        --bind "ctrl-o:execute-silent($CODE/open_homepage.sh {})" \
        --header 'ctrl-o: open homepage'
fi
