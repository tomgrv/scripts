#!/bin/sh
# validate-names [config] — check names found in repo files against naming rules.
# The config (default .github/names.conf) is a trusted sh file; see README.md.

config=${1:-.github/names.conf}
[ -f "$config" ] || { echo "validate-names: config not found: $config" >&2; exit 1; }
case $config in */*) ;; *) config=./$config ;; esac

NAMES_LEGACY= NAMES_LEGACY_STRIP= NAMES_KINDS= NAMES_SOURCES=
. "$config"

tmp=$(mktemp -d) && trap 'rm -rf "$tmp"' EXIT
found=$tmp/found used=$tmp/used
: >"$found" && : >"$used"

# Collect "kind<TAB>name<TAB>file" from every source line.
# shortcut: a source regex cannot contain '|' (field separator), keep sources split per regex.
printf '%s\n' "$NAMES_SOURCES" | while IFS='|' read -r kind globs re sedx; do
    [ -n "$kind" ] || continue
    set -f
    for g in $globs; do
        set +f
        for f in $g; do
            [ -f "$f" ] || continue
            grep -v '^[[:space:]]*#' "$f" | grep -oE "$re" |
                if [ -n "$sedx" ]; then sed -E "$sedx"; else cat; fi |
                while IFS= read -r n; do printf '%s\t%s\t%s\n' "$kind" "$n" "$f"; done
        done
        set -f
    done
done >"$found"

# var <prefix> <kind>: value of NAMES_<prefix>_<kind>
var() { eval "printf '%s' \"\${NAMES_$1_$2:-}\""; }
# match <name> <ere>: whole-name ERE match
match() { [ -n "$2" ] && printf '%s\n' "$1" | grep -qE "^($2)\$"; }

errors=0 count=0
tab=$(printf '\t')
while IFS=$tab read -r kind name file; do
    case " $NAMES_KINDS " in *" $kind "*) ;; *) echo "error $kind $name ($file): kind not in NAMES_KINDS"; errors=$((errors + 1)); continue ;; esac
    scope=$(var SCOPE "$kind")
    [ -z "$scope" ] || match "$name" "$scope" || continue
    count=$((count + 1))
    match "$name" "$(var PASS "$kind")" && continue
    form=$(var FORM "$kind") deny=$(var DENY "$kind")
    if { [ -z "$form" ] || match "$name" "$form"; } && ! match "$name" "$deny"; then continue; fi

    key=${name%"$NAMES_LEGACY_STRIP"}
    target=
    [ -z "$NAMES_LEGACY" ] || target=$(awk -v n="$key" '$1 !~ /^#/ && $1 == n { print $2; exit }' "$NAMES_LEGACY")
    if [ -n "$target" ]; then
        echo "warn $kind $name ($file): legacy, target $target"
        echo "$key" >>"$used"
    else
        echo "error $kind $name ($file): $(var HELP "$kind")"
        errors=$((errors + 1))
    fi
done <"$found"

if [ -n "$NAMES_LEGACY" ]; then
    while read -r key _; do
        case $key in '' | '#'*) continue ;; esac
        grep -qxF -- "$key" "$used" || { echo "error legacy $key: unused entry in $NAMES_LEGACY"; errors=$((errors + 1)); }
    done <"$NAMES_LEGACY"
fi

echo "checked $count names"
[ "$errors" -eq 0 ]
