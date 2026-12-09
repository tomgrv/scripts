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

@test "tf is installed on PATH and syntactically valid" {
    command -v tf
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "tf runs terraform without sops when there is no secrets file" {
    mkdir infra
    run tf -p infra plan
    [ "$output" = "terraform -chdir=infra plan" ]
    touch infra/secrets.sops.env
    printf '#!/bin/sh\necho "sops $*"\n' | stub_script sops
    run tf -p infra plan
    [[ "$output" == "sops exec-env infra/secrets.sops.env "* ]]
}

@test "tf wraps terraform in the chosen root" {
    run tf apply -auto-approve
    [ "$output" = "terraform -chdir=. apply -auto-approve" ]
    TF_ROOT=infra run tf -p other plan
    [ "$output" = "terraform -chdir=other plan" ]
    TF_ROOT=infra run tf plan
    [ "$output" = "terraform -chdir=infra plan" ]
}

@test "tf reads the root from package.json .config.terraform.root" {
    echo "{\"config\":{\"terraform\":{\"root\":\"iac\"}}}" >package.json
    run tf plan
    [ "$output" = "terraform -chdir=iac plan" ]
}

@test "tf still reads the legacy .config.terraform.path, with a warning" {
    echo "{\"config\":{\"terraform\":{\"path\":\"iac\"}}}" >package.json
    run tf plan
    [[ "$output" == *"terraform -chdir=iac plan"* ]]
    [[ "$output" == *deprecated* ]]
}

@test "tf tenant dispatches to tf-tenant with the root" {
    run tf -p infra tenant plan acme
    [ "$status" -eq 0 ]
    [[ "$output" == *"-chdir=infra plan "* ]]
}
