#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    # Two services; the second one holds example.com.
    printf '#!/bin/sh\ncase "$2" in /email/mxplan) echo "[\\"mx-a\\",\\"mx-b\\"]" ;; */mx-a/domain) echo "[\\"other.org\\"]" ;; */mx-b/domain) echo "[\\"example.com\\"]" ;; esac\n' |
        stub_script ovh-email-mxplan-call
}

teardown() {
    teardown_scripts_path
}

@test "ovh-email-mxplan-service is installed on PATH and syntactically valid" {
    command -v ovh-email-mxplan-service
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "prints the service holding the domain" {
    run ovh-email-mxplan-service example.com
    [ "$status" -eq 0 ]
    [ "$output" = "mx-b" ]
}

@test "fails when no service holds the domain" {
    run ovh-email-mxplan-service missing.net
    [ "$status" -eq 1 ]
}
