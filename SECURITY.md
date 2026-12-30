# Security Policy

> **Relvo section added 30 Dec 2026 (Draft).** The upstream Twenty security policy is kept unchanged at [.github/SECURITY.md](.github/SECURITY.md) and is reproduced below for reference.

## Relvo CRM

- **Scope:** This policy covers Relvo CRM as maintained in [haseeb099/Relvonix](https://github.com/haseeb099/Relvonix). Relvo is built on Twenty and is not affiliated with Twenty.com, PBC. Do not send Relvo-specific reports to Twenty's security contact unless the issue also affects upstream Twenty.
- **Reporting a vulnerability:** Please do not open a public GitHub issue for a suspected vulnerability. A dedicated Relvo security contact address has not been published yet. Until it is, report privately to the repository owner through GitHub, for example with a private vulnerability report if that feature is enabled for this repository, and include a description and reproduction steps where possible.
- **Supported versions:** Relvo has no released version yet. The current base is upstream `twenty/v2.76.0`. Security fixes from later upstream stable releases are tracked through the upstream sync process described in [docs/UPSTREAM.md](docs/UPSTREAM.md).
- **Expectations for contributors:** Never commit secrets, credentials, tokens or customer data. Keep `ENTERPRISE_KEY` unset unless Relvo holds a valid entitlement. Report suspected secret exposure to the owner privately.

---

## Upstream Twenty security policy (unchanged)

The text below is the upstream policy from `.github/SECURITY.md` at `twenty/v2.76.0`. It applies to upstream Twenty.

## Reporting a Vulnerability

Reporting any potential vulnerabilities is strongly encouraged.

If you suspect a vulnerability, please take the following steps:
- Contact the team at security@twenty.com.
- Include a comprehensive description of the potential vulnerability and steps to reproduce the issue, if possible. The more information you can provide, the quicker Twenty can address the problem.

You can expect a response to your initial report within one business day.
While the core team works on addressing the issue, please maintain confidentiality about the vulnerability to ensure the security of all users.
Please refrain from exploiting the vulnerability or revealing the problem to others.

While Twenty doesn't have a formal bug bounty program right now due to the project's nascent stage, rest assured that:

- You will get a response within one business day.
- Your report and all accompanying data will receive the highest level of confidentiality.
- Your contribution is greatly appreciated, and Twenty would acknowledge your role in the vulnerability fix, if you opt for identification.
- Twenty will grant you permission to publicly discuss your findings once users have had a reasonable time to apply the patch after it becomes available.
- Twenty guarantees not to pursue any legal action as long as the vulnerability is not exploited.

## Security Features
Efforts are continually made to enhance the security of the product.
If you have any recommendations or feature request that could enhance the product's security, please share them via the discussion forum.

⚠️ Note this does not apply to security vulnerabilities. If you're in doubt, then always follow the security vulnerability process
