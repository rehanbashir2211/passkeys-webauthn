# Passkeys WebAuthn

Server-side passkey registration and verification for the WebAuthn ceremony. A browser passkey is accepted only after the attestation is checked, and a later sign-in is accepted only when the assertion signature matches the stored public key.

The samples are a real `localhost` ceremony: relying party id `localhost`, origin `http://localhost:8500`.

## What the example does

`index.cfm` runs both steps with the captured navigator responses in `samples/`:

1. **Add a passkey.** `samples/registration.json` is a `navigator.credentials.create()` result. The service checks the attestation through WebAuthn and returns the credential id to store.
2. **Verify a passkey.** `samples/authentication.json` is a `navigator.credentials.get()` result. The service rebuilds the authenticator from `samples/stored-credential.json` and checks the signature.

A passing request returns JSON shaped like this:

```json
{
  "register": {
    "ok": true,
    "credentialId": "YMEfgWNyLHL9okii61ggo6baNQnffIoY9jHt7WgE3u4",
    "error": ""
  },
  "verify": {
    "ok": true,
    "credentialId": "BqUUviV2grV9HJYvEWLnMqqLAIh99UjCkSQuiqRxJ6c",
    "error": ""
  }
}
```

Point the site root at this repository and request `index.cfm`.

## Repository

```text
passkeys-webauthn/
  index.cfm                         Add-passkey and verify example
  Application.cfc                   Loads the WebAuthn library
  src/PasskeyService.cfc            Registration and authentication checks
  samples/registration.json         Captured create() response
  samples/stored-credential.json    Public key saved after registration
  samples/authentication.json       Captured get() response
  tests/passkey_example_test.cfm
  lib/webauthn4j-0.21.0.wso2v1.jar
```

## Tests

`tests/passkey_example_test.cfm` runs the same example the index page uses:

- the registration sample is accepted
- the authentication sample is accepted against the stored credential
- changing the assertion signature is rejected

Request it from the site root. A good run ends with:

```text
passkey_example_test: PASS
```

## Production notes

- Store the registration record, including `attestationObject`, and the challenge that was issued for that ceremony.
- Check the relying party id and origin for the environment that issued the challenge. These samples are fixed to `localhost`.
- After a successful sign-in, persist the new signature counter from the authenticator data.
- The library on the classpath is WebAuthn4J 0.21.0.
