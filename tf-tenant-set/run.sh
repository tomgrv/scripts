#!/bin/sh
# tf-tenant-set [tenant]: remember the tenant in $TF_ROOT/.tenant; no tenant forgets it.
. zz-colors

set -e

if [ -z "${1:-}" ]; then
    rm -f "${TF_ROOT:-.}/.tenant"
    exit
fi
case "$1" in
*[!A-Za-z0-9._-]*) zz-log e "tenant set needs a plain tenant name" && exit 1 ;;
esac
printf '%s\n' "$1" >"${TF_ROOT:-.}/.tenant"
