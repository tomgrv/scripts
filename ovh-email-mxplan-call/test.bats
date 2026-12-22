#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    export OVH_APPLICATION_KEY=ak OVH_APPLICATION_SECRET=as OVH_CONSUMER_KEY=ck
    unset OVH_ENDPOINT
    # curl answers the time request, then prints the config it reads on stdin.
    printf '#!/bin/sh\ncase "$*" in *-K*) cat ;; *) echo 1700000000 ;; esac\n' | stub_script curl
}

teardown() {
    teardown_scripts_path
}

@test "ovh-email-mxplan-call is installed on PATH and syntactically valid" {
    command -v ovh-email-mxplan-call
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "signs the request and keeps credentials and body off the command line" {
    run ovh-email-mxplan-call POST /email/mxplan/s/account/a/changePassword '{"password":"p\"w"}'
    [ "$status" -eq 0 ]
    sig=$(printf '%s' 'as+ck+POST+https://eu.api.ovh.com/1.0/email/mxplan/s/account/a/changePassword+{"password":"p\"w"}+1700000000' | sha1sum | cut -d' ' -f1)
    [[ "$output" == *'url = "https://eu.api.ovh.com/1.0/email/mxplan/s/account/a/changePassword"'* ]]
    [[ "$output" == *"X-Ovh-Signature: \$1\$$sig"* ]]
    [[ "$output" == *'data-binary = "{\"password\":\"p\\\"w\"}"'* ]]
}

@test "fails without credentials" {
    unset OVH_CONSUMER_KEY
    run ovh-email-mxplan-call GET /email/mxplan
    [ "$status" -eq 1 ]
    [[ "$output" == *"OVH_CONSUMER_KEY is not set"* ]]
}
