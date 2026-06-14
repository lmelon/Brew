#!/bin/zsh

# This script is used to take a snapshot of the current brew list of formulae
. "$(dirname "$0")/env.sh"

mkdir -p "$TMP"

curl -s https://formulae.brew.sh/api/formula.json -o "$FORMULA_JSON"
curl -s https://formulae.brew.sh/api/cask.json -o "$CASK_JSON"

cat "$FORMULA_JSON" | jq -r '.[] | (.name + "@" + .versions.stable) ' >"$FORMULA_TEMP"
cat "$CASK_JSON" | jq -r '.[] | (.token + "@" + .version) ' >>"$FORMULA_TEMP"

sort "$FORMULA_TEMP" -o "$FORMULA_TEMP"

NEW_MD5=$(md5 -q "$FORMULA_TEMP")
if [[ -f "$FORMULA_FILE" ]]; then
    LATEST_MD5=$(md5 -q "$FORMULA_FILE")
else
    LATEST_MD5=""
fi

if [[ "$NEW_MD5" != "$LATEST_MD5" ]]; then
    echo "The file has changed."

    mkdir -p "$(dirname "$FORMULA_FILE")"
    mv "$FORMULA_TEMP" "$FORMULA_FILE"

    git -C "$ROOT" add "$FORMULA_FILE"
    GIT_AUTHOR_DATE="$DATE" GIT_COMMITTER_DATE="$DATE" \
        git -C "$ROOT" commit -m "snapshot $DATE"
else
    echo "The file has not changed."
    rm "$FORMULA_TEMP"
fi

brew update
