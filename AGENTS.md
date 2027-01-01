# AGENTS.md — mess.systems blueprints

mess.systems is a fictional company that collects and tests templates and tools for AI inside a company. Anyone can reuse them.

## Start
- Read README.md and TEMPLATE.ru.md. Copy the template to `<capability>/README.ru.md`; use a hyphenated folder name (`infra-backup`).
- Fetch `origin` and create a separate git worktree and branch from the latest `origin/main`. Never share a working tree between parallel tasks.
- Read the current main branches of `mess-systems/requirements` (`catalog/`), `mess-systems/naming-standard` (`i18n/ru/`) and `mess-systems/tech-radar`. If a required repository or connection is unavailable, stop and ask Pavel to fix it.

## Write
- Keep every template section. Follow [docs/HOW-TO.md](docs/HOW-TO.md) for examples and quality.
- Write simple, impersonal Russian. Keep established English technical terms. Do not use «контур», «граница», «нащупывать».
- Use the mess.systems stack: OpenBao for secrets, Keycloak for identity, Wazuh for security audit and alerts, and the components listed in the tech radar.
- Link each implemented requirement to its catalog file and map it to a check in section 10.2. Follow the naming standard.
- Verify product facts in official documentation. Cite them with clickable Markdown links. Mark anything unverified «проверить».
- A component without a tech radar card is marked as such; prepare a separate radar change and do not publish it yourself.

## Protect public content
- Never include secrets, real hostnames, IP addresses, local paths, device or guest identifiers, real secret paths, personal data, or anything about the maintainer's employer, clients, working hours, money or personal plans.
- Use fictional names on `mess.systems` built with the naming standard. Internal input files stay outside this repository.
- The private scrub denylist lives in the private `mess-systems/work-coordination` repository. Agents without access to it must ask the editor (Grok mess.systems) for the scrub review.
- Do not describe commercial services, client deployments or training.

## Verify and hand over
- An automated verification script, `scripts/verify.py`, is planned. It will check the template, indexes, links, tech radar entries, requirements, language, sensitive content, examples and commits. Until it exists, check these manually and use the checklist in [docs/HOW-TO.md](docs/HOW-TO.md#definition-of-done). Fix failures.
- Add the blueprint to README.md, README.ru.md and README.zh-CN.md.
- Commit only locally: author `mess.systems <340295169+PavelMessSystems@users.noreply.github.com>`, with `git commit -s`. Never force-push.
- Show Pavel the diff, verification results and the list of scrub findings.
- Do not push, open issues or pull requests, merge, or publish anything until Pavel explicitly approves that exact content. Approval of an earlier version does not cover later changes. Public issues and pull requests are written in English.
