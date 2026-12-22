#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK=$(mktemp -d)
    export CALLS="$WORK/calls"
    # One configured mailbox and one free slot; once configured, jane@example.com is ready.
    cat <<'STUB' | stub_script ovh-email-mxplan-call
#!/bin/sh
echo "$1 $2 $3" >>"$CALLS"
case "$1 $2" in
    "GET /email/mxplan/mx/account") echo '["old@example.com","free@configureme.me"]' ;;
    "GET /email/mxplan/mx/account/old@example.com") echo '{"configured":true}' ;;
    "GET /email/mxplan/mx/account/free@configureme.me") echo '{"configured":false}' ;;
    "GET /email/mxplan/mx/account/jane@example.com") echo '{"taskPendingId":0,"state":"ok"}' ;;
    *) echo '{}' ;;
esac
STUB
}

teardown() {
    rm -rf "$WORK"
    teardown_scripts_path
}

@test "ovh-email-mxplan-account is installed on PATH and syntactically valid" {
    command -v ovh-email-mxplan-account
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "leaves an existing mailbox alone" {
    run ovh-email-mxplan-account -s mx old@example.com
    [ "$status" -eq 0 ]
    run grep -E '^(PUT|POST)' "$CALLS"
    [ "$status" -ne 0 ]
}

@test "configures the first free account, then sets the password" {
    OVH_MXPLAN_PASSWORD=secret run ovh-email-mxplan-account -s mx jane@example.com
    [ "$status" -eq 0 ]
    grep -q '^PUT /email/mxplan/mx/account/free@configureme.me {"login":"jane","domain":"example.com","displayName":"jane"}$' "$CALLS"
    grep -q '^POST /email/mxplan/mx/account/jane@example.com/changePassword {"password":"secret"}$' "$CALLS"
}

@test "needs a password for a new mailbox" {
    unset OVH_MXPLAN_PASSWORD
    run ovh-email-mxplan-account -s mx jane@example.com
    [ "$status" -eq 1 ]
}
