# Security policy

## Current status

FaiHub is an early-stage project. The API-key sharing gateway is not implemented and must not be used with real provider credentials.

## Reporting a vulnerability

Please do not publish exploitable vulnerabilities in public issues. Contact the repository owner privately through GitHub's security reporting feature if it is enabled, or request a private contact channel.

## Credential handling requirements

- Never commit API keys, access tokens, passwords, encryption keys, database credentials or production environment files.
- Provider credentials must be encrypted before persistence. The encryption key must be stored as a server-side secret and never in D1, source control or client code.
- Decryption must occur only inside the trusted gateway immediately before an upstream request.
- Never return credentials in API responses, logs, traces, analytics or error messages.
- Rotate and revoke credentials after suspected exposure.

## Sharing safeguards

A provider integration must remain disabled until its terms permit the proposed shared/third-party usage. A request-rate limit alone is not a financial spending cap. Paid usage requires a verifiable hard spend limit and server-side enforcement before forwarding requests.
