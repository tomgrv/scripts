<!-- @format -->

# tf-tenant-output

terraform output for one tenant.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-output`.

## Usage

```sh
tf-tenant-output [tenant] [args]
```

Runs `tf output [args]`; a leading non-flag argument is the tenant, so output names go after `tf-tenant-set`.

## Tests

```sh
bats test.bats
```
