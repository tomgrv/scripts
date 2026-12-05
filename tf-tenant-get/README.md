<!-- @format -->

# tf-tenant-get

Print the tenant to use: the argument, else the stored one.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant-get`.

## Usage

```sh
tf-tenant-get [tenant] [args]
```

The first argument is the tenant unless it is empty or a flag; otherwise the tenant stored in `$TF_ROOT/.tenant` by `tf-tenant-set`. Fails when there is none.

## Tests

```sh
bats test.bats
```
