#!/bin/sh
# tf-tenant-get [tenant] [args]: print the tenant to use. The first argument is the
# tenant unless it is empty or a flag, then the one stored by tf-tenant-set.
. zz-colors

case "${1:-}" in
'' | -*) tenant=$(cat "${TF_ROOT:-.}/.tenant" 2>/dev/null || true) ;;
*) tenant=$1 ;;
esac
[ -n "$tenant" ] || { zz-log e "No tenant given and none set (tf tenant set <name>)" && exit 1; }
echo "$tenant"
