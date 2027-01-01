#!/usr/bin/env bats

load ../tests/helpers.bash

setup() {
    setup_scripts_path
    WORK=$(mktemp -d)
    export WORK ZZ_BIN_DIR="$WORK/bin"
    mkdir -p "$ZZ_BIN_DIR"
    printf '#!/bin/sh\n[ "$1" = -s ] && echo Linux || echo "${MACHINE:-aarch64}"\n' | stub_script uname
    echo binary >"$WORK/sops"
    sum=$(sha256sum "$WORK/sops" | cut -d' ' -f1)
    printf '%s  sops-v3.13.3.linux.arm64\n%s  sops-v3.13.3.linux.amd64\nbad  sops-v1.0.0.linux.arm64\n' "$sum" "$sum" >"$WORK/sums"
    # curl: serve the checksums on stdout, the binary with -o; record URLs.
    stub_script curl <<'STUB'
#!/bin/sh
out="" url=""
while [ $# -gt 0 ]; do
    case "$1" in
    -o) out=$2 && shift ;;
    https://*) url=$1 ;;
    esac
    shift
done
echo "$url" >>"$WORK/urls"
case "$url" in
*checksums.txt) cat "$WORK/sums" ;;
*) cp "$WORK/sops" "$out" ;;
esac
STUB
}

teardown() {
    rm -rf "$WORK"
    teardown_scripts_path
}

@test "setup-sops installs the arm64 build on aarch64" {
    run setup-sops
    [ "$status" -eq 0 ]
    [ -x "$ZZ_BIN_DIR/sops" ]
    grep -q '/v3.13.3/sops-v3.13.3.linux.arm64$' "$WORK/urls"
}

@test "setup-sops installs the amd64 build on x86_64" {
    MACHINE=x86_64 run setup-sops -v v3.13.3
    [ "$status" -eq 0 ]
    grep -q 'sops-v3.13.3.linux.amd64$' "$WORK/urls"
}

@test "setup-sops refuses an unsupported CPU" {
    MACHINE=armv7l run setup-sops
    [ "$status" -ne 0 ]
    [ ! -e "$ZZ_BIN_DIR/sops" ]
}

@test "setup-sops installs nothing on a wrong checksum" {
    SOPS_VERSION=1.0.0 run setup-sops
    [ "$status" -ne 0 ]
    [ ! -e "$ZZ_BIN_DIR/sops" ]
}
