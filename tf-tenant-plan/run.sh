#!/bin/sh
# tf-tenant-plan [tenant] [args]: terraform plan for one tenant, saved to its tenant.tfplan.
set -e

tenant=$(tf-tenant-get "$@")
case "${1:-}" in '' | -*) ;; *) shift ;; esac

tf -p "${TF_ROOT:-.}" plan -var-file=tenants/common.tfvars "-var-file=tenants/$tenant/tenant.tfvars" "-out=tenants/$tenant/tenant.tfplan" "$@"
