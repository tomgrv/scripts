#!/bin/sh
# ovh-email-mxplan-call <method> <path> [body]: signed OVH API call, JSON response on stdout.
# Credentials come from OVH_APPLICATION_KEY, OVH_APPLICATION_SECRET, OVH_CONSUMER_KEY and
# OVH_ENDPOINT (ovh-eu, ovh-ca, ovh-us or a base URL; default ovh-eu). They and the body reach
# curl through its config on stdin, never the command line.

. zz-colors

set -e

eval "$(
    zz-args "Signed OVH API call" "$0" "$@" <<help
    -   method  method  HTTP method: GET, POST, PUT or DELETE
    -   path    path    API path under /1.0, e.g. /email/mxplan
    -   body    body    JSON body (default: none)
help
)"

# --- parameters: method and path are mandatory, credentials come from the environment
if [ -z "$method" ] || [ -z "$path" ]; then
    zz-log e "Usage: ovh-email-mxplan-call <method> <path> [body]"
    exit 1
fi

for var in OVH_APPLICATION_KEY OVH_APPLICATION_SECRET OVH_CONSUMER_KEY; do
    eval "value=\${$var:-}"
    [ -n "$value" ] || { zz-log e "$var is not set" && exit 1; }
done

case "${OVH_ENDPOINT:-ovh-eu}" in

    ovh-eu) base=https://eu.api.ovh.com/1.0 ;;
    ovh-ca) base=https://ca.api.ovh.com/1.0 ;;
    ovh-us) base=https://api.us.ovhcloud.com/1.0 ;;
    https://*) base=$OVH_ENDPOINT ;;
    *) zz-log e "Unknown OVH_ENDPOINT: $OVH_ENDPOINT" && exit 1 ;;
esac

url="$base$path"

# --- functions
# Escape a value for a double-quoted curl config string.
get_quoted() { printf '%s' "$1" | sed 's/\\/\\\\/g; s/"/\\"/g'; } # $1: value (mandatory)

# --- sign the request: $1$ + sha1(secret+consumer+method+url+body+timestamp)
ts=$(curl -fsS "$base/auth/time")
sig=$(printf '%s+%s+%s+%s+%s+%s' "$OVH_APPLICATION_SECRET" "$OVH_CONSUMER_KEY" "$method" "$url" "$body" "$ts" |
    sha1sum | cut -d' ' -f1)

# --- send it; curl reads headers and body from its config on stdin
{
    printf 'url = "%s"\n' "$(get_quoted "$url")"
    printf 'request = "%s"\n' "$method"
    printf 'header = "X-Ovh-Application: %s"\n' "$(get_quoted "$OVH_APPLICATION_KEY")"
    printf 'header = "X-Ovh-Consumer: %s"\n' "$(get_quoted "$OVH_CONSUMER_KEY")"
    printf 'header = "X-Ovh-Timestamp: %s"\n' "$ts"
    printf 'header = "X-Ovh-Signature: $1$%s"\n' "$sig"
    printf 'header = "Content-Type: application/json"\n'
    [ -z "$body" ] || printf 'data-binary = "%s"\n' "$(get_quoted "$body")"
} | curl -sS --fail-with-body -K -
