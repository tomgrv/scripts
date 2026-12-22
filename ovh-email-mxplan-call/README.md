<!-- @format -->

# ovh-email-mxplan-call

Signed OVH API call.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `ovh-email-mxplan-call`.

## Usage

```sh
OVH_APPLICATION_KEY=... OVH_APPLICATION_SECRET=... OVH_CONSUMER_KEY=... \
    ovh-email-mxplan-call GET /email/mxplan
```

Signs the request (`$1$` + SHA-1, OVH scheme) and prints the JSON answer. `OVH_ENDPOINT` is `ovh-eu` (default), `ovh-ca`, `ovh-us` or a base URL. Credentials and the body go to `curl` through its config on stdin, never the command line. Works for any OVH API path, not only `/email/mxplan`.

## Tests

```sh
bats test.bats
```
