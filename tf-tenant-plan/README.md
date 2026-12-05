<!-- @format -->

# tf-tenant-plan

terraform plan for one tenant, saved to its tenant.tfplan.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-plan`.

## Usage

```sh
tf-tenant-plan [tenant] [args]
```

Runs `tf plan -var-file=tenants/common.tfvars -var-file=tenants/<tenant>/tenant.tfvars -out=tenants/<tenant>/tenant.tfplan`.

## Tests

```sh
bats test.bats
```
