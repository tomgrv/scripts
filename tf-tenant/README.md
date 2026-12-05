<!-- @format -->

# tf-tenant

Dispatch to tf-tenant-<subcommand> utilities.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf-tenant`.

## Usage

```sh
tf tenant <init|plan|apply|output|set> [tenant] [args]
tf-tenant plan acme
```

`tf tenant ...` and `tf-tenant ...` are the same command; the subcommands are the `tf-tenant-*` tools.

## Tests

```sh
bats test.bats
```
