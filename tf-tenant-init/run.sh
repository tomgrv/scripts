#!/bin/sh
# tf-tenant-init [tenant] [args]: terraform init for one tenant.
set -e

tenant=$(tf-tenant-get "$@")
case "${1:-}" in '' | -*) ;; *) shift ;; esac

tf -p "${TF_ROOT:-.}" init -reconfigure -backend-config=backend.hcl "-backend-config=tenants/$tenant/state.hcl" "$@"
