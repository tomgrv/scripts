#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK_DIR=$(mktemp -d)
    cd "$WORK_DIR" || exit 1
    mkdir .github
    printf '%s\n' '# comment' 'name = "ok-prd-web01vm"' 'name = "old-vm"' >a.tf
    printf '%s\n' 'old-vm ok-prd-web02vm' >.github/legacy
    cat >.github/names.conf <<'CONF'
NAMES_LEGACY=.github/legacy
NAMES_KINDS="machine"
NAMES_SOURCES='machine|*.tf|name = "[^"]+"|s/name = "(.*)"/\1/'
NAMES_SCOPE_machine='[a-z]+-.*'
NAMES_FORM_machine='ok-(prd|dev)-web[0-9]{2}vm'
NAMES_HELP_machine='expected ok-env-webNNvm'
CONF
}

teardown() {
    cd /
    rm -rf "$WORK_DIR"
    teardown_scripts_path
}

@test "validate-names is on PATH and syntactically valid" {
    command -v validate-names
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "legacy name only warns, valid name passes" {
    run validate-names
    [ "$status" -eq 0 ]
    [[ "$output" == *"warn machine old-vm (a.tf): legacy, target ok-prd-web02vm"* ]]
    [[ "$output" == *"checked 2 names"* ]]
}

@test "unlisted violation fails with the help message" {
    echo 'name = "ok-prd-web1vm"' >>a.tf
    run validate-names
    [ "$status" -eq 1 ]
    [[ "$output" == *"error machine ok-prd-web1vm (a.tf): expected ok-env-webNNvm"* ]]
}

@test "unused legacy entry fails" {
    echo 'gone-vm ok-prd-web03vm' >>.github/legacy
    run validate-names
    [ "$status" -eq 1 ]
    [[ "$output" == *"error legacy gone-vm: unused entry"* ]]
}

@test "DENY and PASS are honoured, names out of scope are skipped" {
    echo 'name = "ok-prd-web05vm"' >>a.tf
    echo 'name = "Skipped_Upper"' >>a.tf
    echo "NAMES_DENY_machine='.*web05.*'" >>.github/names.conf
    run validate-names
    [ "$status" -eq 1 ]
    [[ "$output" == *"error machine ok-prd-web05vm"* ]]
    [[ "$output" != *"Skipped_Upper"* ]]
    echo "NAMES_PASS_machine='ok-prd-web05vm'" >>.github/names.conf
    run validate-names
    [ "$status" -eq 0 ]
}

@test "custom config path and missing config" {
    mv .github/names.conf other.conf
    run validate-names other.conf
    [ "$status" -eq 0 ]
    run validate-names nope.conf
    [ "$status" -eq 1 ]
}
