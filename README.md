# FaiHub

**Community-powered AI API sharing platform.**

FaiHub aims to let members contribute provider access and use a shared, OpenAI-compatible AI gateway with transparent quotas, per-model usage statistics and an internal credit ledger.

> **Early development:** this repository is a public source-code project, not a live service. Do not submit API keys or personal data. Key sharing and paid-provider routing are deliberately disabled until provider terms, quota enforcement, billing safeguards and security reviews are complete.

## Current foundation

- Cloudflare Workers + D1 starter
- Health endpoint: `GET /health`
- Model catalogue endpoint: `GET /v1/models`
- Initial relational schema for providers, models, encrypted-key metadata, usage, credits and audit events
- No provider secrets, user keys or production credentials are stored in this repository

## Local development

Requirements: Node.js 20+ and a Cloudflare account for remote deployment.

```bash
npm install
npm run db:migrate:local
npm run dev
```

The local Worker runs with Wrangler. Configure a D1 database and update the database ID in `wrangler.toml` before deploying.

## Database

Create a D1 database:

```bash
npx wrangler d1 create faihub-db
```

Copy the returned database ID into `wrangler.toml`, then apply migrations:

```bash
npm run db:migrate:local
npm run db:migrate:remote
```

## Security principles

- Never expose provider API keys to browsers or API clients.
- Encrypt contributed credentials with a key held only in the server-side secret store.
- Do not enable a provider until its terms explicitly permit the intended third-party/shared use.
- Do not describe a quota as a spending cap unless it is enforced by a verifiable hard limit.
- Keep paid or unbounded billing providers disabled until a hard financial ceiling can be guaranteed.
- Use opt-in contribution, per-user limits, abuse controls and an auditable credit ledger.

See [SECURITY.md](SECURITY.md).

## Planned milestones

1. Authentication, sessions and account recovery.
2. Provider/model catalogue with source, plan and terms metadata.
3. Secure credential vault and provider-specific adapters.
4. Quota engine, hard spending safeguards and usage accounting.
5. Credit ledger, anti-abuse limits and admin controls.
6. OpenAI-compatible chat completions and streaming.
7. Closed beta, monitoring and security review.

## License

No license has been selected yet. Until a license is added, standard copyright applies; do not assume the code is open for reuse.
