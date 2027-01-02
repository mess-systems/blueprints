**English** | [Русский](README.ru.md) | [简体中文](README.zh-CN.md)

# mess.systems blueprints

Reference architectures of **mess.systems**, one per company capability.

A blueprint is a ready solution for one capability. It answers four questions:

1. **What is it built from.** Components taken from the [tech radar](https://github.com/mess-systems/tech-radar), each with a link to its radar card and ring.
2. **What are the parts called.** Names, labels and tags derived from the [naming standard](https://github.com/mess-systems/naming-standard).
3. **How is it configured.** Configuration examples. They are skeletons that show the shape of a setting, not a copy of a running system.
4. **Why this way.** The rationale for each choice and the options that were rejected.

## Blueprints

| Folder | Capability | Status |
|---|---|---|
| [endpoint/](endpoint/) | Employee device: laptops and desktops, resident agents, standard applications | Draft, evolving |
| [obs-mcp-readonly/](obs-mcp-readonly/) | Read-only agent access to Kubernetes, metrics and logs over MCP | Draft, evolving |
| [net-mesh/](net-mesh/) | Private mesh network: coordinator, groups and policies, enrolment, split DNS, publishing products | Draft, evolving |
| [data-sql-access/](data-sql-access/) | People's access to PostgreSQL: login through the identity provider, temporary users from the secrets store, mesh policies, TLS, three-log audit | Draft, evolving |
| [semantic-layer-cube/](semantic-layer-cube/README.ru.md) | Semantic data layer on Cube: measures, dimensions and joins defined once in code and kept in git, SQL API over the PostgreSQL protocol, REST and GraphQL APIs, access policies by security context, pre-aggregations in Cube Store | Draft, evolving |
| [data-platform-stages/](data-platform-stages/README.ru.md) | Data platform by stages: simple, medium and target technology sets, and the conditions for moving between them | Draft, evolving |
| [adlc-agent-evals/](adlc-agent-evals/README.ru.md) | Observing and checking AI agents in Kubernetes without a separate platform at the start: traces in Tempo, tokens and cost from the LLM gateway, check cases against the live cluster, a regression gate in CI | Draft, evolving |
| [sdlc-ci-runners/](sdlc-ci-runners/README.ru.md) | Self-hosted GitHub Actions runners in Kubernetes: ARC runner scale sets, rootless BuildKit with registry cache, no privileged docker, a separate pool for pull requests | Draft, evolving |
| [device-workstation-stages/](device-workstation-stages/README.ru.md) | Employee workstation as code: OS standard by stage (Ubuntu LTS now, Omarchy as a candidate), developer environments outside the OS (Nix, Dev Containers), rebuild instead of full-disk backup, kernel and memory safeguards, recovery drills | Draft, evolving |
| [patch-management/](patch-management/README.ru.md) | Keeping software current on an open stack: timelines from public exposure and known exploitation instead of one CVSS scale, SBOM as inventory, scanning in CI, artifact signing, promotion through environments with rollback | Draft, evolving |
| [ai-enablement/](ai-enablement/README.ru.md) | Access to models, MCP tools and agents for every employee and every automated agent through one gateway: provider keys stay on servers, model-written code runs in isolated zones, cost and quality are measured, three jurisdictions | Draft, evolving |
| [iam-access-management/](iam-access-management/README.ru.md) | Access management: access classes, roles and review, joiner-mover-leaver, MFA, temporary and emergency access, workload identities and secrets, external users and contractors; reference with international standards mapping | Draft, evolving |
| [generative-ui/](generative-ui/) | Generative UI on a self-hosted open source stack: three levels of expressiveness (tool call to a component, declarative screens, third-party apps over MCP Apps), AG-UI transport, reliability loop, measured token length of formats | Draft, evolving |
| [adlc-app-pipeline/](adlc-app-pipeline/) | Pipeline for producing applications with coding agents: requirement, OpenSpec change, acceptance scenarios, agent prompt, scrub, pull request, acceptance, retrospective; three layers (Copier skeleton, reusable workflow, checks package) updated by Renovate; a rule that promotes every lesson to the strongest safeguard | Draft, evolving |
| [iam-crypto/](iam-crypto/README.ru.md) | Encryption and key management: OpenBao as the single source of secrets, keys and certificates; encryption map by layer (TLS, application data, databases, object storage, backups, disks, Kubernetes), artifact signing, audit | Draft, evolving |
| [infra-backup/](infra-backup/README.ru.md) | Backup and recovery of servers and databases: RTO and RPO classes, Proxmox VE backups to NAS, an encrypted offsite copy in Cloudflare R2, restore and drills | Draft, evolving |
| [b2c-ai-platform/](b2c-ai-platform/README.ru.md) | External users' access to shared language models through one account: sign-in, token and cost accounting, quotas, plan entitlements, billing and abuse protection | Draft, outline |

Planned next: AI gateway, identity.

## How the three repositories fit together

| Repository | Answers |
|---|---|
| [naming-standard](https://github.com/mess-systems/naming-standard) | How things are named |
| [tech-radar](https://github.com/mess-systems/tech-radar) | Which technologies are used and how firmly |
| blueprints (this one) | How the technologies combine into a working capability |

Each radar card lists the blueprints it takes part in, so the link works in both directions.

## Folder layout

```
<capability>/
  README.md        description, components, naming, rationale, open questions
  examples/        configuration skeletons, clearly marked as examples
```

The folder name is the capability, never a product (`endpoint`, not the name of an MDM tool), following the leftmost-is-capability rule of the [naming standard](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md).

## What a blueprint never contains

Hostnames, IP addresses, real configuration, secret paths, access groups, device inventory or agent versions. Examples use names under the `mess.systems` domain, such as `gateway.ai.corp.svc.mess.systems`.

## Changing a blueprint

A change is a pull request with a short rationale. A new component must first have a radar card.

A new blueprint starts from the template [TEMPLATE.ru.md](TEMPLATE.ru.md) (Russian for now): fourteen sections, stages with transition conditions are required, and a section that does not apply keeps its heading with the reason. The template applies to new blueprints; existing ones are not rewritten.

## License

Text licensed under [Creative Commons Attribution 4.0 International (CC BY 4.0)](LICENSE). Attribution: "mess.systems blueprints (https://github.com/mess-systems/blueprints), CC BY 4.0".
