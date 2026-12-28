<!-- @format -->

# validate-names

Check names found in repo files (machines, resources, ...) against rules
declared in a local config. Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts),
installed onto `PATH` as `validate-names`. POSIX `sh`.

## Usage

```sh
validate-names [config]   # default: .github/names.conf
```

Sources the config, collects names, validates them, exits `1` on any violation.

```text
warn <kind> <name> (<file>): legacy, target <target>
error <kind> <name> (<file>): <NAMES_HELP_kind>
error legacy <name>: unused entry in <NAMES_LEGACY>
checked N names
```

## Config

A `sh` file owned by the consuming repo. The shell lets variables compose:
`MACHINE="($CLIENT)-($ENV)-($ROLE)[0-9]{2}($TYPE)"`.

| Variable                | Meaning                                                                                                          |
| ----------------------- | ---------------------------------------------------------------------------------------------------------------- |
| `NAMES_KINDS`           | space-separated kinds that are validated                                                                         |
| `NAMES_SOURCES`         | lines `kind\|file globs\|grep -oE regex\|optional sed expr`; `#` comment lines in files are ignored              |
| `NAMES_LEGACY`          | file of `<name> <target>` lines; listed names only warn; an entry matching no violation is an error              |
| `NAMES_LEGACY_STRIP`    | suffix removed from a name before the legacy lookup                                                              |
| `NAMES_SCOPE_<kind>`    | ERE on the whole name: only matching names are checked                                                           |
| `NAMES_PASS_<kind>`     | ERE on the whole name: always accepted                                                                           |
| `NAMES_FORM_<kind>`     | ERE on the whole name: must match                                                                                |
| `NAMES_DENY_<kind>`     | ERE on the whole name: must not match                                                                            |
| `NAMES_HELP_<kind>`     | message printed on failure                                                                                       |

A name is checked if in scope, accepted if it matches PASS, otherwise it must
match FORM and not match DENY. Only names counted as checked appear in `checked N names`.

## Limits

- The config is **trusted shell** (it is sourced): never point it at untrusted input.
- A source regex cannot contain `|` (it is the field separator); split it into several source lines.
