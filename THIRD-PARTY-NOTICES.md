# Third-party notices and dependency licence inventory

> **Status:** Draft. Updated with the Day 2 (D02) scan of installed dependencies at `twenty/v2.76.0`. Pending review; not a final compliance sign-off.

## Summary at `twenty/v2.76.0` (`eebb0688834b3dea04afd4fe8f14dcdd1fb871f4`)

- **Lockfile entries (`yarn.lock`):** 4,251 resolved package descriptors
- **Unique direct runtime dependencies across workspace `package.json` files:** 305
- **Unique direct devDependencies across workspace `package.json` files:** 214
- **Notable runtime dependency ecosystems:** NestJS, TypeORM, PostgreSQL (`pg`), Redis (`ioredis`, `redis`, `bullmq`), ClickHouse (`@clickhouse/client`), GraphQL/Apollo, React/Vite, AWS SDK v3, Google APIs, Stripe SDK, Sentry, OpenAI/Anthropic/Google AI SDKs, Cloudflare SDK, PDF (`@react-pdf/renderer`, `pdfjs-dist`).

## Packages inside this repository with their own licence files

| Path | Licence |
| --- | --- |
| [LICENSE](LICENSE) (root) | AGPLv3 with the Twenty Application Exception, plus MIT packages and The Twenty.com Commercial License for `/* @license Enterprise */` files |
| [packages/twenty-sdk/LICENSE](packages/twenty-sdk/LICENSE) | MIT |
| [packages/twenty-shared/LICENSE](packages/twenty-shared/LICENSE) | MIT (note: 5 files in this package carry `/* @license Enterprise */`) |
| [packages/twenty-ui/LICENSE](packages/twenty-ui/LICENSE) | MIT |
| [packages/twenty-cli/LICENSE](packages/twenty-cli/LICENSE) | MIT |

See [docs/LICENSE-AUDIT.md](docs/LICENSE-AUDIT.md) for the full first-party licence audit.

## Third-party dependency licence scan (Day 2)

The Day 2 scan read the declared licences of **3,756** unique installed third-party packages (name and version) on linux-x64 after `yarn install --immutable`. It includes development dependencies and optional packages for that platform. Packages for macOS, Windows and other architectures were not installed and were not scanned. The full per-package inventory is in [docs/THIRD-PARTY-LICENCE-SCAN.md](docs/THIRD-PARTY-LICENCE-SCAN.md).

| Finding | Packages | Action for Relvo |
| --- | --- | --- |
| GPL and AGPL dependencies | None found | AGPL obligations still come from the Twenty core itself |
| LGPL (2) | @img/sharp-libvips-linux-x64@1.3.4 (LGPL-3.0-or-later), rollup-plugin-dts@6.4.1 (LGPL-3.0-only) | Keep the LGPL notices. Keep libvips unmodified and replaceable. rollup-plugin-dts is a build-time tool |
| MPL family (6) | axe-core, dompurify, harmony-reflect, lightningcss, lightningcss-linux-x64-gnu, web-push | File-level copyleft. Keep notices; publish changes to these files if any are modified and distributed |
| Cal.com Commercial License (EE) | @calcom/embed-core, @calcom/embed-react, @calcom/embed-snippet | Removed from Relvo onboarding and getting started. The frontend booking components and the twenty-front dependency were deleted, and the server hides the booking step. twenty-website is unchanged and still uses @calcom/embed-react, so these packages remain in yarn.lock; review twenty-website separately before distributing it |
| Zapier Platform Agreement | zapier-platform-cli, zapier-platform-core, zapier-platform-schema (twenty-zapier) | Review the Zapier terms before shipping or redistributing twenty-zapier |
| Sentry FSL-1.1-Apache-2.0 | sentry CLI 0.50.0 | Build tooling only. Do not redistribute it without a further review |
| No licence declared | @recallai/desktop-sdk 2.0.29 | Used only by the companion desktop app. Exclude it from Relvo |

Seven packages declare no licence field. Six of them contain MIT or MIT-style terms in their bundled licence or readme files; the seventh is `@recallai/desktop-sdk`.

Each dependency remains under its own licence, and its original licence and copyright notices must be retained when it is distributed. Before the first customer deployment, generate the notices for the exact production build and target platform, and confirm the exclusions above. This file is not legal advice.
