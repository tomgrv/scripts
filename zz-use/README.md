<!-- @format -->

# zz-use

Activator: on-demand dependency management (apt/download, and single-shot zz-* bundle install).

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `zz-use`.

## Usage

```sh
zz-use "<tool>" [tool...]
zz-use [tool...] -x "<tool>" [arg...] # install <tool>, then exec it
```

## Dependencies

Declared in `package.json` `peerDependencies` (installed recursively,
from the same origin/ref as the script when it ships them). npm packages
a script only runs through `npx`/`zz-npx` go in `dependencies`, which
`zz-use` ignores. `config/zz-use.json` entries may carry a `sha256` (a
single hash, or an object keyed `<os>_<arch>`) verified before install. `url`
may be keyed the same way.

Environment: `ZZ_CACHE_TTL` (minutes, default 1440, `0` = never) sets
when a cached archive for a mutable ref (branch, npm `latest`) is
refetched; tags and commit shas never expire.

## Where an install came from

Each install logs `Installing <tool> from <org/repo>@<ref> (<source path>) to <bin dir>` and
`Installed <tool> (<org/repo>@<ref>) to <path>`. The ref is the pinned one, else
`ZZ_ORIGIN_REF` (default `main`); a local origin shows its path instead. Pin a branch of the
scripts with `ZZ_ORIGIN_REF=<branch> zz-use -f ...`; it is not `ZZ_SETUP_REF`, which is the ref of
the repository `zz-setup` sets up.

## Tests

```sh
bats test.bats
```

- skips a tool already on PATH, reporting "already available" (unless it is a script installed from a moving ref more than `ZZ_CACHE_TTL` minutes ago: then it is refreshed, and kept with a warning when its source is unreachable)
- requires at least one tool argument
- prints its usage error even when zz-log isn't resolvable yet
- rejects an unknown option instead of treating it as a tool name
- installs a functional script individually, not the whole set
- installs a single zz-* tool individually, not the whole set
- errors with "Unable to provide required dependency" when a tool can't be resolved
- `-f` (alias `--force`) re-installs every requested tool (zz-* scripts and external tools alike) even when already on PATH; options are parsed by `zz-args`, after a pre-pass that hoists `-f` and stops at `-x <tool>` (the tool gets the rest verbatim)
- warns when run as root while `zz-use` is already installed in `~/.local/bin` (HOME's or the sudo caller's), since a root run installs elsewhere and may shadow it
- recognizes `--force` after a tool name, not just as the first arg
- resolves a functional script's `config/` folder alongside it
- `-x` installs the target and execs it, passing arguments through
- `-x` propagates the exec'd command's exit status
- `-x` resolves leading dependencies before installing/exec'ing the target
- `-x` strips an `[org/repo/]` prefix from the exec target's command name
- `-x` without a tool name errors
- persists a script's zz-* peers, not just the scratch boot-dir copies
- resolves a local-origin script's peers from that same origin
- keeps a glob's origin for every match
- skips a pinned re-request whose install stamp matches
- verifies a download's sha256, rejecting a mismatch
