#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
}

teardown() {
    teardown_scripts_path
}

@test "ovh-email is installed on PATH and syntactically valid" {
    command -v ovh-email
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "ovh-email dispatches to ovh-email-<subcommand>" {
    echo 'echo "mxplan $*"' | stub_script ovh-email-mxplan
    run ovh-email mxplan service example.com
    [ "$status" -eq 0 ]
    [[ "$output" == *"mxplan service example.com"* ]]
}
