<!-- @format -->

# feature-install

Copy a feature's stubs/config/bin into a target, run install-\*.sh.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `feature-install`.

## Usage

```sh
feature-install [-s source] [-t target] [-v variants] <caller>
```

Besides `stubs/`, `config/` and `bin/`, the feature-root folders `seeds/`,
`seeds-<variant>/` and `stubs-<variant>/` are copied to the target. `-v a,b`
checks each variant exists and saves it in `<target>/variant`, which
`feature-configure` reads later (an option's value is gone by postCreate). A
reinstall without `-v` clears the saved choice.

## Dependencies

Declared via `zz-use` at the top of `run.sh` and resolved on demand
(installed if and only if missing) — see `run.sh` for the exact list.

## Tests

```sh
bats test.bats
```

- help/usage output and exit code
- errors without a caller argument
- copies stubs/config/bin from source to target
- copies `configure-*.sh` lifecycle scripts, runs `install-*.sh` ones
- symlinks `bin/*.sh` scripts (stripping `.sh`) onto a writable PATH dir
- warns but still succeeds when source has no stubs/config
