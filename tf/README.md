<!-- @format -->

# tf

Run terraform under sops exec-env, with tenant helpers.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `tf`.

## Usage

```sh
tf [-p dir] <terraform args>
tf [-p dir] tenant <init|plan|apply|output|set> [tenant] [args]
tf plan
tf -p infra apply -auto-approve
```

`<dir>` is `-p <dir>`, else `package.json` `.config.terraform.root` (the former `.config.terraform.path` still answers, with a deprecation warning), else `$TF_ROOT`, else the current directory. Terraform runs as `sops exec-env <dir>/secrets.sops.env "terraform -chdir=<dir> ..."`, so the variables of that age-encrypted file (provider tokens, `TF_VAR_*`) reach it. Without that file, terraform runs directly.

## Tests

```sh
bats test.bats
```
