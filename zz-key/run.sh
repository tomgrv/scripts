#!/bin/sh
# zz-key <file> <key> [legacy-key...] — print the value of the first of the
# dotted keys (config.terraform.root) found in a JSON file (strings raw, arrays
# and objects as compact JSON, false and 0 as is), so a renamed
# key keeps working for one major: a legacy key answering warns once.
# A missing file or key prints nothing and exits 0, like `jq '.k // empty'`.
set -e

. zz-colors

eval "$(
    zz-args "Read a JSON key, falling back to its legacy names" "$0" "$@" <<help
        - file    file    JSON file to read
        # keys    Dotted key, then legacy keys (first found wins)
help
)"

[ -n "$file" ] && [ "$#" -gt 0 ] || {
    zz-log e "Usage: zz-key <file> <key> [legacy-key...] (-h for help)"
    exit 1
}
[ -f "$file" ] || exit 0

first=1
for key in "$@"; do
    value=$(jq -rc --arg k "$key" 'getpath($k | split(".")) | select(. != null)' "$file" 2>/dev/null) || value=""
    if [ -n "$value" ]; then
        [ "$first" -eq 1 ] || zz-log w "{B $key} in $file is deprecated, use {B $1}"
        printf '%s\n' "$value"
        exit 0
    fi
    first=0
done
