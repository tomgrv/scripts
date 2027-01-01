<!-- @format -->

# json-merge

Recursively merge one JSON file into another, arrays deduped and unioned.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `json-merge`.

## Usage

```sh
json-merge [-k] [-t tabSize] <target> <source>
```

On conflicting values the **source wins**, which suits a git merge driver
(`json-merge %A %B` takes "theirs"). This is a two-way merge: the common
ancestor is not read, so a value changed only in the target is also replaced.
`-k` keeps the target value instead (`feature-configure` uses it).

## Dependencies

Declared via `zz-use` at the top of `run.sh` and resolved on demand
(installed if and only if missing) — see `run.sh` for the exact list.

## Tests

```sh
bats test.bats
```

- help/usage output and exit code
- errors with no arguments, only a target, or a missing target file
- errors when the target file is not valid JSON
- merges a source object into the target file in place
- merges from stdin when source is `-`
- unions and dedupes array values, recursively merges nested objects
- `-t` sets the written indentation size
- lets the source win on conflicts by default, `-k` keeps target values
