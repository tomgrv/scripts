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
