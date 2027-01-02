#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK_DIR=$(mktemp -d)
    cd "$WORK_DIR" || exit 1
}

teardown() {
    cd /
    rm -rf "$WORK_DIR"
    teardown_scripts_path
}

@test "yaml-merge is installed on PATH and syntactically valid" {
    command -v yaml-merge
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "yaml-merge -h prints usage and exits non-zero" {
    run yaml-merge -h
    [ "$status" -ne 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "yaml-merge errors with no arguments" {
    run yaml-merge
    [ "$status" -ne 0 ]
}

@test "yaml-merge errors with only a target argument" {
    printf 'a: 1\n' >target.yaml
    run yaml-merge target.yaml
    [ "$status" -ne 0 ]
}

@test "yaml-merge errors when target file does not exist" {
    printf 'a: 1\n' >source.yaml
    run yaml-merge does-not-exist.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"not found"* ]]
}

@test "yaml-merge errors when target file is not valid YAML" {
    printf ':\n  - broken: [\n' >target.yaml
    printf 'a: 1\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"not a valid YAML"* ]]
}

@test "yaml-merge errors clearly when yq is not mikefarah/yq" {
    stub_script yq <<'EOF2'
#!/bin/sh
echo "yq 3.4.3"
EOF2
    printf 'a: 1\n' >target.yaml
    printf 'b: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"requires mikefarah/yq"* ]]
}

@test "yaml-merge keeps a GitHub workflow 'on' key unquoted" {
    printf 'on:\n  push: {}\n' >target.yaml
    printf 'on:\n  pull_request: {}\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    run cat target.yaml
    [[ "$output" == *"on:"* ]]
    [[ "$output" != *"'on'"* ]]
    [[ "$output" != *"true:"* ]]
    [[ "$output" == *"pull_request"* ]]
}

@test "yaml-merge reports the yq parse error for invalid YAML" {
    printf ':\n  - broken: [\n' >target.yaml
    printf 'a: 1\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"not a valid YAML: "?* ]]
}

@test "yaml-merge merges a source object into the target file in place" {
    printf 'a: 1\n' >target.yaml
    printf 'b: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    run cat target.yaml
    [[ "$output" == *"a: 1"* ]]
    [[ "$output" == *"b: 2"* ]]
}

@test "yaml-merge merges from stdin when source is -" {
    printf 'a: 1\n' >target.yaml
    run bash -c "printf 'b: 2\n' | yaml-merge target.yaml -"
    [ "$status" -eq 0 ]
    run cat target.yaml
    [[ "$output" == *"a: 1"* ]]
    [[ "$output" == *"b: 2"* ]]
}

@test "yaml-merge unions and dedupes array values" {
    printf 'list:\n  - 1\n  - 2\n  - 3\n' >target.yaml
    printf 'list:\n  - 2\n  - 3\n  - 4\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    result=$(cat target.yaml)
    count=$(echo "$result" | grep -c '^\s*- 2\s*$')
    [ "$count" -eq 1 ]
    [[ "$result" == *"- 4"* ]]
}

@test "yaml-merge reconciles array objects by id" {
    printf 'l:\n  - id: 1\n    v: a\n  - id: 2\n    v: b\n' >target.yaml
    printf 'l:\n  - id: 2\n    v: z\n    w: c\n  - id: 3\n    v: d\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"l":[{"id":1,"v":"a"},{"id":2,"v":"z","w":"c"},{"id":3,"v":"d"}]}' ]
}

@test "yaml-merge reconciles array objects by name when no id" {
    printf 'l:\n  - name: x\n    v: 1\n' >target.yaml
    printf 'l:\n  - name: x\n    w: 2\n  - name: y\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"l":[{"name":"x","v":1,"w":2},{"name":"y"}]}' ]
}

@test "yaml-merge dedupes array objects without id or name by equality" {
    printf 'l:\n  - {a: 1}\n' >target.yaml
    printf 'l:\n  - {a: 1}\n  - {a: 2}\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"l":[{"a":1},{"a":2}]}' ]
}

@test "yaml-merge recursively merges nested objects" {
    printf 'nested:\n  a: 1\n' >target.yaml
    printf 'nested:\n  b: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    result=$(cat target.yaml)
    [[ "$result" == *"a: 1"* ]]
    [[ "$result" == *"b: 2"* ]]
}

@test "yaml-merge keeps the target's comments, key order and flow style" {
    printf '# header\nz: 1 # keep\nlist: [1, 2]\na: {x: 1}\n' >target.yaml
    printf 'b: 2\nlist: [2, 3]\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    run cat target.yaml
    [ "${lines[0]}" = "# header" ]
    [ "${lines[1]}" = "z: 1 # keep" ]
    [ "${lines[2]}" = "list: [1, 2, 3]" ]
    [ "${lines[3]}" = "a: {x: 1}" ]
    [ "${lines[4]}" = "b: 2" ]
}

@test "yaml-merge keeps target values on conflicts" {
    printf 'a: 1\nm: {k: 1}\nl: [1]\n' >target.yaml
    printf 'a: 2\nm: 3\nl: x\n' >source.yaml
    run yaml-merge -k target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"a":1,"m":{"k":1},"l":[1]}' ]
}

@test "yaml-merge writes 2-space indents by default" {
    printf 'nested:\n  a: 1\n' >target.yaml
    printf 'nested:\n  b: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -qE '^  a: 1' target.yaml
}

@test "yaml-merge honours -i for the output indent" {
    printf 'nested:\n  a: 1\n' >target.yaml
    printf 'nested:\n  b: 2\n' >source.yaml
    run yaml-merge -i 4 target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -qE '^    a: 1' target.yaml
}

@test "yaml-merge preserves the target indentation by default" {
    printf 'nested:\n    a: 1\n' >target.yaml
    printf 'nested:\n    b: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -qE '^    a: 1' target.yaml
    grep -qE '^    b: 2' target.yaml
}

@test "yaml-merge -i overrides the target indentation" {
    printf 'nested:\n    a: 1\n' >target.yaml
    printf 'nested:\n    b: 2\n' >source.yaml
    run yaml-merge -i 2 target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -qE '^  a: 1' target.yaml
    grep -qE '^  b: 2' target.yaml
}

@test "yaml-merge keeps ambiguous source strings quoted" {
    printf 'a: 1\n' >target.yaml
    printf 'yes_value: \"yes\"\non_value: \"on\"\nno_value: \"no\"\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -q '^yes_value: "yes"$' target.yaml
    grep -q '^on_value: "on"$' target.yaml
    grep -q '^no_value: "no"$' target.yaml
}

@test "yaml-merge fills an empty target from the source" {
    : >target.yaml
    printf 'a: 1\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(cat target.yaml)" = "a: 1" ]
}

@test "yaml-merge keeps an explicit null target" {
    printf 'null\n' >target.yaml
    printf 'a: 1\n' >source.yaml
    run yaml-merge -k target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json . target.yaml)" = "null" ]
}

@test "yaml-merge fills a comments-only target from the source" {
    printf '# only a comment\n\n' >target.yaml
    printf 'a: 1\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"a":1}' ]
}

@test "yaml-merge writes intermediates to a private temp dir" {
    ! grep -q '/tmp/\$\$' "$BATS_TEST_DIRNAME/run.sh"
    grep -q 'mktemp -d' "$BATS_TEST_DIRNAME/run.sh"
}

@test "yaml-merge keeps every case variant of YAML 1.1 booleans quoted" {
    printf 'a: 1\n' >target.yaml
    cat >source.yaml <<'YAML'
k1: "Y"
k2: "NO"
k3: "Yes"
k4: "OFF"
k5: "On"
k6: "TRUE"
YAML
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -q '^k1: "Y"$' target.yaml
    grep -q '^k2: "NO"$' target.yaml
    grep -q '^k3: "Yes"$' target.yaml
    grep -q '^k4: "OFF"$' target.yaml
    grep -q '^k5: "On"$' target.yaml
    grep -q '^k6: "TRUE"$' target.yaml
}

@test "yaml-merge keeps numeric-looking and null-looking source strings quoted" {
    printf 'a: 1\n' >target.yaml
    cat >source.yaml <<'YAML'
n1: "123"
n2: "010"
n3: "1:30"
n4: "12:30:45"
n5: "1e3"
n6: "~"
n7: "null"
n8: ""
YAML
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"a":1,"n1":"123","n2":"010","n3":"1:30","n4":"12:30:45","n5":"1e3","n6":"~","n7":"null","n8":""}' ]
    grep -q '^n3: "1:30"$' target.yaml
}

@test "yaml-merge quotes ambiguous source keys but not workflow 'on'" {
    printf 'a: 1\n' >target.yaml
    printf '"yes": 1\n"No": 2\n"on": 3\n"1": 4\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -q '^"yes": 1$' target.yaml
    grep -q '^"No": 2$' target.yaml
    grep -q '^on: 3$' target.yaml
    [ "$(yq -o=json -I0 '.["1"]' target.yaml)" = "4" ]
}

@test "yaml-merge round-trips escapes, quotes and special characters unchanged" {
    printf 'a: 1\n' >target.yaml
    cat >source.yaml <<'YAML'
s: "line1\nline2"
t: "tab\there"
u: "q\"x"
v: 'back\slash'
w: "\\"
x: "trailing "
y: 'it''s'
z: 'a: b # c'
e: "héllo ✓"
YAML
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 'del(.a)' target.yaml)" = "$(yq -o=json -I0 . source.yaml)" ]
}

@test "yaml-merge leaves quoting and block scalars of the target untouched" {
    printf "v: 'yes'\nn: \"123\"\nd: 'it''s'\ne: \"a\\\\tb\"\nm: |\n  one\n  two\n" >target.yaml
    cp target.yaml before.yaml
    printf 'z: 1\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(head -n 7 target.yaml)" = "$(cat before.yaml)" ]
    [ "$(tail -n 1 target.yaml)" = "z: 1" ]
}

@test "yaml-merge infers the indent from nesting, not from block-scalar bodies" {
    printf 'a:\n    b: 1\nc: |\n  text\n' >target.yaml
    printf 'a:\n    d: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    grep -qE '^    b: 1$' target.yaml
    grep -qE '^    d: 2$' target.yaml
}

@test "yaml-merge preserves an odd 3-space indent through nested levels" {
    printf 'a:\n   b:\n      c: 1\n' >target.yaml
    printf 'a:\n   b:\n      d: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(cat target.yaml)" = $'a:\n   b:\n      c: 1\n      d: 2' ]
}

@test "yaml-merge rejects a tab-indented target as invalid YAML" {
    printf 'a:\n\tb: 1\n' >target.yaml
    printf 'c: 2\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"not a valid YAML"* ]]
}

@test "yaml-merge rejects a multi-document target with a clear error" {
    printf 'a: 1\n---\nb: 2\n' >target.yaml
    printf 'c: 3\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"several YAML documents"* ]]
}

@test "yaml-merge rejects a multi-document source with a clear error" {
    printf 'a: 1\n' >target.yaml
    printf 'b: 2\n---\nc: 3\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"several YAML documents"* ]]
    [ "$(cat target.yaml)" = "a: 1" ]
}

@test "yaml-merge merges a source too large for a command-line argument" {
    printf 'a: 1\n' >target.yaml
    printf 'big: %s\n' "$(head -c 200000 /dev/zero | tr '\0' x)" >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq '.big | length' target.yaml)" = "200000" ]
}

@test "yaml-merge lets the source win on conflicts by default" {
    printf 'a: 1 # keep\nm: {k: 1, only: t}\nl: [1]\njobs:\nq: "x"\nkeep: 1\n' >target.yaml
    printf 'a: 2\nm: {k: 2}\nl: x\njobs: {b: 1}\nq: null\n' >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"a":2,"m":{"k":2,"only":"t"},"l":"x","jobs":{"b":1},"q":null,"keep":1}' ]
    grep -q '# keep' target.yaml
}

@test "yaml-merge leaves the target unchanged on an empty source" {
    printf 'a: 1\n' >target.yaml
    : >source.yaml
    run yaml-merge target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(cat target.yaml)" = "a: 1" ]
}

@test "yaml-merge -b merges three ways" {
    printf 'mine: 1\nyours: 1\nboth: 1\ndel_theirs: 1\ndel_ours: 1\nedited: 1\nl: [a, b]\nm: {k: 1}\n' >base.yaml
    printf '# top\nmine: 2 # note\nyours: 1\nboth: 2\ndel_theirs: 1\nedited: 2\nl: [a, b, c]\nm: {k: 1}\n' >target.yaml
    printf 'mine: 1\nyours: 3\nboth: 3\ndel_ours: 1\nl: [b, d]\n' >source.yaml
    run yaml-merge -b base.yaml target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"mine":2,"yours":3,"both":3,"edited":2,"l":["b","c","d"]}' ]
    grep -q '# note' target.yaml
}

@test "yaml-merge -b merges array items by id" {
    printf 'l:\n  - {id: 1, v: a, w: a}\n  - {id: 2}\n' >base.yaml
    printf 'l:\n  - {id: 1, v: b, w: a}\n  - {id: 2}\n' >target.yaml
    printf 'l:\n  - {id: 1, v: a, w: b}\n' >source.yaml
    run yaml-merge -b base.yaml target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"l":[{"id":1,"v":"b","w":"b"}]}' ]
}

@test "yaml-merge -b with an empty ancestor merges both additions" {
    : >base.yaml
    printf 'a: 1\nc: 1\n' >target.yaml
    printf 'b: 2\nc: 2\n' >source.yaml
    run yaml-merge -b base.yaml target.yaml source.yaml
    [ "$status" -eq 0 ]
    [ "$(yq -o=json -I0 . target.yaml)" = '{"a":1,"c":2,"b":2}' ]
}

@test "yaml-merge works as a git merge driver with the ancestor" {
    git init -q -b main . && git config user.email t@t && git config user.name t
    git config commit.gpgsign false
    git config merge.yaml.driver 'yaml-merge -b %O %A %B'
    echo '*.yaml merge=yaml' >.gitattributes
    printf 'x: 1\ny: 1\n' >f.yaml
    git add . && git commit -qm base
    git checkout -qb other && printf 'x: 1\ny: 2\n' >f.yaml && git commit -qam theirs
    git checkout -q main && printf 'x: 2\ny: 1\n' >f.yaml && git commit -qam ours
    run git merge -q --no-edit other
    [ "$status" -eq 0 ]
    [ "$(cat f.yaml)" = $'x: 2\ny: 2' ]
}

@test "yaml-merge and json-merge share the same three-way merge" {
    block() { sed -n -e '/>>> merge3/,/<<< merge3/p' -e '/>>> forced/,/<<< forced/p' "$BATS_TEST_DIRNAME/../$1/run.sh"; }
    [ -n "$(block yaml-merge)" ]
    [ "$(block yaml-merge)" = "$(block json-merge)" ]
}

@test "yaml-merge rejects -k with -b and leaves the target unchanged" {
    echo '{"a": 1}' >target.yaml
    echo '{"a": 2}' >source.yaml
    run yaml-merge -k -b source.yaml target.yaml source.yaml
    [ "$status" -ne 0 ]
    [[ "$output" == *"cannot be combined"* ]]
    [ "$(cat target.yaml)" = '{"a": 1}' ]
}

@test "yaml-merge -k lets a \"!!=x!!\" source value win, unwrapped and typed" {
    printf 'ref: "!!=v7!!"\nt: "!!=30!!"\nnode: 24\n' >source.yml
    printf 'ref: v6\nt: 5\nnode: 22\n' >target.yml
    run yaml-merge -k target.yml source.yml
    [ "$status" -eq 0 ]
    [ "$(cat target.yml)" = "$(printf 'ref: v7\nt: 30\nnode: 22')" ]
}
