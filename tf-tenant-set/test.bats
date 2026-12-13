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

@test "tf-tenant-set is installed on PATH and syntactically valid" {
    command -v tf-tenant-set
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "stores then forgets the tenant" {
    run tf-tenant-set beta
    [ "$status" -eq 0 ]
    [ "$(cat .tenant)" = beta ]
    run tf-tenant-set
    [ ! -e .tenant ]
}

@test "stores it under TF_ROOT" {
    mkdir infra
    TF_ROOT=infra run tf-tenant-set beta
    [ "$(cat infra/.tenant)" = beta ]
}

@test "rejects a tenant name that is not plain" {
    run tf-tenant-set "a/b"
    [ "$status" -eq 1 ]
    [ ! -e .tenant ]
}
