#!/bin/sh
set -e

. zz-colors

keep= base=
eval $(
    zz-args "Merge 2 json files" $0 "$@" <<help
        t tabSize     tabSize   tab size for indentation
        k -           keep      keep target values on conflicts, except "!!=x!!" source values
        b base        base      common ancestor file: three-way merge (git %O)
        - target      target        Target JSON file to merge into
        - source      source        Source JSON file to merge from
help
)

if [ -z "$target" ] || [ -z "$source" ]; then
    zz-log e "Usage: json-merge [-k | -b base] <target> <source>"
    exit 1
fi

if [ -n "$keep" ] && [ -n "$base" ]; then
    zz-log e "-k and -b cannot be combined: a three-way merge is for git, where the source wins"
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

# An empty ancestor (both sides added the file) reads as null.
base_json=null
if [ -n "$base" ]; then
    if [ ! -f "$base" ] || ! base_json=$(jq -c -s 'if length > 1 then error("several values") else .[0] end' "$base" 2>/dev/null); then
        zz-log e "Base file {U $base} is not a valid JSON"
        exit 1
    fi
fi

zz-log i "Merging JSON from {U $source} into {U $target}..."

jq --arg keep "$keep" --arg base "$base" --argjson o "$base_json" '
# >>> merge3: three-way, $o is the common ancestor
def match($list; $x):
  (if ($x | type) == "object" then (if $x | has("id") then "id" elif $x | has("name") then "name" else null end) else null end) as $k
  | [$list[] | select(if $k != null then type == "object" and has($k) and .[$k] == $x[$k] else . == $x end)]
  | .[:1];

# One side unchanged: take the other. A deletion wins only over an unchanged
# value, so an edited value is never dropped. Real conflicts: source wins.
def merge3($o; $a; $b):
  if $a == $b or $b == $o then $a
  elif $a == $o then $b
  elif ($a | type) == "object" and ($b | type) == "object" then
    (if ($o | type) == "object" then $o else {} end) as $oo
    | reduce (($a | keys_unsorted) + (($b | keys_unsorted) - ($a | keys_unsorted)))[] as $k ({};
        if ($a | has($k)) and ($b | has($k)) then
          .[$k] = merge3($oo[$k]; $a[$k]; $b[$k])
        else
          (if $a | has($k) then $a[$k] else $b[$k] end) as $v
          | if ($oo | has($k)) and $oo[$k] == $v then . else .[$k] = $v end
        end)
  elif ($a | type) == "array" and ($b | type) == "array" then
    (if ($o | type) == "array" then $o else [] end) as $oa
    | reduce (
        ($a[] as $x | match($b; $x) as $y | match($oa; $x) as $z
          | if ($y | length) > 0 then merge3($z[0]; $x; $y[0])
            elif ($z | length) > 0 and $x == $z[0] then empty
            else $x end),
        ($b[] as $y | select(match($a; $y) | length == 0) | match($oa; $y) as $z
          | select(($z | length) == 0 or $y != $z[0]) | $y)
      ) as $v ([]; if any(.[]; . == $v) then . else . + [$v] end)
  else $b
  end;
# <<< merge3
# >>> forced: "!!=x!!" in a source wins even with -k; never used by three-way merges
def marked: type == "string" and length >= 5 and startswith("!!=") and endswith("!!");
def unwrap: walk(if marked then .[3:-2] | if test("^(true|false|-?(0|[1-9][0-9]*))$") then fromjson else . end else . end);
def has_marker: any(..; marked);
def itemkey: if type != "object" then null elif has("id") then "id" elif has("name") then "name" else null end;

# The marked part of a source, with the id/name that places a list item.
def forced:
  if type == "object" then
    itemkey as $k
    | (if $k != null then {($k): (.[$k] | unwrap)} else {} end) + with_entries(select(.value | has_marker) | .value |= forced)
  elif type == "array" then [.[] | select(has_marker) | if itemkey == null then unwrap else forced end]
  else unwrap end;

def force($r; $f):
  if ($r | type) == "object" and ($f | type) == "object" then
    reduce ($f | keys_unsorted[]) as $k ($r; .[$k] = force(.[$k]; $f[$k]))
  elif ($r | type) == "array" and ($f | type) == "array" then
    reduce $f[] as $x ($r;
      ($x | itemkey) as $k
      | ([to_entries[] | select(if $k != null then (.value | type == "object" and .[$k] == $x[$k]) else .value == $x end) | .key] | first) as $i
      | if $i == null then . + [$x] else .[$i] = force(.[$i]; $x) end)
  else $f
  end;

# <<< forced
def dedupe_ordered:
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

(try input catch null) as $b
| if $b == null then . elif $base != "" then merge3($o; .; $b) else merge(.; $b | unwrap) | if $b | has_marker then force(.; $b | forced) else . end end' $target $source >"$raw" && json-normalize -c -a -i -t ${tabSize:-4} -f local -l true <"$raw" 2>/dev/null >"$merged" && [ -s "$merged" ] && mv "$merged" $target && zz-log s "JSON merged successfully"
status=$?
if [ $status -ne 0 ]; then
    zz-log e "Could not merge {U $source} into {U $target}, target left unchanged"
    exit 1
fi
