<!-- @format -->

# tf-tenant-apply

terraform apply of a tenant's saved plan.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-apply`.

## Usage

```sh
tf-tenant-apply [tenant] [args]
```

Runs `tf apply tenants/<tenant>/tenant.tfplan`, the plan saved by `tf-tenant-plan`.

## Tests

```sh
bats test.bats
```
