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

@test "tf-tenant-apply is installed on PATH and syntactically valid" {
    command -v tf-tenant-apply
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "applies the tenant saved plan" {
    run tf-tenant-apply acme
    [ "$output" = "terraform -chdir=. apply tenants/acme/tenant.tfplan" ]
}

@test "fails without a tenant" {
    run tf-tenant-apply
    [ "$status" -ne 0 ]
}
