<!-- @format -->

# tf-tenant-set

Remember (or forget) the Terraform tenant.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-set`.

## Usage

```sh
tf-tenant-set [tenant]
```

Stores the tenant in `$TF_ROOT/.tenant` (git-ignore it); no argument forgets it. Names are limited to `A-Z a-z 0-9 . _ -`.

## Tests

```sh
bats test.bats
```
