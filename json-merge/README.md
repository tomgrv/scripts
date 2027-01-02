<!-- @format -->

# json-merge

Recursively merge one JSON file into another, arrays deduped and unioned.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `json-merge`.

## Usage

```sh
json-merge [-k | -b base] [-t tabSize] <target> <source>
```

On conflicting values the **source wins**, which suits a git merge driver
(`json-merge -b %O %A %B` takes "theirs"). `-b` names the common ancestor and
makes the merge three-way: a value changed on one side only is kept, a deletion
applies when the other side left the value unchanged, and only values changed on
both sides conflict. Without `-b` the merge is two-way and only adds.
`-k` (two-way only, not with `-b`) keeps the target value instead (`feature-configure` uses it).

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
- `-b` merges three ways
