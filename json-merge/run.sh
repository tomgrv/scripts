#!/bin/sh
set -e

. zz-colors

eval $(
    zz-args "Merge 2 json files" $0 "$@" <<help
        t tabSize     tabSize   tab size for indentation
        k -           keep      keep target values on conflicts (default: source wins)
        - target      target        Target JSON file to merge into
        - source      source        Source JSON file to merge from
help
)

if [ -z "$target" ] || [ -z "$source" ]; then
    zz-log e "Usage: json-merge [-k] <target> <source>"
    exit 1
fi

if [ ! -f "$target" ]; then
    zz-log e "Target file {U $target} not found"
    exit 1
elif ! jq empty "$target" >/dev/null 2>&1; then
    zz-log e "Target file {U $target} is not a valid JSON"
    exit 1
fi

# Private intermediates (mktemp, never predictable names), removed on any exit; only files made here
raw=$(mktemp) && merged=$(mktemp) || exit 1
stdin_copy=
trap 'rm -f "$raw" "$merged" "$stdin_copy"' EXIT

# stdin is read once, so keep it in a file: it is validated below and merged after
if [ "$source" = "-" ]; then
    stdin_copy=$(mktemp) || exit 1
    cat >"$stdin_copy"
    source=$stdin_copy
fi

# Never touch the target for a source that is not valid JSON (the merge below would
# produce nothing, and an empty result must not replace the target)
if ! jq empty "$source" >/dev/null 2>&1; then
    zz-log e "Source file {U $source} is not a valid JSON"
    exit 1
fi

zz-log i "Merging JSON from {U $source} into {U $target}..."

jq --arg keep "${keep:-}" 'def dedupe_ordered:
  reduce .[] as $x ([]; if any(.[]; . == $x) then . else . + [$x] end);

def merge($a; $b):
  if ($a | type) == "object" and ($b | type) == "object" then
    (($a | keys_unsorted) + (($b | keys_unsorted) - ($a | keys_unsorted))) as $k_all
    | reduce $k_all[] as $k ({};
      .[$k] =
        if ($a | has($k)) and ($b | has($k)) then
          if ($a[$k] | type) == "array" and ($b[$k] | type) == "array" then
            ($a[$k] + $b[$k]) | dedupe_ordered
          else
            merge($a[$k]; $b[$k])
          end
        elif ($a | has($k)) then
          $a[$k]
        else
          $b[$k]
        end
    )
  elif $keep != "" then
    $a
  else
    $b
  end;

input as $b | if $b == null then . else merge(.; $b) end' $target $source >"$raw" && json-normalize -c -a -i -t ${tabSize:-4} -f local -l true <"$raw" 2>/dev/null >"$merged" && [ -s "$merged" ] && mv "$merged" $target && zz-log s "JSON merged successfully"
status=$?
if [ $status -ne 0 ]; then
    zz-log e "Could not merge {U $source} into {U $target}, target left unchanged"
    exit 1
fi
