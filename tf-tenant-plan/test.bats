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

@test "tf-tenant-plan is installed on PATH and syntactically valid" {
    command -v tf-tenant-plan
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "plans with the tenant var-files and saves the plan" {
    run tf-tenant-plan acme
    [ "$output" = "terraform -chdir=. plan -var-file=tenants/common.tfvars -var-file=tenants/acme/tenant.tfvars -out=tenants/acme/tenant.tfplan" ]
}

@test "uses the stored tenant when none is given" {
    echo beta >.tenant
    run tf-tenant-plan -refresh=false
    [[ "$output" == *"-out=tenants/beta/tenant.tfplan -refresh=false" ]]
}
