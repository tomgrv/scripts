#!/bin/sh
# tf-tenant-apply [tenant] [args]: terraform apply of the tenant.tfplan saved by tf-tenant-plan.
set -e

tenant=$(tf-tenant-get "$@")
case "${1:-}" in '' | -*) ;; *) shift ;; esac

tf -p "${TF_ROOT:-.}" apply "tenants/$tenant/tenant.tfplan" "$@"
