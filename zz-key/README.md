<!-- @format -->

# zz-key

Read a JSON key, falling back to its legacy names with a deprecation warning.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `zz-key`.

## Usage

```sh
zz-key <file> <key> [legacy-key...]
```

Keys are dotted paths. Strings print raw, arrays and objects as compact JSON, `false` and `0` as they are. The first key found wins; a legacy key answering logs
a `zz-log w` warning naming the new key. A missing file or key prints nothing
and exits 0. Use it where a tool reads a `package.json` `config` key that was
renamed, and drop the legacy key at the next major:

```sh
root=$(zz-key package.json config.terraform.root config.terraform.path)
```

## Tests

```sh
bats test.bats
```
