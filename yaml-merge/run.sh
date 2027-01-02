#!/bin/sh
set -e

. zz-colors

keep= base=
eval $(
    zz-args "Merge 2 yaml files" $0 "$@" <<help
        i indent      indent    indent size (default: 2)
        k -           keep      keep target values on conflicts, except "!!=x!!" source values
        b base        base      common ancestor file: three-way merge (git %O)
        - target      target        Target YAML file to merge into
        - source      source        Source YAML file to merge from
help
)

if [ -z "$target" ] || [ -z "$source" ]; then
    zz-log e "Usage: yaml-merge [-k | -b base] <target> <source>"
    exit 1
fi

if [ -n "$keep" ] && [ -n "$base" ]; then
    zz-log e "-k and -b cannot be combined: a three-way merge is for git, where the source wins"
    exit 1
fi

# The pipeline below uses mikefarah/yq (Go, v4): `yq -o=json` transcodes
# YAML to JSON, `yq -p=json -o=yaml` transcodes JSON back to YAML.
# kislyuk/yq (python jq wrapper; apt's `yq`) has an incompatible CLI.
command -v yq >/dev/null 2>&1 || zz-use yq
if ! yq --version 2>&1 | grep -q 'mikefarah'; then
    zz-log e "yaml-merge requires mikefarah/yq (https://github.com/mikefarah/yq), found {U $(command -v yq || echo none)}"
    exit 1
fi

if [ ! -f "$target" ]; then
    zz-log e "Target file {U $target} not found"
    exit 1
elif ! yq_err=$(yq -o=json . "$target" 2>&1 >/dev/null); then
    zz-log e "Target file {U $target} is not a valid YAML: $yq_err"
    exit 1
fi

if [ -z "${indent:-}" ]; then
    # Infer the target's indentation when -i was not supplied: the smallest step
    # from a "key:" line to its first child. Block-scalar bodies, comments and
    # list items under their key (step 0) do not count.
    # shortcut: a block-scalar body line ending in a colon can skew the guess, -i overrides
    indent=$(awk '
        /^[ ]*(#.*)?$/ { next }
        {
            match($0, /^[ ]*/)
            width=RLENGTH
            if (parent != "" && width > pw && (indent == "" || width - pw < indent)) indent=width - pw
            parent=""
            if ($0 ~ /^[ ]*[^ #-][^#]*:[ ]*(#.*)?$/) { parent=1; pw=width }
        }
        END { if (indent != "") print indent }
    ' "$target")
fi
indent=${indent:-2}

if [ "$source" = "-" ]; then
    source=/dev/stdin
fi

# One document per file: jq would otherwise choke on the concatenated JSON.
if [ "$(yq ea '[.] | length' "$target")" -gt 1 ]; then
    zz-log e "Target file {U $target} holds several YAML documents, which is not supported"
    exit 1
fi

zz-log i "Merging YAML from {U $source} into {U $target}..."

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# An empty source reads as null and leaves the target unchanged. A target
# with no content (blank or comments only) takes the source as is; an
# explicit null target is content and wins like any other value.
target_json=$(yq -o=json . "$target")
source_json=$(yq -o=json . "$source")
grep -q '^[[:space:]]*[^#[:space:]]' "$target" || target_json=

# Checked on the JSON view: a stdin source can only be read once.
if [ "$(printf '%s\n' "$source_json" | jq -s length)" -gt 1 ]; then
    zz-log e "Source file {U $source} holds several YAML documents, which is not supported"
    exit 1
fi

# An empty ancestor (both sides added the file) reads as null.
base_json=
if [ -n "$base" ]; then
    if [ ! -f "$base" ]; then
        zz-log e "Base file {U $base} not found"
        exit 1
    fi
    base_json=$(yq -o=json . "$base")
    if [ "$(printf '%s\n' "$base_json" | jq -s length)" -gt 1 ]; then
        zz-log e "Base file {U $base} holds several YAML documents, which is not supported"
        exit 1
    fi
fi

# Both values go through stdin (no argument size limit), and no pipeline into
# yq: sh has no pipefail, so a jq failure there would report success.
merged_json=$(printf '%s\n' "${target_json:-"{}"}" "${source_json:-null}" "${base_json:-null}" | jq -s --arg keep "$keep" --arg base "$base" '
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

# Identity key of an array element: "id" if present, else "name", else none.
def idkey:
  if type == "object" then
    (if has("id") then "id" elif has("name") then "name" else null end)
  else null end;

def merge($a; $b):
  # Reconcile arrays: elements sharing the same id (or name) are merged in
  # place; other elements are unioned and deduped as plain values.
  def merge_arrays($a; $b):
    reduce $b[] as $x ($a | dedupe_ordered;
      ($x | idkey) as $k
      | if $k != null then
          (to_entries
           | map(select(.value | type == "object" and has($k) and .[$k] == $x[$k]))
           | first | .key) as $i
          | if $i != null then .[$i] = merge(.[$i]; $x) else . + [$x] end
        elif any(.[]; . == $x) then .
        else . + [$x] end);
  if ($a | type) == "object" and ($b | type) == "object" then
    (($a | keys_unsorted) + (($b | keys_unsorted) - ($a | keys_unsorted))) as $k_all
    | reduce $k_all[] as $k ({};
      .[$k] =
        if ($a | has($k)) and ($b | has($k)) then
          if ($a[$k] | type) == "array" and ($b[$k] | type) == "array" then
            merge_arrays($a[$k]; $b[$k])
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

# An empty source reads as null: nothing to merge, not a value that wins.
if .[1] == null then .[0] elif $base != "" then merge3(.[2]; .[0]; .[1]) else .[1] as $s | merge(.[0]; $s | unwrap) | if $s | has_marker then force(.; $s | forced) else . end end
')
printf '%s\n' "$merged_json" | yq -p=json -o=yaml -P . >"$tmp/merged"

# Keep ambiguous JSON strings quoted; JSON/YAML transcoding otherwise renders
# values such as "yes" as an unquoted scalar, which YAML 1.1 parsers read as a
# boolean (any case: Y, NO, On...) or a base-60 number (1:30). Keys get the
# same treatment, except "on" which GitHub workflows need unquoted.
yq -i \
    '(.. | select(tag == "!!str") | select(test("(?i)^(y|yes|n|no|true|false|on|off)$") or test("^[-+]?[0-9][0-9_]*(:[0-5]?[0-9])+(\\.[0-9_]*)?$"))) style="double"
    | (.. | key | select(tag == "!!str") | select(test("(?i)^(yes|no|true|false|off)$") or test("^[-+]?[0-9][0-9_]*(:[0-5]?[0-9])+(\\.[0-9_]*)?$"))) style="double"' \
    "$tmp/merged"

# The overlay below cannot remove anything: list the keys a three-way merge
# deleted. Arrays are replaced as a whole, so only maps are walked.
gone=$(printf '%s\n' "${target_json:-null}" "$merged_json" | jq -s -c '
def gone($a; $m):
  if ($a | type) == "object" and ($m | type) == "object" then
    ($a | keys_unsorted[]) as $k
    | if $m | has($k) then [$k] + gone($a[$k]; $m[$k]) else [$k] end
  else empty end;
[gone(.[0]; .[1])]')

# jq only computes the merged values; overlay them onto the original target
# (yq "merge files" idiom) so its comments, key order and flow/block styles
# survive. Keys deleted by the merge are removed afterwards.
# See https://mikefarah.gitbook.io/yq/usage/tips-and-tricks
if [ -n "$target_json" ]; then
    yq ea -I "$indent" 'select(fi == 0) * select(fi == 1)' "$target" "$tmp/merged" >"$tmp/merge"
else
    yq -I "$indent" . "$tmp/merged" >"$tmp/merge"
fi
if [ "$gone" != "[]" ]; then
    GONE=$gone yq -i 'delpaths(env(GONE))' "$tmp/merge"
fi
mv "$tmp/merge" "$target" && zz-log s "YAML merged successfully"
