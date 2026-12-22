<!-- @format -->

# ovh-email-mxplan-account

Make sure an MX Plan mailbox exists.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `ovh-email-mxplan-account`.

## Usage

```sh
OVH_MXPLAN_PASSWORD=... ovh-email-mxplan-account [-s mxplan-xxxx-1] jane@example.com
```

An MX Plan comes with pre-created, unconfigured accounts. The first free one gets the address (`PUT .../account/<slot>` with `login` and `domain`), then the password from `OVH_MXPLAN_PASSWORD` once its task is done. An existing mailbox is left untouched, so the call is idempotent. The service defaults to the one holding the domain (`ovh-email-mxplan-service`).

## Tests

```sh
bats test.bats
```
