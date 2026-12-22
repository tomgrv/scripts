<!-- @format -->

# ovh

Signed OVH API call: curl and authentication for the `ovh-*` scripts.

Part of [`tomgrv/scripts`](https://github.com/tomgrv/scripts) — installed
and linked onto `PATH` as `ovh`.

## Usage

```sh
OVH_APPLICATION_KEY=... OVH_APPLICATION_SECRET=... OVH_CONSUMER_KEY=... \
    ovh GET /email/mxplan
```

Signs the request (`$1$` + SHA-1, OVH scheme) and prints the JSON answer. `OVH_ENDPOINT` is `ovh-eu` (default), `ovh-ca`, `ovh-us` or a base URL. Credentials and the body go to `curl` through its config on stdin, never the command line. Functional scripts (`ovh-email-mxplan-*`) build on it and handle the responses.

## Tests

```sh
bats test.bats
```
