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
| [data-platform-stages/](data-platform-stages/README.ru.md) | Data platform by stages: simple, medium and target technology sets, and the conditions for moving between them | Draft, evolving |
| [adlc-agent-evals/](adlc-agent-evals/README.ru.md) | Observing and checking AI agents in Kubernetes without a separate platform at the start: traces in Tempo, tokens and cost from the LLM gateway, check cases against the live cluster, a regression gate in CI | Draft, evolving |
| [sdlc-ci-runners/](sdlc-ci-runners/README.ru.md) | Self-hosted GitHub Actions runners in Kubernetes: ARC runner scale sets, rootless BuildKit with registry cache, no privileged docker, a separate pool for pull requests | Draft, evolving |
| [device-workstation-stages/](device-workstation-stages/README.ru.md) | Employee workstation as code: OS standard by stage (Ubuntu LTS now, Omarchy as a candidate), developer environments outside the OS (Nix, Dev Containers), rebuild instead of full-disk backup, kernel and memory safeguards, recovery drills | Draft, evolving |
| [generative-ui/](generative-ui/) | Generative UI on a self-hosted open source stack: three levels of expressiveness (tool call to a component, declarative screens, third-party apps over MCP Apps), AG-UI transport, reliability loop, measured token length of formats | Draft, evolving |
| [adlc-app-pipeline/](adlc-app-pipeline/) | Pipeline for producing applications with coding agents: requirement, OpenSpec change, acceptance scenarios, agent prompt, scrub, pull request, acceptance, retrospective; three layers (Copier skeleton, reusable workflow, checks package) updated by Renovate; a rule that promotes every lesson to the strongest safeguard | Draft, evolving |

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
