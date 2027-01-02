#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK_DIR=$(mktemp -d)
    cd "$WORK_DIR" || exit 1
    git init -q
    git config user.email "test@example.com"
    git config user.name "Test"
    git config commit.gpgsign false
    git commit -q --allow-empty -m "init"
}

teardown() {
    cd /
    rm -rf "$WORK_DIR"
    teardown_scripts_path
}

@test "feature-configure is installed on PATH and syntactically valid" {
    command -v feature-configure
    run sh -n "$BATS_TEST_DIRNAME/run.sh"
    [ "$status" -eq 0 ]
}

@test "feature-configure -h prints usage and exits non-zero" {
    run feature-configure -h
    [ "$status" -ne 0 ]
    [[ "$output" == *"Usage:"* ]]
}

@test "feature-configure errors without a feature argument" {
    run feature-configure
    [ "$status" -ne 0 ]
}

@test "feature-configure errors when the source directory does not exist" {
    run feature-configure -s "$WORK_DIR/nonexistent" myfeature
    [ "$status" -ne 0 ]
    [[ "$output" == *"does not exist"* ]]
}

@test "feature-configure copies a new plain-text stub file into the cwd" {
    mkdir -p src/stubs
    echo "line1" >src/stubs/plain.txt
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f "$WORK_DIR/plain.txt" ]
    grep -q line1 "$WORK_DIR/plain.txt"
}

@test "feature-configure replaces a dangling destination symlink with the stub" {
    mkdir -p src/stubs/sub
    echo "line1" >src/stubs/sub/plain.md
    mkdir -p sub
    ln -s ../missing/plain.md sub/plain.md
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [[ "$output" == *"dangling symlink"* ]]
    [ ! -L sub/plain.md ]
    grep -q line1 sub/plain.md
}

@test "feature-configure merges a json stub into an existing json file" {
    mkdir -p src/stubs
    echo '{"b":2}' >src/stubs/config.json
    echo '{"a":1}' >config.json
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    result=$(cat config.json)
    [[ "$result" == *'"a"'* ]]
    [[ "$result" == *'"b"'* ]]
}

@test "feature-configure copies a json stub as-is when destination doesn't exist" {
    mkdir -p src/stubs
    echo '{"a":1}' >src/stubs/newfile.json
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f newfile.json ]
    grep -q '"a"' newfile.json
}

@test "feature-configure reconciles a fragment additively into an existing plain-text file" {
    mkdir -p src/stubs
    printf 'line1\nline2\n' >src/stubs/frag.txt
    printf 'existing1\n' >frag.txt

    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    grep -q existing1 frag.txt
    grep -q line1 frag.txt
    grep -q line2 frag.txt
}

@test "feature-configure replaces an existing file when the stub is not a mergeable fragment type" {
    mkdir -p src/stubs
    printf -- '---\nname: skill\ndescription: d\n---\n\n# Skill\n' >src/stubs/SKILL.md
    printf '# Skill\n\nold body\n' >SKILL.md

    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(head -n1 SKILL.md)" = "---" ]
    cmp -s src/stubs/SKILL.md SKILL.md
}

@test "feature-configure replaces an existing file when the stub is a shebang script" {
    mkdir -p src/stubs
    printf '#!/bin/sh\nif a; then\n    if b; then\n        c\n    fi\nfi\n' >src/stubs/run.sh
    printf '#!/bin/sh\nif a; then\n    old\nfi\n' >run.sh

    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp -s src/stubs/run.sh run.sh
    sh -n run.sh
}

@test "feature-configure replaces an existing Dockerfile or XML stub wholesale" {
    mkdir -p src/stubs
    printf '<a>\n  <b/>\n</a>\n' >src/stubs/r.xml
    printf '<a>\n  <c/>\n</a>\n' >r.xml

    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp -s src/stubs/r.xml r.xml
}

@test "feature-configure strips a leading underscore prefix from stub filenames" {
    mkdir -p src/stubs
    echo "content" >src/stubs/_prefix.actual.txt
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f actual.txt ]
    [ ! -f _prefix.actual.txt ]
}

@test "feature-configure adds hash-prefixed stub destinations to .gitignore" {
    mkdir -p src/stubs
    echo "secretcontent" >'src/stubs/#ignored.txt'
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f ignored.txt ]
    grep -qxF "./ignored.txt" .gitignore
}

@test "feature-configure preserves executable permission bits from stub source" {
    mkdir -p src/stubs
    printf '#!/bin/sh\necho hi\n' >src/stubs/exec.sh
    chmod 755 src/stubs/exec.sh
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -x exec.sh ]
}

@test "feature-configure deploys stub symlinks when the destination doesn't already exist" {
    mkdir -p src/stubs
    echo "target-content" >src/stubs/real.txt
    ln -s real.txt src/stubs/linked.txt
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -L linked.txt ]
}

@test "feature-configure .clean RMV untracks a file but keeps it on disk" {
    echo "legacy" >legacy.txt
    git add legacy.txt
    git commit -q -m "add legacy"

    mkdir -p src/stubs
    echo "RMV legacy.txt" >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f legacy.txt ]
    ! git ls-files --error-unmatch legacy.txt >/dev/null 2>&1
}

@test "feature-configure .clean DEL deletes a file and untracks it" {
    echo "obsolete" >obsolete.txt
    git add obsolete.txt
    git commit -q -m "add obsolete"

    mkdir -p src/stubs
    echo "DEL obsolete.txt" >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ ! -f obsolete.txt ]
    ! git ls-files --error-unmatch obsolete.txt >/dev/null 2>&1
}

@test "feature-configure .clean KEY removes a key from a JSON file" {
    cat >package.json <<'EOF'
{
    "name": "t",
    "lint-staged": {
        "old-glob.json": ["old"],
        "keep.json": ["keep"]
    }
}
EOF
    mkdir -p src/stubs
    echo 'KEY package.json ["lint-staged","old-glob.json"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(jq -r '."lint-staged" | has("old-glob.json")' package.json)" = "false" ]
    [ "$(jq -r '."lint-staged" | has("keep.json")' package.json)" = "true" ]
    [ "$(jq -r '.name' package.json)" = "t" ]
}

@test "feature-configure .clean KEY handles keys with glob characters and spaces in the path list" {
    cat >package.json <<'EOF'
{
    "lint-staged": {
        "!(*schema).json": ["normalize"],
        "*.php": ["lint"]
    }
}
EOF
    mkdir -p src/stubs
    printf '%s\n' 'KEY package.json ["lint-staged", "!(*schema).json"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(jq -r '."lint-staged" | keys | join(",")' package.json)" = "*.php" ]
}

@test "feature-configure .clean KEY is a no-op when the key or file is missing" {
    echo '{"a": 1}' >data.json
    cp data.json data.before
    mkdir -p src/stubs
    printf '%s\n' 'KEY data.json ["missing","key"]' 'KEY nofile.json ["a"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp data.json data.before
    [ ! -f nofile.json ]
}

@test "feature-configure .clean KEY rejects a path that is not a JSON array and leaves the file alone" {
    echo '{"a": {"b": 1}}' >data.json
    cp data.json data.before
    mkdir -p src/stubs
    printf '%s\n' 'KEY data.json .a.b' 'KEY data.json []' 'KEY data.json' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp data.json data.before
    [[ "$output" == *"Invalid"* ]]
}

@test "feature-configure .clean KEY skips a file that is not valid JSON" {
    printf '%s\n' '{ not json' >broken.json
    cp broken.json broken.before
    mkdir -p src/stubs
    printf '%s\n' 'KEY broken.json ["a"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp broken.json broken.before
}

@test "feature-configure .clean KEY runs before the stub merge, so the stub's value replaces the old one" {
    mkdir -p src/stubs
    echo '{"keep": 1, "legacy": 2}' >src/stubs/data.json
    echo '{"legacy": 0}' >data.json
    echo 'KEY data.json ["legacy"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(jq -r '.keep' data.json)" = "1" ]
    [ "$(jq -r '.legacy' data.json)" = "2" ]
}

@test "feature-configure .clean KEY leaves a key gone when the stub no longer has it" {
    mkdir -p src/stubs
    echo '{"keep": 1}' >src/stubs/data.json
    echo '{"legacy": 0, "own": true}' >data.json
    echo 'KEY data.json ["legacy"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(jq -r 'has("legacy")' data.json)" = "false" ]
    [ "$(jq -r '.own' data.json)" = "true" ]
}

@test "feature-configure replaces a workflow whole, strips !!= markers and leaves a linked stub intact" {
    mkdir -p src/stubs/.github/workflows .github/workflows
    printf 'name: CI\nref: "!!=v7!!"\n' >src/stubs/.github/workflows/ci.yml
    printf 'name: Mine\nextra: 1\n' >.github/workflows/ci.yml
    printf 'name: Linked\n' >src/stubs/.github/workflows/linked.yml
    ln -s ../../src/stubs/.github/workflows/linked.yml .github/workflows/linked.yml
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(cat .github/workflows/ci.yml)" = "$(printf 'name: CI\nref: "v7"')" ]
    [ "$(cat src/stubs/.github/workflows/linked.yml)" = "name: Linked" ]
}

# --- YAML (needs mikefarah/yq, as yaml-merge does) -------------------------

require_mikefarah_yq() {
    yq --version 2>&1 | grep -q mikefarah || skip "needs mikefarah/yq"
}

@test "feature-configure .clean KEY replaces a scalar in a YAML file with the stub's value" {
    require_mikefarah_yq
    cat >wf.yml <<'EOF'
# consumer workflow
jobs:
  review:
    if: old-gate # keep this comment
    runs-on: ubuntu-latest
EOF
    mkdir -p src/stubs
    cat >src/stubs/wf.yml <<'EOF'
jobs:
  review:
    if: new-gate
    runs-on: ubuntu-latest
EOF
    echo 'KEY wf.yml ["jobs","review","if"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(yq '.jobs.review.if' wf.yml)" = "new-gate" ]
    grep -q "# consumer workflow" wf.yml
}

@test "feature-configure .clean KEY fixes a broken scalar inside a list element selected by name" {
    require_mikefarah_yq
    cat >wf.yml <<'EOF'
jobs:
  sync:
    steps:
      - name: Other step
        with:
          repository: untouched
      - name: Create pull request
        with:
          repository: org/{{ matrix.name }}
          keep: me
EOF
    mkdir -p src/stubs
    cat >src/stubs/wf.yml <<'EOF'
jobs:
  sync:
    steps:
      - name: Create pull request
        with:
          repository: org/${{ matrix.name }}
EOF
    cat >src/stubs/.clean <<'EOF'
KEY wf.yml ["jobs","sync","steps",{"name":"Create pull request"},"with","repository"]
EOF
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(yq '.jobs.sync.steps[1].with.repository' wf.yml)" = 'org/${{ matrix.name }}' ]
    [ "$(yq '.jobs.sync.steps[1].with.keep' wf.yml)" = "me" ]
    [ "$(yq '.jobs.sync.steps[0].with.repository' wf.yml)" = "untouched" ]
}

@test "feature-configure .clean KEY removes a YAML key so the merge cannot leave two exclusive triggers" {
    require_mikefarah_yq
    cat >wf.yml <<'EOF'
on:
  push:
    paths:
      - old/**
EOF
    mkdir -p src/stubs
    cat >src/stubs/wf.yml <<'EOF'
on:
  push:
    paths-ignore:
      - '**/*.md'
EOF
    echo 'KEY wf.yml ["on","push","paths"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(yq '.on.push | has("paths")' wf.yml)" = "false" ]
    [ "$(yq '.on.push | has("paths-ignore")' wf.yml)" = "true" ]
}

@test "feature-configure .clean KEY is a no-op when a name selector or index does not resolve" {
    require_mikefarah_yq
    cat >wf.yml <<'EOF'
jobs:
  sync:
    steps:
      - name: Only step
        run: echo
EOF
    cp wf.yml wf.before
    mkdir -p src/stubs
    cat >src/stubs/.clean <<'EOF'
KEY wf.yml ["jobs","sync","steps",{"name":"Missing"},"run"]
KEY wf.yml ["jobs","sync","steps",5,"run"]
KEY wf.yml ["jobs","other"]
EOF
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp wf.yml wf.before
}

@test "feature-configure .clean KEY handles YAML holding multi-line block scalars" {
    # yq serialises a block scalar as a JSON string with an escaped \n, which
    # a shell echo (dash) would expand into a raw newline and break the JSON.
    require_mikefarah_yq
    cat >wf.yml <<'EOF'
jobs:
  sync:
    steps:
      - name: Report
        run: |
          echo one
          echo two
        if: old
EOF
    mkdir -p src/stubs
    cat >src/stubs/wf.yml <<'EOF'
jobs:
  sync:
    steps:
      - name: Report
        if: new
EOF
    echo 'KEY wf.yml ["jobs","sync","steps",{"name":"Report"},"if"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(yq '.jobs.sync.steps[0].if' wf.yml)" = "new" ]
    [ "$(yq '.jobs.sync.steps[0].run' wf.yml)" = "$(printf 'echo one\necho two')" ]
}

@test "feature-configure .clean KEY removes a key whose value is null, in JSON and in YAML" {
    require_mikefarah_yq
    printf '%s\n' '{"gone": null, "keep": 1, "list": [null, 2]}' >data.json
    printf '%s\n' 'gone: null' 'keep: 1' >data.yml
    mkdir -p src/stubs
    cat >src/stubs/.clean <<'EOF'
KEY data.json ["gone"]
KEY data.json ["list",0]
KEY data.yml ["gone"]
EOF
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ "$(jq -c . data.json)" = '{"keep":1,"list":[2]}' ]
    [ "$(yq -o=json -I0 . data.yml)" = '{"keep":1}' ]
}

@test "feature-configure .clean KEY skips files that are neither JSON nor YAML" {
    echo "line" >notes.txt
    cp notes.txt notes.before
    mkdir -p src/stubs
    echo 'KEY notes.txt ["a"]' >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    cmp notes.txt notes.before
    [[ "$output" == *"only JSON and YAML"* ]]
}

@test "feature-configure does not deploy .clean itself as a stub" {
    mkdir -p src/stubs
    echo "RMV foo.txt" >src/stubs/.clean
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ ! -f .clean ]
}

@test "feature-configure runs configure-*.sh scripts from source when at repo top level" {
    cat >src-configure.sh <<'EOF'
EOF
    mkdir -p src
    cat >"src/configure-thing.sh" <<EOF
#!/bin/sh
touch "$WORK_DIR/configure-ran.txt"
EOF
    chmod +x src/configure-thing.sh
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f "$WORK_DIR/configure-ran.txt" ]
}

@test "feature-configure skips configure-*.sh scripts when not at repo top level" {
    mkdir -p src sub
    cat >"src/configure-thing.sh" <<EOF
#!/bin/sh
touch "$WORK_DIR/configure-ran-sub.txt"
EOF
    chmod +x src/configure-thing.sh
    cd sub
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ ! -f "$WORK_DIR/configure-ran-sub.txt" ]
    [[ "$output" == *"Not in top level directory"* ]]
}

@test "feature-configure seeds without overwriting, and deploys only the chosen variant" {
    mkdir -p src/stubs src/seeds src/seeds-a/d src/seeds-b src/stubs-a src/stubs-b
    echo s >src/seeds/s.md
    echo a >src/seeds-a/d/a.md
    echo b >src/seeds-b/b.md
    echo xa >src/stubs-a/x.txt
    echo xb >src/stubs-b/y.txt
    echo mine >s.md
    run feature-configure -s "$WORK_DIR/src" -v a myfeature
    [ "$status" -eq 0 ]
    [ "$(cat s.md)" = mine ]
    [ -f d/a.md ] && [ -f x.txt ]
    [ ! -e b.md ] && [ ! -e y.txt ]
}

@test "feature-configure reads the variant feature-install saved" {
    mkdir -p src/stubs-a
    echo xa >src/stubs-a/x.txt
    echo a >src/variant
    run feature-configure -s "$WORK_DIR/src" myfeature
    [ "$status" -eq 0 ]
    [ -f x.txt ]
}

@test "feature-configure fails on an unknown variant" {
    mkdir -p src/stubs
    run feature-configure -s "$WORK_DIR/src" -v nope myfeature
    [ "$status" -ne 0 ]
}

@test "feature-configure fails when a variant's stub cannot be deployed" {
    mkdir -p src/stubs src/stubs-a
    mkdir -p src/stubs-a/sub
    echo x >src/stubs-a/sub/file.txt
    echo blocker >sub
    run feature-configure -s "$WORK_DIR/src" -v a myfeature
    [ "$status" -ne 0 ]
}
