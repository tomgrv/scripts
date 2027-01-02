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

@test "json-merge is installed on PATH and syntactically valid" {
    command -v json-merge
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "json-merge -h prints usage and exits non-zero" {
    run json-merge -h
    [ "$status" -ne 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "json-merge errors with no arguments" {
    run json-merge
    [ "$status" -ne 0 ]
}

@test "json-merge errors with only a target argument" {
    echo '{"a":1}' >target.json
    run json-merge target.json
    [ "$status" -ne 0 ]
}

@test "json-merge errors when target file does not exist" {
    echo '{"a":1}' >source.json
    run json-merge does-not-exist.json source.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"not found"* ]]
}

@test "json-merge errors when target file is not valid JSON" {
    echo 'not json' >target.json
    echo '{"a":1}' >source.json
    run json-merge target.json source.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"not a valid JSON"* ]]
}

@test "json-merge merges a source object into the target file in place" {
    echo '{"a":1}' >target.json
    echo '{"b":2}' >source.json
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    run cat target.json
    [[ "$output" == *'"a"'* ]]
    [[ "$output" == *'"b"'* ]]
}

@test "json-merge merges from stdin when source is -" {
    echo '{"a":1}' >target.json
    run bash -c "echo '{\"b\":2}' | json-merge target.json -"
    [ "$status" -eq 0 ]
    run cat target.json
    [[ "$output" == *'"a"'* ]]
    [[ "$output" == *'"b"'* ]]
}

@test "json-merge unions and dedupes array values" {
    echo '{"list":[1,2,3]}' >target.json
    echo '{"list":[2,3,4]}' >source.json
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    result=$(cat target.json)
    [[ "$result" == *"1"* && "$result" == *"2"* && "$result" == *"3"* && "$result" == *"4"* ]]
    # deduped: value 2 should appear only once as an array element
    count=$(echo "$result" | grep -c '^\s*2,\?$')
    [ "$count" -eq 1 ]
}

@test "json-merge recursively merges nested objects" {
    echo '{"nested":{"a":1}}' >target.json
    echo '{"nested":{"b":2}}' >source.json
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    result=$(cat target.json)
    [[ "$result" == *'"a"'* ]]
    [[ "$result" == *'"b"'* ]]
}

@test "json-merge -t sets indentation size" {
    echo '{"a":1}' >target.json
    echo '{"b":2}' >source.json
    run json-merge -t 2 target.json source.json
    [ "$status" -eq 0 ]
    # indent of 2 spaces before a key
    grep -qE '^  "' target.json
}

@test "json-merge leaves the target untouched and fails when the source is not valid JSON" {
    echo '{"k":1}' >target.json
    echo '{ not json' >source.json
    run json-merge target.json source.json
    [ "$status" -ne 0 ]
    [ "$(cat target.json)" = '{"k":1}' ]
}

@test "json-merge leaves the target untouched and fails when stdin is not valid JSON" {
    echo '{"k":1}' >target.json
    run sh -c 'echo "{ not json" | json-merge target.json -'
    [ "$status" -ne 0 ]
    [ "$(cat target.json)" = '{"k":1}' ]
}

@test "json-merge keeps the caller's source file and leaves no temp files behind" {
    echo '{"k":1}' >target.json
    echo '{"a":2}' >source.json
    before=$(ls /tmp | wc -l)
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    [ -f source.json ]
    [ "$(ls /tmp | wc -l)" -le "$before" ]
}

@test "json-merge lets the source win on conflicts by default" {
    echo '{"a":1,"m":{"k":1,"only":2},"n":null}' >target.json
    echo '{"a":2,"m":{"k":3},"n":{"b":1}}' >source.json
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    [ "$(jq -cS . target.json)" = '{"a":2,"m":{"k":3,"only":2},"n":{"b":1}}' ]
}

@test "json-merge -k keeps the target values on conflicts" {
    echo '{"a":1,"n":null}' >target.json
    echo '{"a":2,"n":{"b":1},"c":3}' >source.json
    run json-merge -k target.json source.json
    [ "$status" -eq 0 ]
    [ "$(jq -cS . target.json)" = '{"a":1,"c":3,"n":null}' ]
}

@test "json-merge -b merges three ways" {
    echo '{"mine":1,"yours":1,"gone":1,"l":["a","b"]}' >base.json
    echo '{"mine":2,"yours":1,"gone":1,"l":["a","b","c"]}' >target.json
    echo '{"mine":1,"yours":3,"l":["b"]}' >source.json
    run json-merge -b base.json target.json source.json
    [ "$status" -eq 0 ]
    [ "$(jq -cS . target.json)" = '{"l":["b","c"],"mine":2,"yours":3}' ]
}

@test "json-merge -b leaves the target untouched on an invalid ancestor" {
    echo 'nope' >base.json
    echo '{"k":1}' >target.json
    echo '{"k":2}' >source.json
    run json-merge -b base.json target.json source.json
    [ "$status" -ne 0 ]
    [ "$(cat target.json)" = '{"k":1}' ]
}

@test "json-merge leaves the target unchanged on an empty source or stdin" {
    echo '{"a":1}' >target.json
    : >source.json
    run json-merge target.json source.json
    [ "$status" -eq 0 ]
    [ "$(jq -c . target.json)" = '{"a":1}' ]
    run sh -c ': | json-merge target.json -'
    [ "$status" -eq 0 ]
    [ "$(jq -c . target.json)" = '{"a":1}' ]
}

@test "json-merge rejects -k with -b and leaves the target unchanged" {
    echo '{"a": 1}' >target.json
    echo '{"a": 2}' >source.json
    run json-merge -k -b source.json target.json source.json
    [ "$status" -ne 0 ]
    [[ "$output" == *"cannot be combined"* ]]
    [ "$(cat target.json)" = '{"a": 1}' ]
}

@test "json-merge -k lets a \"!!=x!!\" source value win, unwrapped" {
    echo '{"a":"!!=v7!!","b":"new"}' >source.json
    echo '{"a":"v6","b":"mine"}' >target.json
    run json-merge -k target.json source.json
    [ "$status" -eq 0 ]
    [ "$(jq -r '.a + " " + .b' target.json)" = "v7 mine" ]
}
