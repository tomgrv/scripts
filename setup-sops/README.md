<!-- @format -->

# setup-sops

Install [`sops`](https://github.com/getsops/sops) for the current OS and CPU:
Linux or macOS, `amd64` or `arm64`. The download is verified against the
release's checksums file.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `setup-sops`.

## Usage

```sh
setup-sops            # default version
setup-sops -v 3.13.2  # or SOPS_VERSION=3.13.2 setup-sops
```

The binary goes to the directory [`zz-bindir`](../zz-bindir) resolves (`ZZ_BIN_DIR` to force one).

## Dependencies

`zz-args`, `zz-colors`, `zz-install`, `zz-log`, `curl`, `sha256sum` or `shasum`.
