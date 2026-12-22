#!/bin/sh
# ovh-email-mxplan-service <domain>: print the MX Plan service (mxplan-...) that holds a domain.

. zz-colors

set -e

eval "$(
    zz-args "Print the MX Plan service of a domain" "$0" "$@" <<help
    -   domain  domain  Email domain, e.g. example.com
help
)"

# --- parameters: the domain is mandatory
if [ -z "$domain" ]; then
    zz-log e "Usage: ovh-email-mxplan-service <domain>"
    exit 1
fi

# --- the first service whose domain list holds the domain wins
for service in $(ovh-email-mxplan-call GET /email/mxplan | jq -r '.[]'); do
    if ovh-email-mxplan-call GET "/email/mxplan/$service/domain" | jq -e --arg d "$domain" 'index($d) != null' >/dev/null; then
        echo "$service"
        exit 0
    fi
done

zz-log e "No MX Plan service holds $domain"
exit 1
