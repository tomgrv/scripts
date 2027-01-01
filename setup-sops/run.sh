#!/bin/sh
# setup-sops [-v version] — install sops for this machine's OS and CPU
# (linux/darwin, amd64/arm64), verified against the release's checksums file.
# The version is -v, else SOPS_VERSION, else the default below.

. zz-colors

# --- arguments
eval "$(
    zz-args "Install sops (amd64/arm64)" "$0" "$@" <<help
v version version sops version (default: SOPS_VERSION, else 3.13.3)
help
)"

# --- parameters
version=${version:-${SOPS_VERSION:-3.13.3}}
version=${version#v}

os=$(uname -s | tr '[:upper:]' '[:lower:]')
case "$(uname -m)" in
x86_64 | amd64) arch=amd64 ;;
aarch64 | arm64) arch=arm64 ;;
*)
    zz-log e "sops publishes no build for $(uname -m) (amd64 and arm64 only)"
    exit 1
    ;;
esac

# --- run
release="https://github.com/getsops/sops/releases/download/v$version"
sums=$(curl -fsSL --retry 5 --retry-delay 3 --retry-connrefused "$release/sops-v$version.checksums.txt") || {
    zz-log e "Cannot download the checksums of sops $version"
    exit 1
}
sum=$(printf '%s\n' "$sums" | awk -v f="sops-v$version.$os.$arch" '$2 == f { print $1 }')
[ -n "$sum" ] || {
    zz-log e "sops $version has no build for $os/$arch"
    exit 1
}

zz-install -u "$release/sops-v{VERSION}.{OS}.{ARCH}" -v "$version" -s "$sum" sops
