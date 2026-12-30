# Third-party notices and dependency licence inventory

> **Status:** Draft. This is the Day 1 partial inventory from `yarn.lock` and the workspace `package.json` files at `twenty/v2.76.0`. The full transitive licence scan is Day 2 work and will be added in a separate pull request.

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

## Transitive licence scan status

`yarn.lock` (Yarn Berry format) does not embed SPDX licence metadata, so a transitive scan needs an installed `node_modules`. That scan was not part of Day 1. Until its results are added here, this file is not a complete third-party notice.

Any copyleft, source-available or unknown-licence transitive dependency found by the scan must be reviewed and recorded here before the first customer deployment.
