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

@test "zz-key is installed on PATH and syntactically valid" {
    command -v zz-key
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "zz-key prints the first key without a warning" {
    echo '{"config":{"terraform":{"root":"infra","path":"old"}}}' >p.json
    run zz-key p.json config.terraform.root config.terraform.path
    [ "$status" -eq 0 ]
    [ "$output" = infra ]
}

@test "zz-key falls back to a legacy key and warns" {
    echo '{"config":{"terraform":{"path":"old"}}}' >p.json
    run zz-key p.json config.terraform.root config.terraform.path
    [ "$status" -eq 0 ]
    [[ "$output" == *old* ]]
    [[ "$output" == *deprecated* ]]
}

@test "zz-key prints nothing and succeeds when no key or file exists" {
    echo '{}' >p.json
    run zz-key p.json a.b
    [ "$status" -eq 0 ]
    [ -z "$output" ]
    run zz-key missing.json a.b
    [ "$status" -eq 0 ]
    [ -z "$output" ]
}

@test "zz-key errors without a key" {
    run zz-key p.json
    [ "$status" -ne 0 ]
}

@test "zz-key prints an array or an object as compact JSON" {
    echo '{"config":{"inputs":{"a":{"q":"x"}},"ports":[{"name":"web","port":80}]}}' >p.json
    run zz-key p.json config.ports
    [ "$output" = '[{"name":"web","port":80}]' ]
    run zz-key p.json config.inputs
    [ "$output" = '{"a":{"q":"x"}}' ]
}

@test "zz-key falls back from a missing key to a legacy array, with a warning" {
    echo '{"config":{"input":[{"var":"A"}]}}' >p.json
    run zz-key p.json config.inputs config.input
    [[ "$output" == *'[{"var":"A"}]'* ]]
    [[ "$output" == *deprecated* ]]
}

@test "zz-key keeps false and 0 values" {
    echo '{"a":{"b":false,"c":0}}' >p.json
    run zz-key p.json a.b a.c
    [ "$output" = false ]
    run zz-key p.json a.c
    [ "$output" = 0 ]
}
