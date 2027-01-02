# Changelog

## 7.1.0 (2027-01-02)

*Commits from: v7.0.0..HEAD*

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v7.0.0' into develop
- 👷 🔥 remove Klicksplit token workflows (#134)

## 7.0.0 (2027-01-02)

*Commits from: v6.13.0..HEAD*

### 💥 BREAKING CHANGES

- 💥 🐛 source wins in merges, no more silent drop (#137)
### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.13.0' into develop

## 6.13.0 (2027-01-01)

*Commits from: v6.12.0..HEAD*

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.12.0' into develop
### 📦 scripts-setup-sops changes

#### Features

- ✨ install sops on amd64 and arm64 (#135)

### 📦 zz-install changes

#### Bug Fixes

- 🐛 download the right shellcheck and reviewdog builds on x86 and Arm (#136)

## 6.12.0 (2026-12-29)

*Commits from: v6.11.0..HEAD*

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.11.0' into develop
- update features (#130)
- 👷 🔧 make Klicksplit workflows manual-only (#131)

## 6.11.0 (2026-12-28)

*Commits from: v6.10.0..HEAD*

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.10.0' into develop
- update features (#126)
- 👷 run light workflows on ubuntu-slim (#128)
- 🔧 point governance source to deskale hub (#119)

## 6.10.0 (2026-12-25)

*Commits from: v6.9.0..HEAD*

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.9.0' into develop
### 📦 scripts-ovh-email changes

#### Features

- ✨ add initial OVH email scripts and configuration

### 📦 scripts-zz-bindir changes

#### Bug Fixes

- 🐛 🔇 log skipped bin dir as info, not annotation (#127)

## 6.9.0 (2026-12-23)

_Commits from: v6.8.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.8.0' into develop
- 🔧 update features (#117)

### 📦 scripts-yaml-merge changes

#### Bug Fixes

- 🐛 keep ambiguous YAML strings quoted, infer indent from nesting (#124)

### 📦 scripts-zz-use changes

#### Features

- ✨ apply -f to every tool and warn on root with user-local install (#123)

## 6.8.0 (2026-12-22)

_Commits from: v6.7.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.7.0' into develop

### 📦 scripts-ovh-email-mxplan changes

#### Features

- ✨ scripts ovh-email-mxplan-* pour les boîtes MX Plan OVH (#121)

## 6.7.0 (2026-12-22)

_Commits from: v6.6.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.6.0' into develop

### 📦 scripts-json-validate changes

#### Bug Fixes

- 🐛 stop echo from mangling backslashes in schema (#122)

## 6.6.0 (2026-12-22)

_Commits from: v6.5.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.5.0' into develop

### 📦 scripts-tf-tenant changes

#### Bug Fixes

- 🐛 install every tf-tenant subcommand as peer (#120)

## 6.5.0 (2026-12-13)

_Commits from: v6.4.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.4.0' into develop
- 🔧 🏷️ add the parked label and clarify priority labels (#118)

### 📦 deps changes

#### Other changes

- bump bats-core/bats-action from 4.0.0 to 4.1.0 in the github-actions group (#108)

## 6.4.0 (2026-12-11)

_Commits from: v6.3.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.3.0' into develop
- 🔧 update features (#102)

### 📦 scripts-feature-install changes

#### Bug Fixes

- 🐛 Propagate variant deploy failures, keep saved variant (#115)

#### Features

- ✨ Add seeds and stubs-/seeds-<variant> deployment (#114)

### 📦 scripts-json-merge changes

#### Bug Fixes

- 🐛 Never empty the target on invalid source JSON (#116)

## 6.3.0 (2026-12-09)

_Commits from: v6.2.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.2.0' into develop

### 📦 scripts-yaml-merge changes

#### Features

- ✨ preserve target indentation

### 📦 scripts-zz-key changes

#### Features

- ✨ add zz-key legacy-key helper and refresh floating major tags (#112)

## 6.2.0 (2026-12-05)

_Commits from: v6.1.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.1.0' into develop

### 📦 scripts-tf changes

#### Features

- ✨ run terraform directly when there is no secrets.sops.env (#110)

#### Other changes

- ♻️ rename terraform path to root in package.json config (#111)

## 6.1.0 (2026-12-05)

_Commits from: v6.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v6.0.0' into develop

### 📦 scripts-tf changes

#### Features

- ✨ import terraform tf and tf-tenant tools (#109)

## 6.0.0 (2026-10-28)

_Commits from: v5.3.0..HEAD_

### 💥 BREAKING CHANGES

- the zz-update command is removed.

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v5.3.0' into develop

## 5.3.0 (2026-10-28)

_Commits from: v5.2.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v5.2.0' into develop

### 📦 scripts-zz-menu changes

#### Features

- ✨ revamped menus: groups, highlight, detail lines (#105)

## 5.2.0 (2026-10-27)

_Commits from: v5.1.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v5.1.0' into develop

### 📦 scripts-zz-setup changes

#### Features

- ✨ pass all params to zz-use -x; persist menu choices (#103)
- ✨ setup menus and inputs rework, kube/helm/systemd helpers (#104)

## 5.1.0 (2026-10-25)

_Commits from: v5.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v5.0.0' into develop

### 📦 scripts-zz-install changes

#### Features

- ✨ add -f to upgrade the system before installing (#101)

## 5.0.0 (2026-10-24)

_Commits from: v4.12.0..HEAD_

### 💥 BREAKING CHANGES

- zz-input is now zz-load. With a command, zz-call exports the declared outputs only, and a required input left empty now fails unless -n is given.

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.12.0' into develop

### 📦 scripts-git-align changes

#### Bug Fixes

- 🐛 parse -h via zz-args in git-* scripts missing it (#98)

### 📦 scripts-git-release changes

#### Other changes

- 👷 pin release scripts-ref to v4 (#96)

### 📦 scripts-zz changes

#### Other changes

- 📚️ 📝 rewrite root README around current usage (#99)
- 📝 add Usage to every tool README and fix headers (#97)

## 4.12.0 (2026-10-23)

_Commits from: v4.11.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.11.0' into develop

### 📦 scripts-ws-list changes

#### Other changes

- ♻️ add -b/-e/-o filters and remove zz-workspaces (#94)

## 4.11.0 (2026-10-23)

_Commits from: v4.10.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.10.0' into develop

### 📦 scripts-zz-setup changes

#### Other changes

- ♻️ remove config.functions, steps are plain scripts (#95)

## 4.10.0 (2026-10-23)

_Commits from: v4.9.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.9.0' into develop

### 📦 scripts-yaml-render changes

#### Features

- ✨ yaml/json-render, kube-*, zz-require, zz-setup functions (#93)

## 4.9.0 (2026-10-22)

_Commits from: v4.8.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.8.0' into develop

### 📦 scripts-feature-configure changes

#### Bug Fixes

- 🐛 merge only allow-listed fragment stubs (#90)

### 📦 scripts-zz changes

#### Other changes

- ♻️ local variables, verb-first functions, no leading underscores (#92)

### 📦 scripts-zz-bindir changes

#### Bug Fixes

- 🐛 never pick zz-use's scratch boot dir as the install dir (#89)

### 📦 scripts-zz-use changes

#### Other changes

- ♻️ local variables, verb-first functions, no leading underscores (#91)

## 4.8.0 (2026-10-22)

_Commits from: v4.7.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.7.0' into develop

### 📦 scripts-zz changes

#### Other changes

- 👷 run the tests on pull requests only (#88)

## 4.7.0 (2026-10-22)

_Commits from: v4.6.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.6.0' into develop

### 📦 scripts-feature-configure changes

#### Other changes

- ♻️ log per functional block, one line per atomic action (#87)

## 4.6.0 (2026-10-22)

_Commits from: v4.5.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.5.0' into develop

### 📦 scripts-json-validate changes

#### Other changes

- 🎨 conform run.sh scripts to POSIX sh style rules (#85)

### 📦 scripts-zz-use changes

#### Other changes

- ♻️ log one line per install (#86)

## 4.5.0 (2026-10-22)

_Commits from: v4.4.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.4.0' into develop

### 📦 scripts-zz changes

#### Other changes

- 📚️ 📝 formalise POSIX sh style rules from json-validate (#84)

## 4.4.0 (2026-10-21)

_Commits from: v4.3.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.3.0' into develop

### 📦 scripts-feature-configure changes

#### Bug Fixes

- 🐛 skip composer files and hooks when php/composer is missing (#83)

## 4.3.0 (2026-10-20)

_Commits from: v4.2.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.2.0' into develop

### 📦 scripts-zz-setup changes

#### Other changes

- ♻️ externalise fetch and install, share prompts and log steps (#81)

## 4.2.0 (2026-10-19)

_Commits from: v4.1.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.1.0' into develop

### 📦 scripts-zz-setup changes

#### Features

- ✨ remember workspace states between menu calls (#79)

## 4.1.0 (2026-10-17)

_Commits from: v4.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v4.0.0' into develop

### 📦 scripts-zz-setup changes

#### Features

- refuse conflicting workspaces before any step runs

## 4.0.0 (2026-10-17)

_Commits from: v3.1.0..HEAD_

### 💥 BREAKING CHANGES

- 💥 ✨ runnable workspaces declare engines.zz-setup (#77)

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v3.1.0' into develop

## 3.1.0 (2026-10-15)

_Commits from: v3.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v3.0.0' into develop

### 📦 scripts-ws-list changes

#### Other changes

- 👷 pin actions to v5, scripts to v3 and features to v11 (#75)

## 3.0.0 (2026-10-15)

_Commits from: v2.2.0..HEAD_

### 💥 BREAKING CHANGES

- git-workspaces (and the `git workspaces` subcommand) and

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v2.2.0' into develop

### 📦 scripts-zz-persist changes

#### Bug Fixes

- 🐛 accept single-letter keys (#73)

## 2.2.0 (2026-10-14)

_Commits from: v2.1.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v2.1.0' into develop
- update features (#68)

### 📦 scripts-zz-setup changes

#### Features

- ✨ abort on empty required inputs, accept a local checkout path (#71)
- ✨ add org/repo fetch-and-setup script (#70)

### 📦 scripts-zz-use changes

#### Bug Fixes

- 🐛 let update-features push workflow changes with an optional token (#67)

## 2.1.0 (2026-10-08)

_Commits from: v2.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v2.0.0' into develop

### 📦 scripts-zz-use changes

#### Other changes

- 👷 pin tomgrv/actions to v4, scripts-ref to v2 and features to v10 (#66)
- 👷 run update-features every night instead of every week (#65)

## 2.0.0 (2026-10-07)

_Commits from: v1.2.0..HEAD_

### 💥 BREAKING CHANGES

- install-feature, configure-feature and resolve-context no longer exist; use feature-install, feature-configure and feature-context (packages @tomgrv/scripts-feature-*).

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v1.2.0' into develop

## 1.2.0 (2026-10-07)

_Commits from: v1.1.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v1.1.0' into develop

### 📦 scripts-zz-use changes

#### Other changes

- 📝 add UPGRADING guide for breaking changes (#63)

## 1.1.0 (2026-10-07)

_Commits from: v1.0.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v1.0.0' into develop

### 📦 scripts-zz-use changes

#### Bug Fixes

- 🐛 pin tomgrv/actions to v3, release-promote to scripts v1 (#62)

## 1.0.0 (2026-10-07)

_Commits from: v0.34.0..HEAD_

### 💥 BREAKING CHANGES

- every zz_* command is now zz-* (zz-use, zz-log, zz-colors, ...), and the json/yaml tools are now json-<verb>/yaml-<verb>. Old names no longer exist; update callers.

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.34.0' into develop

## 0.34.0 (2026-10-07)

_Commits from: v0.33.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.33.0' into develop

### 📦 scripts-git-fix-orphans changes

#### Features

- ✨ prefix non-gitflow branches without a PR as orphan/ (#60)

## 0.33.0 (2026-10-05)

_Commits from: v0.32.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.32.0' into develop

### 📦 scripts-configure-feature changes

#### Features

- ✨ add .clean KEY for JSON/YAML, keep lockfiles out of lint-staged (#56)

### 📦 scripts-git-release-prod changes

#### Features

- ✨ grant PR and issue write for release comments (#59)

## 0.32.0 (2026-10-05)

_Commits from: v0.31.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.31.0' into develop

### 📦 scripts-zz_menu changes

#### Features

- ✨ add zz_menu numbered CLI menu (#58)

## 0.31.0 (2026-10-03)

_Commits from: v0.30.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.30.0' into develop

### 📦 scripts-merge-yaml changes

#### Bug Fixes

- 🐛 reconcile array objects by id, then name (#53)

### 📦 scripts-php-changed changes

#### Features

- ✨ add script listing PHP test parts affected by a change (#54)

### 📦 scripts-php-list-changed changes

#### Other changes

- ♻️ rename php-changed to php-list-changed (#55)

## 0.30.0 (2026-09-29)

_Commits from: v0.29.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.29.0' into develop

### 📦 scripts-zz_install changes

#### Features

- ✨ add multi-OS system package install utility (#52)

## 0.29.0 (2026-09-28)

_Commits from: v0.28.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.28.0' into develop

### 📦 scripts-merge-yaml changes

#### Bug Fixes

- 🐛 use mikefarah/yq instead of kislyuk/yq (#50)

## 0.28.0 (2026-09-28)

_Commits from: v0.27.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.27.0' into develop

### 📦 scripts-merge-yaml changes

#### Bug Fixes

- 🐛 use kislyuk/yq (jq wrapper) instead of mikefarah/yq (#49)

## 0.27.0 (2026-09-28)

_Commits from: v0.26.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 correct peerDependencies for multiple packages

#### Other changes

- Merge tag 'v0.26.0' into develop

### 📦 scripts-zz_use changes

#### Bug Fixes

- 🐛 harden dependency resolution (#48)

## 0.26.0 (2026-09-27)

_Commits from: v0.25.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.25.0' into develop

### 📦 scripts-configure-feature changes

#### Bug Fixes

- 🐛 handle dangling stub symlinks and require mikefarah yq (#47)
- 🐛 replace frontmatter documents instead of reconciling them (#46)

## 0.25.0 (2026-09-27)

_Commits from: v0.24.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.24.0' into develop
- ♻️ scope package names to @tomgrv/scripts-* and have zz_use loop over peerDependencies (#44)

## 0.24.0 (2026-09-26)

_Commits from: v0.23.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.23.0' into develop
- 🔧 update devcontainer configuration

### 📦 git-hook-precommit changes

#### Other changes

- ♻️ remove redundant command from pre-commit hook

### 📦 zz_use changes

#### Bug Fixes

- resolve bare ./tool and ../tool as local paths, not npm packages (#43)

## 0.23.0 (2026-09-26)

_Commits from: v0.22.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.22.0' into develop

### 📦 zz_use changes

#### Features

- support ./ or /abs local-path origins (#42)

## 0.22.0 (2026-09-25)

_Commits from: v0.21.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.21.0' into develop

### 📦 zz_log changes

#### Bug Fixes

- escape shell-special chars before eval (#41)

## 0.21.0 (2026-09-25)

_Commits from: v0.20.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.20.0' into develop
- update color customizations for title bar

### 📦 git-hook-installplugins changes

#### Bug Fixes

- store PLUGINS config in git hook folder (#38)

### 📦 git-hook-prepush changes

#### Bug Fixes

- 🐛 don't zz_use validate-branch-name (#39)

### 📦 zz_use changes

#### Other changes

- install every tool individually, no core-set bootstrap (#40)

## 0.20.0 (2026-09-15)

_Commits from: v0.19.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 🔧 align update-features workflow with devcontainer-features canonical stub (#37)

#### Other changes

- Merge tag 'v0.19.0' into develop

## 0.19.0 (2026-09-15)

_Commits from: v0.18.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 🔧 remove invalid workflows permission from update-features.yml (#35)
- 🐛 🔧 track moving release-promote/scripts tags in release-prod workflow (#36)

#### Other changes

- Merge tag 'v0.18.0' into develop

## 0.18.0 (2026-09-14)

_Commits from: v0.17.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.17.0' into develop

### 📦 run-workspace-tests changes

#### Features

- ✨ declare tomgrv/scripts sibling deps as peerDependencies (#34)

## 0.17.0 (2026-09-14)

_Commits from: v0.16.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.16.0' into develop

### 📦 run-workspace-tests changes

#### Features

- ✨ add per-workspace test-workspaces CI workflow (#33)

## 0.16.0 (2026-09-14)

_Commits from: v0.15.0..HEAD_

### 📂 Unscoped changes

#### Features

- ✨ add git-hook-xxxx scripts migrated from devcontainer-features (#28)

#### Other changes

- Merge tag 'v0.15.0' into develop

### 📦 run-workspace-tests changes

#### Features

- ✨ add generic per-workspace test entrypoint (#32)

## 0.15.0 (2026-09-13)

_Commits from: v0.14.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.14.0' into develop

### 📦 zz_colors changes

#### Bug Fixes

- drop trailing CR that corrupted GHA log lines (#31)

## 0.14.0 (2026-09-13)

_Commits from: v0.13.0..HEAD_

### 📂 Unscoped changes

#### Features

- ✨ add merge-yaml, dispatch YAML stubs to it in configure-feature (#26)

#### Other changes

- Merge tag 'v0.13.0' into develop

### 📦 zz_args changes

#### Bug Fixes

- 🐛 always rebind $@ for a "#" capture, even with zero args left (#29)

### 📦 zz_use changes

#### Features

- ✨ support glob tool names, use it in setup.sh (#27)

## 0.13.0 (2026-09-12)

_Commits from: v0.12.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 🔧 bump create-pr action pin to v2 (#23)
- 🔧 make zz_args pass-through eval-safe grant workflows perm to update-features (#25)

#### Other changes

- Merge tag 'v0.12.0' into develop

## 0.12.0 (2026-09-12)

_Commits from: v0.11.0..HEAD_

### 📂 Unscoped changes

#### Features

- ✨ add repo help MCP server via .mcp.json (#21)

#### Other changes

- Merge tag 'v0.11.0' into develop
- 📚️ update zz_persist's README table entry for -i/-v/-s (#19)

### 📦 devcontainer changes

#### Features

- add githooks and gitutils features (#5)

### 📦 zz_persist changes

#### Bug Fixes

- mask secret leak in interactive prompt (#20)

## 0.11.0 (2026-09-11)

_Commits from: v0.10.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 route GITLEAKS_LICENSE through env in validate-pr-secret workflow (#17)

#### Other changes

- Merge tag 'v0.10.0' into develop

### 📦 zz_persist changes

#### Features

- add interactive -i/-v/-s prompting (#16)

## 0.10.0 (2026-09-08)

_Commits from: v0.9.0..HEAD_

### 📂 Unscoped changes

#### Bug Fixes

- 🐛 honor bump-version's -r/--range instead of overriding it (#15)

#### Other changes

- Merge tag 'v0.9.0' into develop
- 🔧 bump stale release-promote/scripts-ref pins (#14)

## 0.9.0 (2026-09-08)

_Commits from: v0.8.0..HEAD_

### 📂 Unscoped changes

#### Features

- ✨ add gv, bump-tag, bump-changelog, bump-version packages (#13)

#### Other changes

- Merge tag 'v0.8.0' into develop

## 0.8.0 (2026-09-08)

_Commits from: v0.7.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.7.0' into develop

### 📦 zz_log changes

#### Bug Fixes

- stop double-printing warnings/notices/errors in GitHub Actions (#12)

## 0.7.0 (2026-09-08)

_Commits from: v0.6.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.6.0' into develop

### 📦 devcontainer-features-ai-coding changes

#### Features

- ✨ 🔥 add .clean files for legacy stub cleanup (#10)

## 0.6.0 (2026-09-07)

_Commits from: v0.5.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.5.0' into develop

## 0.5.0 (2026-09-07)

_Commits from: v0.4.0..HEAD_

### 📂 Unscoped changes

#### Features

- ✨ zz_log emits ::warning::/::error:: annotations in GitHub Actions (#8)

#### Other changes

- Merge tag 'v0.4.0' into develop

## 0.4.0 (2026-09-06)

_Commits from: v0.3.0..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge tag 'v0.3.0' into develop
- add devcontainer configuration with features
- 🔧 update devcontainers
- 🚨 exhaustive behavioral coverage for all scripts (#4)

### 📦 load-json changes

#### Bug Fixes

- avoid dash echo mangling backslashes in downloaded JSON (#6)

### 📦 release-main changes

#### Other changes

- 🔧 pin scripts-ref to the released v0.3.0 tag

## 0.3.0 (2026-09-03)

_Commits from: 1f8f641ab8346b0a06735380ec9553077d56304f..HEAD_

### 📂 Unscoped changes

#### Other changes

- Merge branch 'release/0.1.0'
- Merge branch 'release/0.2.0'
- Merge tag 'v0.1.0' into develop
- Merge tag 'v0.2.0' into develop
- scaffold reusable shell script library (#1)
- zz_use's cache/download validity checks hardcoded zz_colors (#2)
- 🔧 allow git push/tag without prompting
- 🔧 bump version to 0.1.0
- 🔧 bump version to 0.2.0
- 🔧 deploy githooks devcontainer feature stubs

### 📦 git-release-beta changes

#### Other changes

- ✨ add gitutils scripts migrated from devcontainer-features (#3)

### 📦 gitutils changes

#### Other changes

- deploy gitutils devcontainer feature stubs

### 📦 release-main changes

#### Other changes

- 🔧 bootstrap-pin scripts-ref to the merge commit

### 📦 zz_use changes

#### Other changes

- install a script's config/ dir alongside it in the bin dir







---
*Generated on 2027-01-02 by [tomgrv/devcontainer-features](https://github.com/tomgrv/devcontainer-features)*
