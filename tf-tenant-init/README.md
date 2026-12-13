<!-- @format -->

# tf-tenant-init

terraform init for one tenant.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-init`.

## Usage

```sh
tf-tenant-init [tenant] [args]
```

Runs `tf init -reconfigure -backend-config=backend.hcl -backend-config=tenants/<tenant>/state.hcl`.

## Tests

```sh
bats test.bats
```
