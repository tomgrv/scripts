<!-- @format -->

# ovh-email-mxplan-service

Print the MX Plan service of a domain.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `ovh-email-mxplan-service`.

## Usage

```sh
ovh-email-mxplan-service example.com
```

Prints the `mxplan-...` service whose domain list holds the domain; exits 1 when none does.

## Tests

```sh
bats test.bats
```
