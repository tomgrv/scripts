#!/bin/sh
# tf-tenant-output [tenant] [args]: terraform output for one tenant.
set -e

tenant=$(tf-tenant-get "$@")
case "${1:-}" in '' | -*) ;; *) shift ;; esac

tf -p "${TF_ROOT:-.}" output "$@"
