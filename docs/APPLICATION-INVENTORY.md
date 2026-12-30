# Relvo CRM — Upstream SDKs & Application Inventory

> **Status:** Draft (verified from `twenty/v2.76.0`, commit `eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)

## 1. Supported SDKs & Developer Tooling (All MIT-Licensed)

| Package | Path | Version | Licence | Purpose |
| --- | --- | --- | --- | --- |
| `twenty-sdk` | `packages/twenty-sdk` | `2.76.0` | MIT | Official application SDK (manifests, logic functions, front components) |
| `twenty-client-sdk` | `packages/twenty-client-sdk` | `2.76.0` | MIT | Typed GraphQL/REST API client SDK |
| `twenty` (CLI) | `packages/twenty-cli` | `2.76.0` | MIT | CLI for scaffolding, building, syncing, and deploying Twenty apps |
| `create-twenty-app` | `packages/create-twenty-app` | `2.54.0` | MIT | App project initializer |
| `twenty-ui` | `packages/twenty-ui` | `2.76.0` | MIT | Shared React UI component library |
| `twenty-shared` | `packages/twenty-shared` | workspace | MIT* | Shared types/utils (***CAVEAT: contains 5 `@license Enterprise` files**) |

## 2. Public Marketplace Applications (`packages/twenty-apps/public/` — 22 Apps, All MIT)

All 15 previously identified applications are present and MIT-licensed, plus 7 additional public apps:

| App Package | Version | Licence | Category / Notes |
| --- | --- | --- | --- |
| `@twentyhq/slack` | 1.10.6 | MIT | Messaging (requires Slack App OAuth creds) |
| `@twentyhq/teams` | 1.5.1 | MIT | Messaging (requires Microsoft Azure AD app creds) |
| `@twentyhq/meet` | 1.1.1 | MIT | Meetings (requires Google Cloud OAuth creds) |
| `@twentyhq/granola` | 1.1.1 | MIT | Meeting notes (requires Granola API/account) |
| `@twentyhq/fathom` | 1.2.1 | MIT | Meeting recordings (requires Fathom API key) |
| `@twentyhq/github` | 1.0.0 | MIT | Developer (requires GitHub App/OAuth creds) |
| `@twentyhq/last-contact` | 1.15.3 | MIT | CRM utility (self-contained) |
| `@twentyhq/exa` | 1.1.0 | MIT | Web research (requires paid Exa API key) |
| `@twentyhq/people-data-labs` | 1.5.1 | MIT | Enrichment (requires paid PDL API key) |
| `@twentyhq/call-recorder` | 1.26.1 | MIT | Call recording (requires telephony/recording provider) |
| `@twentyhq/linkedin` | 1.13.1 | MIT | Social/messaging (requires provider/API creds) |
| `@twentyhq/whatsapp` | 1.14.1 | MIT | Messaging (requires Meta WhatsApp Business API) |
| `@twentyhq/instagram` | 1.3.1 | MIT | Messaging (requires Meta Graph API) |
| `@twentyhq/messenger` | 1.3.1 | MIT | Messaging (requires Meta Graph API) |
| `@twentyhq/telegram` | 1.3.3 | MIT | Messaging (requires Telegram Bot/API creds) |
| `@twentyhq/aircall` | 1.0.0 | MIT | Telephony (new in upstream; requires Aircall account) |
| `@twentyhq/allo` | 1.0.4 | MIT | Telephony (new in upstream; requires Allo account) |
| `@twentyhq/companion-app` | 0.1.1 | MIT | Companion app integration |
| `@twentyhq/discord` | 0.2.1 | MIT | Messaging (requires Discord bot/OAuth) |
| `@twentyhq/fireflies` | 0.4.1 | MIT | Meeting notes (requires Fireflies API key) |
| `@twentyhq/google-chat` | 0.5.1 | MIT | Messaging (requires Google Workspace app) |
| `@twentyhq/help-center` | 1.0.0 | MIT | Support/help center |

- **Examples (MIT):** `document-generator`, `hello-world`, `media-notes`, `postcard`.
- **Internal (MIT):** `real-estate` (0.7.1).
- **Fixtures (MIT):** 5 test fixture apps.
- **Runtime self-hosted verification:** Application installation and runtime compatibility have not been verified. The Day 2 local environment setup did not include application installation tests.
