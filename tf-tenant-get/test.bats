#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK=$(mktemp -d)
    mkdir -p "$WORK/repo"
    cd "$WORK/repo"
    # sops runs the command it wraps; terraform prints what it would run.
    printf '#!/bin/sh\nshift 2; sh -c "$1"\n' | stub_script sops
    printf '#!/bin/sh\necho "terraform $*"\n' | stub_script terraform
}

teardown() {
    cd "$BATS_TEST_DIRNAME"
    rm -rf "$WORK"
    teardown_scripts_path
}

@test "tf-tenant-get is installed on PATH and syntactically valid" {
    command -v tf-tenant-get
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "prints the tenant argument" {
    run tf-tenant-get acme -x
    [ "$output" = acme ]
}

@test "falls back to the stored tenant for none or a flag" {
    echo beta >.tenant
    run tf-tenant-get
    [ "$output" = beta ]
    run tf-tenant-get -json
    [ "$output" = beta ]
}

@test "fails when no tenant is given or stored" {
    run tf-tenant-get
    [ "$status" -eq 1 ]
}
