#!/bin/zsh

. "$(dirname "$0")/env.sh"
. "$(dirname "$0")/git_lib.sh"

DATES_FILE="$BASE/dates.txt"
if [[ ! -f "$DATES_FILE" ]]; then
    echo "Error: $DATES_FILE not found (already migrated?)" >&2
    exit 1
fi

count=0
while IFS= read -r date; do
    [[ -z "$date" ]] && continue
    src="$BASE/formula_${date}.txt"
    if [[ ! -f "$src" ]]; then
        echo "missing $src" >&2
        continue
    fi
    cp "$src" "$FORMULA_FILE"
    git -C "$ROOT" add "$FORMULA_FILE"
    if git -C "$ROOT" diff --cached --quiet; then
        continue
    fi
    GIT_AUTHOR_DATE="${date}T12:00:00" GIT_COMMITTER_DATE="${date}T12:00:00" \
        git -C "$ROOT" commit -m "snapshot ${date}"
    ((count++))
done <"$DATES_FILE"

echo "Imported $count snapshot commits."
