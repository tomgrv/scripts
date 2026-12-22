#!/bin/sh
# ovh-email-mxplan-account [-s service] <email>: make sure an MX Plan mailbox exists.
# An MX Plan comes with pre-created, unconfigured accounts: the first free one is given
# the address, then the password read from OVH_MXPLAN_PASSWORD (never an argument).
# An existing mailbox is left as it is, so the call can be repeated.

. zz-colors

set -e

eval "$(
    zz-args "Make sure an MX Plan mailbox exists" "$0" "$@" <<help
    s   service service MX Plan service (default: found from the email domain)
    -   email   email   Mailbox address, e.g. jane@example.com
help
)"

# --- parameters: the address is mandatory, the service defaults to the one of its domain
if [ -z "$email" ] || [ "${email#*@}" = "$email" ]; then
    zz-log e "Usage: ovh-email-mxplan-account [-s service] <email>"
    exit 1
fi

login=${email%@*}
domain=${email#*@}
[ -n "$service" ] || service=$(ovh-email-mxplan-service "$domain")
api="/email/mxplan/$service/account"

# --- functions
# Print the first account of the service that is not configured yet.
get_free_account() {
    local account

    for account in $(ovh-email-mxplan-call GET "$api" | jq -r '.[]'); do
        ovh-email-mxplan-call GET "$api/$account" | jq -e '.configured == false' >/dev/null && echo "$account" && return 0
    done
    return 1
}

# Wait until the mailbox has no pending task (configuration runs asynchronously).
wait_ready() {
    local i=0

    while [ $i -lt 30 ]; do
        ovh-email-mxplan-call GET "$api/$email" 2>/dev/null | jq -e '.taskPendingId == 0 and .state == "ok"' >/dev/null && return 0
        i=$((i + 1))
        sleep 10
    done
    zz-log e "$email is still not ready after 5 minutes"
    return 1
}

# --- an existing mailbox is left alone
if ovh-email-mxplan-call GET "$api" | jq -e --arg e "$email" 'index($e) != null' >/dev/null; then
    zz-log i "$email already exists in $service"
    exit 0
fi

[ -n "${OVH_MXPLAN_PASSWORD:-}" ] || { zz-log e "OVH_MXPLAN_PASSWORD is not set" && exit 1; }
free=$(get_free_account) || { zz-log e "No free account left in $service for $email" && exit 1; }

# --- give the free account its address, then its password
zz-log i "Configuring $free as $email"
ovh-email-mxplan-call PUT "$api/$free" "$(jq -cn --arg l "$login" --arg d "$domain" '{login: $l, domain: $d, displayName: $l}')" >/dev/null
wait_ready
ovh-email-mxplan-call POST "$api/$email/changePassword" "$(jq -cn --arg p "$OVH_MXPLAN_PASSWORD" '{password: $p}')" >/dev/null
zz-log s "$email is ready in $service"
