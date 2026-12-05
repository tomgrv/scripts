#!/bin/sh
# tf [-p dir] <terraform args>             terraform under sops exec-env <dir>/secrets.sops.env (plain terraform without that file)
# tf [-p dir] tenant ...                  see tf-tenant
# <dir>: -p, else package.json .config.terraform.root, else $TF_ROOT, else the current directory.
. zz-colors

set -e

eval $(
    zz-args "Terraform under sops exec-env, with tenant helpers" $0 "$@" <<-help
        p   path    root    Terraform directory (default: package.json .config.terraform.root, \$TF_ROOT, then the current directory)
        #   args    args    terraform arguments, or: tenant init|plan|apply|output [tenant] / tenant set <tenant>
help
)

[ -n "$root" ] || root=$(jq -r '.config.terraform.root // empty' package.json 2>/dev/null || true)
root=${root:-${TF_ROOT:-.}}

quote() { printf "'%s'" "$(printf %s "$1" | sed "s/'/'\\\\''/g")"; }

tf() {
    args=
    for a in "$@"; do args="$args $(quote "$a")"; done
    if [ -f "$root/secrets.sops.env" ]; then
        sops exec-env "$root/secrets.sops.env" "terraform -chdir=$(quote "$root")$args"
    else
        eval "terraform -chdir=$(quote "$root")$args"
    fi
}

if [ "$1" = "tenant" ]; then
    shift
    TF_ROOT=$root exec tf-tenant "$@"
fi

tf "$@"
