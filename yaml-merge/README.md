<!-- @format -->

# yaml-merge

Recursively merge one YAML file into another, arrays deduped and unioned.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `yaml-merge`. Mirrors `json-merge`'s semantics
(same recursive-merge/array-dedupe rules): jq computes the merged values
from a JSON view of both files, then yq overlays them onto the original
target (`yq ea 'select(fi == 0) * select(fi == 1)'`, see yq's
[tips and tricks](https://mikefarah.gitbook.io/yq/usage/tips-and-tricks)),
so the target's comments, key order and flow/block styles are kept.

Array elements that are objects are reconciled by identity: elements sharing
the same `id` (or, when there is no `id`, the same `name`) are merged into one
entry instead of duplicated. Elements with neither key are deduped by equality.

## Usage

```sh
yaml-merge [-k | -b base] [-i indent] <target> <source>
```

On conflicting values the **source wins**, which suits a git merge driver
(`yaml-merge -b %O %A %B` takes "theirs"). `-b` names the common ancestor and
makes the merge three-way: a value changed on one side only is kept, a deletion
applies when the other side left the value unchanged, and only values changed on
both sides conflict. Without `-b` the merge is two-way and only adds.
`-k` (two-way only, not with `-b`) keeps the target value instead (`feature-configure` uses it).

By default, the target file's existing indentation is preserved (inferred from
the smallest `key:` to child step). Use `-i`
to override it explicitly.

## Dependencies

Declared via `zz-use` at the top of `run.sh` and resolved on demand
(installed if and only if missing) — see `run.sh` for the exact list.

Requires [mikefarah/yq](https://github.com/mikefarah/yq) v4 (Go). When no
`yq` is on `PATH`, `zz-use yq` downloads the pinned release binary. A
different `yq` already on `PATH` (e.g. apt's python kislyuk/yq) is rejected
with an explicit error rather than silently shadowed.

## Tests

```sh
bats test.bats
```

- help/usage output and exit code
- errors with no arguments, only a target, or a missing target file
- errors when the target file is not valid YAML, showing yq's parse error
- errors clearly when `yq` is not mikefarah/yq
- keeps a GitHub workflow `on:` key unquoted
- merges a source object into the target file in place
- merges from stdin when source is `-`
- unions and dedupes array values, recursively merges nested objects
- keeps the target's comments, key order and flow style
- lets the source win on conflicts by default, `-k` keeps target values
- `-b` merges three ways
- leaves the target unchanged on an empty source
- keeps ambiguous source strings quoted: YAML 1.1 booleans in any case (`Y`, `NO`, `On`), base-60 numbers (`1:30`), numeric/null-looking text; ambiguous keys too, except `on`
- round-trips escapes, quotes and special characters without changing the value
- leaves the target's own quoting and block scalars untouched
- infers the indent from nesting (not block-scalar bodies), including odd widths
- rejects tab-indented targets and multi-document targets or sources with a
  clear error
- merges a source larger than the command-line argument limit
- fills an empty target from the source
- preserves the target's indentation by default, honours `-i` otherwise
