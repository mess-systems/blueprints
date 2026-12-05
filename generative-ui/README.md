**English** | [Русский](README.ru.md) | [简体中文](README.zh-CN.md)

# Blueprint: generative-ui

Generative UI on a self-hosted, open source stack: agents and bots answer with forms, tables, charts and confirmations, and the interface is built from the company's own component catalog. The document answers these questions: which layers are needed, which of the three levels of expressiveness fits which task, what carries the events, how to build the reliability loop, what to observe and what to check before a format is chosen. This blueprint fixes the scope, the composition by stage, the request path, names, credentials, permissions, network, encryption, audit, deployment, known issues, alternatives and open questions.

**Status:** draft blueprint. Created 2026-12-05. The normative text is this English one; [README.ru.md](README.ru.md) and [README.zh-CN.md](README.zh-CN.md) are translations. The company mess.systems is fictional, this is a model composition, not an implementation report. Names below are examples under the `mess.systems` domain and do not belong to a running system. Versions and dates were taken from the npm registry and the GitHub API on 2026-12-05 and should be rechecked before adoption. Rings of the new technologies are **proposed** and wait for approval. The only measurements in this document are token lengths of finished texts, see [10.3](#103-measurements-and-drills) and the article ["How many tokens a UI DSL really saves"](https://mess.systems/blog/generative-ui-dsl-tokens/). Nothing is measured on models.

**Capability codes.** There is no capability code for generative UI in the [naming standard](https://github.com/mess-systems/naming-standard/blob/main/01-naming-conventions.md#43-capability-codes-unique-across-all-domains) yet. The folder name `generative-ui` follows the leftmost-is-capability rule; the code and its domain are an open question ([14](#14-open-questions)). Neighbouring codes already exist: the model gateway is `gateway` and LLM traces are `llm-traces`, both in the domain `ai`.

**Plane.** Preliminary decision: `corp`, the default plane of the domain `ai`. No separate plane is introduced.

**Related blueprints.** One access path to models through a gateway: [`ai-enablement`](https://github.com/mess-systems/blueprints/tree/main/ai-enablement). Read-only agent access to tools and data over MCP, authentication of people and agents: [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly). Traces and checks for agents: [`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md). Network: [`net-mesh`](https://github.com/mess-systems/blueprints/tree/main/net-mesh).

## 1. Scope

| In scope | Out of scope |
|---|---|
| The component catalog taken from the design system and what is generated from it | Visual design itself and the design system process: outside the set |
| Three levels of expressiveness: tool call to a ready component, declarative screens, third-party and heavy apps | Choice of models and their hosting: see [`ai-enablement`](https://github.com/mess-systems/blueprints/tree/main/ai-enablement) |
| Transport between the agent and the browser | Authentication of people and agents: see [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly) |
| Reliability loop for generated screens | Red teaming of prompts: outside the set |
| Observability of generation and rendering | Storage and retention of traces: see [`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md) |
| Risks and the experiment before choosing a format | Vendor cloud services (listed as rejected, [12](#12-alternatives-considered)) |

## 2. Composition

Technologies that already have radar cards:

| Part | Role | Product | Radar |
|---|---|---|---|
| Protocol | Tools and data for the agent | Model Context Protocol | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/mcp.md) |
| Model gateway | One OpenAI-compatible entry to models | agentgateway | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/agentgateway.md) |
| Local inference | Small local models | llama.cpp | [Assess](https://github.com/mess-systems/tech-radar/blob/main/technologies/llama-cpp.md) |
| Agent orchestration | The agent loop | LangGraph or an own loop | [LangGraph: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/langgraph.md) |
| Traces | Spans and the LLM log | OpenTelemetry, Langfuse | [OpenTelemetry: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentelemetry.md), [Langfuse: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/langfuse.md) |
| Metrics | Counters of the reliability loop | Prometheus | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/prometheus.md) |
| Evaluation | Reference prompts across models | promptfoo, DeepEval | [promptfoo: Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/promptfoo.md), [DeepEval: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/deepeval.md) |

New technologies. **The rings are proposed, not approved, and no radar cards exist yet.** The rule "the card comes before the composition" is not met in this version: the cards will follow the approval of the rings. Each row is a new row for the radar:

| Technology | Role in the blueprint | Proposed ring | Why |
|---|---|---|---|
| AG-UI (protocol) | Transport between agent and browser | Trial (proposed) | MIT, version 1.0, events over SSE, supported by LangGraph, CopilotKit, OpenUI and A2UI; does not impose a UI format |
| A2UI v1.0 | Declarative format, level 2 | Trial (proposed) | Specification marked "current", Apache-2.0, renderers for React, Lit, Angular, Flutter, SwiftUI and Compose, strict "UI as data" schema; SDK still 0.x |
| AI SDK (UI: tool parts and OpenTelemetry) | Level 1, tool call to a component | Trial (proposed) | Apache-2.0, the simplest tool-to-component path, OpenTelemetry built in |
| OpenUI (core: lang-core, react-lang, react-ui) | Declarative format, level 2 | Assess (proposed) | Compact DSL and runtime, MIT; young, one vendor, cloud parts excluded; needs an experiment on a local model |
| CopilotKit (SDK, not Intelligence) | Frontend stack on AG-UI | Assess (proposed) | MIT; the Intelligence layer is commercial |
| assistant-ui | Ready chat for React | Assess (proposed) | MIT, own Generative UI vocabulary and A2UI support; a commercial Assistant Cloud exists next to it |
| json-render (Vercel Labs) | Declarative format, alternative | Assess (proposed) | Apache-2.0, widest set of renderers; 0.x, Labs product, verbose patch format |
| MCP Apps (and the `@mcp-ui/client` client) | Level 3, third-party and heavy apps | Assess (proposed) | Stable specification; the UI is written in advance by the server author; needs a host client, iframe and CSP work, and a check that the MCP gateway passes `_meta.ui` and `ui://` |
| A2UI Express (DSL, proposal) | Compact A2UI | Assess (proposed) | A proposal enabled by an environment variable: watch, do not adopt |
| OpenAI Apps SDK (`window.openai`) | Reference only | Hold (proposed) | Proprietary hosting in ChatGPT; the portable part is MCP Apps |
| AI SDK RSC (`streamUI`, `@ai-sdk/rsc`) | None | Hold (proposed) | Documented as experimental; the UI package is recommended for production |
| Thesys cloud: OpenUI Gateway, Autofix, Reliability Monitoring, `observability-cloud`, C1 | None | Hold (proposed) | Cloud only; the self-hosted rule excludes them |

Facts on 2026-12-05 (from the npm registry and the GitHub API):

| Project | License | Latest version (release date) | Note |
|---|---|---|---|
| OpenUI | MIT | `@openuidev/react-lang` 1.2.1 (2026-12-04), `react-ui` 0.20.3 (2026-12-03), `a2ui` 0.5.0 (2026-10-12, experimental) | Repository created 2024-12-02; packages released every few days |
| CopilotKit | MIT (repository) | `@copilotkit/react-core` 1.91.0 (2026-12-01) | Intelligence is a separate commercial product |
| AG-UI | MIT | `@ag-ui/core` 1.0.5 (2026-11-17) | Many integrations |
| A2UI | Apache-2.0 | protocol v1.0 "current"; `@a2ui/web_core` and renderers 0.17.0 (2026-12-01); Python `a2ui-agent-sdk` 0.13.0 | Moved from `google/A2UI` to `a2ui-project/a2ui`; SDK 0.x with protocol 1.0 |
| AI SDK (Vercel) | Apache-2.0 | `ai` 7.1.1, `@ai-sdk/otel` 1.0.191 (2026-12-04) | Daily releases |
| assistant-ui | MIT | `@assistant-ui/react` 0.15.38 (2026-11-22), `@assistant-ui/generative-ui` 0.0.13 (2026-11-24) | Optional commercial Assistant Cloud |
| json-render | Apache-2.0 | `@json-render/core` 0.23.2 (2026-11-19) | Labs product, 0.x |
| MCP Apps (`ext-apps`) | MIT to Apache-2.0 transition stated in LICENSE; MIT on npm | specification "Stable (2026-01-26)"; npm 2.0.4 (2026-10-27) against GitHub release v2.1.0 (2026-11-10): a mismatch, to check | The repository has no maintained host, only the `basic-host` example |
| MCP-UI | Apache-2.0 | `@mcp-ui/client` 7.1.1 (2026-05-09) | No releases since May 2026; implements MCP Apps |

### 2.1 Goal and tasks by part

| Part | Goal | Tasks | Done when |
|---|---|---|---|
| Component catalog | One source of truth for what the model may show | Describe components with Zod schemas; map Figma components to code through Code Connect; export Figma variables to CSS tokens; generate the prompt, the validator and the renderer from the catalog | A catalog of about 20 components exists (card, table, chart, form, list, tabs, confirmation), and the prompt, the validator and the renderer are generated from it |
| Transport | Change the UI format and the client independently | Carry the UI payload as a variant of a custom event or a tool result over AG-UI and SSE | Level 1 and level 2 payloads reach the browser over one channel |
| Level 1 | The simplest and safest widgets | Register 5 to 15 components with typed arguments | The model calls a component with correct arguments |
| Level 2 | Arbitrary screens from the catalog | Choose a format (OpenUI Lang or A2UI) by experiment; hide it behind the interface "parser, tree, renderer" | At least 95% valid answers with one repair on the target local model, and no calls to the vendor cloud |
| Level 3 | Third-party and heavy apps | Connect MCP servers with UI resources; show them in an iframe on another origin with a CSP | The application rendered, a tool call from the application succeeded and is visible in traces, the CSP is honored |
| Reliability loop | The user always sees a screen | Parsing, validation against the catalog, one repair, a fallback view | Counters of valid answers, repairs and empty screens are collected, an empty screen is never shown |
| Observability | See generation and rendering | `gen_ai.*` spans on the gateway and the agent, export to Langfuse, loop metrics to Prometheus; switch SDK telemetry off | Traces are visible in Langfuse, SDK telemetry is off, no outgoing traffic to a vendor cloud is found |
| Evaluation | Choose a format by data | 30 to 50 reference prompts, several models, several runs | Metrics are computed: structural validity, tokens, time to first token and to the full screen, share of fallback views |

### 2.2 Composition by stage

The stages are proposed. The simple stage fits the work of one or two people.

| Role | Simple | Medium | Target |
|---|---|---|---|
| Transport | AG-UI over SSE | Same | Same |
| Screens | Level 1: 5 to 15 widgets through a tool call | Level 2: a declarative format over the catalog | Level 2 plus level 3 |
| Catalog | Catalog from the design system, prompt from the catalog | Validator and renderer from the catalog | Same |
| Reliability loop | Fallback view instead of an empty screen | Parsing, validation, one repair, counters | Same |
| Third-party apps | None | None | MCP Apps in the sandbox, after the gateway check |
| Observability | OpenTelemetry on the gateway and the agent | Loop metrics in Prometheus | Same |
| Evaluation | Manual check of the widgets | Reference prompts across several models | Same with regular runs |

**When to move to the medium stage.** Screens are needed that do not fit 5 to 15 widgets of a fixed shape: dashboards, forms, reports on request. The experiment on a local model gave at least 95% valid answers with one repair for at least one format.

**When to move to the target stage.** Third-party or heavy applications are needed (maps, 3D, PDF, editors), and the MCP gateway check from [14](#14-open-questions) has passed: `_meta.ui` and `ui://` resources get through, and calls from the iframe pass the same policies.

### 2.3 Verdict and the selection rule

There is no single winner, because the projects solve four different tasks:

1. How the agent and the application exchange events: **AG-UI**.
2. In which format the model describes an interface: **A2UI**, **OpenUI Lang**, **json-render**, the assistant-ui specification.
3. How to show finished applications from third-party servers: **MCP Apps**.
4. What draws it in the browser: CopilotKit, assistant-ui, AI SDK UI, the OpenUI runtimes.

These projects fit together. Comparing "OpenUI against CopilotKit" directly mixes layers.

Decisions of this blueprint:

1. **Transport is AG-UI.** It does not tie the stack to a UI format and carries any of the formats below.
2. **First widgets: the tool call to your own component.** AI SDK UI, CopilotKit `useComponent` or assistant-ui Tool UI. The model picks from components written in advance and fills typed fields. Few tokens, the smallest attack surface, and a call with arguments is the easiest thing for a local model to produce.
3. **Flexible screens (dashboards, forms, reports): a declarative format over the catalog.** Real candidates are OpenUI Lang and A2UI v1.0. json-render has the widest set of renderers, but it is an experimental Vercel Labs product with 0.x versions and a verbose patch stream.
4. **Third-party and heavy apps: only MCP Apps.** The author of the MCP server writes the HTML and JavaScript in advance. The tool points to that UI through `_meta.ui.resourceUri`, a `ui://` resource. The host renders it in a sandboxed iframe with a CSP. The app and the host talk over `postMessage` in an MCP dialect. This level is for third-party applications and for heavy ones: maps, 3D, PDF, editors. Own flexible screens stay on a declarative format over the catalog (level 2). Proposed ring: Assess.
5. **OpenUI: take only the core** (`lang-core`, `react-lang`, `react-ui`). The project is strong and lively but young and owned by a commercial company, and its cloud parts do not fit a self-hosted rule. Proposed ring: Assess, with a short experiment on a local model.

About the claim "up to 67% fewer tokens than JSON": it depends on the baseline. Against pretty-printed JSON the saving is about 50%, against the JSON Patch stream of json-render about 53%, and against the same component tree in minified JSON about 12.5%. The 67.1% figure is one scenario against json-render. A2UI has its own compact proposal, A2UI Express, which is 44-47% shorter than minified A2UI JSON. A compact line DSL is a general technique. Details are in the [article](https://mess.systems/blog/generative-ui-dsl-tokens/).

About "open standard": OpenUI Lang is the format of one project (MIT, one vendor). Protocol status belongs to A2UI (versioned specification, several renderers, support in AG-UI and CopilotKit) and to MCP Apps (an MCP extension).

### 2.4 Level 2: what to compare

| | OpenUI Lang | A2UI v1.0 | json-render |
|---|---|---|---|
| How the model describes UI | Line DSL `id = Component(positional arguments)`; the prompt is generated from the Zod catalog | Flat list of components by `id` plus a separate data model; JSON by schema; Express is a compact proposal | JSON specification (`root` plus `elements`) or RFC 6902 patches; also YAML |
| Streaming | Progressive parser and render | JSONL stream of messages | SpecStream |
| Security model | No HTML or JS in the language; the renderer draws only registered components. `Query` and `Mutation` call tools without asking the user, and a browser can call any data tool with any arguments, so authorization lives in every tool | Strictest of the declarative ones: schema check, the catalog sets the trust boundary, no executable code | Catalog restricts components and actions |
| Frameworks | React, Vue 3, Svelte 5, Angular, email | React, Angular, Lit, Flutter, SwiftUI, Jetpack Compose | React, Vue, Svelte, Solid, React Native, PDF, email and others |
| Vendor risk | Medium: MIT and the A2UI profile reduce lock-in, the format belongs to Thesys | Low to medium: Apache-2.0, a dedicated organization, SDK 0.x | Medium: Labs product, 0.x |

Token lengths of the same screens in different formats are measured in the [article](https://mess.systems/blog/generative-ui-dsl-tokens/). Short version: a compact line DSL is shorter than JSON by a margin that depends on the baseline (about 12.5% against minified JSON), and A2UI Express reaches the same order as OpenUI Lang. Token length is therefore a weak reason to choose between OpenUI Lang and A2UI. A stat card with a title, a value and a trend takes 31 tokens as a tool call with fixed arguments, 48 as A2UI Express, 51 as OpenUI Lang, 103 as A2UI JSON v1.0 and 120 as a json-render JSON specification (encoding `o200k_base`; an illustration only). The format is decided by the reliability of the structure on the target local model, and that reliability is not measured yet.

## 3. Request path

```mermaid
flowchart LR
  subgraph DS["Design system"]
    F["Figma: components and variables"]
    T["Style tokens: CSS variables"]
    C["Component catalog: Zod schemas and descriptions"]
    F -->|"Code Connect, variable export"| T
    F -->|"component mapping"| C
  end
  subgraph APP["Application (browser)"]
    CH["Chat and surfaces"]
    RN["Catalog renderer"]
    V1["Output validator and fallback view"]
    SB["MCP Apps sandbox: iframe and CSP"]
    CH --> V1 --> RN
    CH --> SB
  end
  subgraph SRV["Server"]
    AG["Agent: orchestration"]
    PG["Prompt generator from the catalog"]
    AU["Permission check in every tool"]
    TL["Tools: MCP, read only by default"]
    AG --> PG
    AG --> AU --> TL
  end
  GW["Model gateway: OpenAI-compatible API"]
  LM["Local model: llama.cpp"]
  OB["Observability: OpenTelemetry to Langfuse, metrics"]
  C --> RN
  C --> PG
  T --> RN
  CH <-->|"AG-UI (SSE)"| AG
  AG --> GW --> LM
  AG -.-> OB
  V1 -.-> OB
  GW -.-> OB
```

1. **The user's question.** The user writes in the chat; the chat and the agent exchange AG-UI events over SSE.
2. **Prompt from the catalog.** The agent takes the system prompt generated from the component catalog and sends the request through the model gateway to the local model.
3. **The model's answer.** At level 1 it is a tool call with typed arguments, at level 2 text in a declarative format.
4. **Validation.** The validator checks the answer against the catalog: unknown components, required fields, dangling references, truncated output. On error there is one repair attempt with the error text, then a fallback view (a table or text).
5. **Rendering.** The renderer draws only catalog components, in the style tokens of the design system.
6. **Actions.** UI events go to the agent or the backend as typed actions; tools check permissions themselves and are read only by default.
7. **Level 3.** The tool description carries `_meta.ui.resourceUri`; the host reads the `ui://` resource and shows it in an iframe on another origin.

### 3.1 How the standards relate

In the words of the AG-UI documentation: A2UI, MCP Apps and Open-JSON-UI are generative UI **specifications** (what the agent wants to show), and AG-UI is the **runtime protocol** (how that and everything else travels between the agent and the application). MCP gives the agent tools, A2A connects agents, AG-UI connects the agent with the user.

- **AG-UI** is the pipe. It carries text, tool calls, state and custom events. A2UI, OpenUI Lang and MCP Apps all travel through it.
- **A2UI** is "UI as data": messages `createSurface`, `updateComponents`, `updateDataModel`, `deleteSurface` and a catalog of allowed components. The specification does not define transport.
- **OpenUI Lang** is a line-oriented DSL generated by the model, with a runtime and a streaming parser. The package `@openuidev/a2ui` (an experimental profile) puts its operators inside A2UI v1.0 envelopes, and `@openuidev/langchain` sends OpenUI over AG-UI.
- **MCP Apps** is a ready HTML application written in advance by the author of the MCP server. The tool declares it through `_meta.ui.resourceUri` (a `ui://` resource). The host shows it in a sandboxed iframe. The app talks to the host over `postMessage` in an MCP dialect. In OpenUI Lang and A2UI the model assembles the screen from the catalog.

### 3.2 Level 3 in detail: MCP Apps

The specification has the status "Stable (2026-01-26)". The interface is written in advance by the author of the MCP server as HTML and JavaScript, often bundled in one resource. The tool points to it through `_meta.ui.resourceUri`, which names a `ui://` resource. The host can preload that resource before the tool is called, then reads it (`resources/read`, type `text/html;profile=mcp-app`).

Web hosts typically render the page in a sandboxed iframe. The resource may declare `_meta.ui.csp` (which external origins the app may load) and `_meta.ui.permissions` (additional capabilities, for example microphone or camera). If the host itself is a web page, a sandbox proxy sits between the host and the view, and they run on different origins. Communication uses JSON-RPC over `postMessage` and forms its own dialect of MCP: some methods are shared with the core protocol (`tools/call`), some are similar (`ui/initialize`), most are new and start with `ui/`. The application can request tool calls through the host, and the host can push fresh results into the application. The host may block messages or ask for consent.

OpenUI Lang and A2UI work differently: the model assembles a screen from the catalog. The rule in this blueprint: own flexible screens go through a declarative format (level 2); third-party and heavy applications (maps, 3D, PDF, editors) go through MCP Apps in the sandbox. Proposed ring: Assess.

The cost is higher than for the catalog: every tool brings its own HTML application. The repository has no maintained host, only the `basic-host` example, and `mcp-ui` has had no releases since May 2026.

### 3.3 Layers and decisions

1. **The component catalog is the single source of truth.** One catalog described with Zod says what the model may show. The system prompt, the validator and the renderer are all generated from it. The catalog comes from the design system: Figma components are mapped to code through Code Connect, Figma variables are exported to CSS tokens. A generated screen then looks like the rest of the application, and a designer changes the look without editing prompts.
2. **Three levels of expressiveness: choose the minimal sufficient one.**
   - Level 1, tool call to a component (AI SDK UI, CopilotKit `useComponent`, assistant-ui Tool UI): 5 to 15 widgets with a fixed shape.
   - Level 2, a declarative format over the catalog (OpenUI Lang or A2UI, chosen after the experiment): arbitrary screens. The format hides behind the interface "parser, tree, renderer", so it can be replaced without rewriting the application.
   - Level 3, a ready application: MCP Apps, always in an isolated iframe on another origin, with a CSP built from `_meta.ui.csp`. For third-party applications and for heavy ones (maps, 3D, PDF, editors). Own flexible screens use level 2.
3. **Transport is AG-UI over SSE.** The UI payload is a variant of a custom event or a tool result. The format and the client can then change independently.
4. **Reliability loop (built in-house, no cloud needed).** Parsing, then validation against the catalog, then one repair attempt, then a fallback view instead of an empty screen. Counters: share of structurally valid answers, number of repairs, empty screens.
5. **Actions and data.** UI events go to the agent or straight to the backend as typed actions. Tools are read only by default; changes go through explicit human confirmation. Permissions are checked inside the tool itself: a browser can call a tool with any arguments, so a check in the UI guarantees nothing. Results of data queries do not return to the model unless the answer needs them.
6. **Observability.** OpenTelemetry spans on the gateway and the agent (attributes `gen_ai.*`), exported to Langfuse; metrics of the reliability loop go to Prometheus. Telemetry that an SDK turns on by default (for example the install telemetry of OpenUI) is switched off and checked.
7. **Evaluation.** A set of 30 to 50 reference prompts, several models, several runs. Tools already on the radar fit: promptfoo and DeepEval.
8. **Security.** The model writes no HTML or JavaScript in our origin. What the catalog cannot express goes through MCP Apps in a sandbox. Links and images from the model use allowed domains only; user input in forms is validated on the server.

## 4. Names

Not applicable: generative UI has no capability code, and names of services, labels and secrets cannot be derived without one. Neighbouring objects are named by their own codes: the model gateway `gateway`, LLM traces `llm-traces`. The code and the domain will be proposed as a separate change of the naming standard ([14](#14-open-questions)).

## 5. Authentication and credentials

### 5.1 Requirements

1. Permissions are checked inside every tool, because a browser can call any tool with any arguments.
2. Tool calls from the iframe of MCP Apps pass the same policies and authentication as all other calls (checked in [10.2](#102-check-matrix)).
3. Tools are read only by default; changes need explicit confirmation by a person.
4. SDK install telemetry is off and no vendor cloud services are connected.

### 5.2 People and agents

Not applicable: this blueprint introduces no authentication of its own. Login of people, agent clients and delegation are described in [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly).

### 5.3 What is not placed on the device or in configuration

Not applicable: this blueprint introduces no credentials of its own. The rules for tokens and keys are the same as in [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly).

## 6. Permissions

| Layer | Answers the question | Where | Example |
|---|---|---|---|
| Catalog | What the model may show | Zod schemas, validator | An unknown component is rejected |
| Tool | What can be called and with which arguments | The tool itself on the server | A browser calls a tool with foreign arguments, the tool refuses |
| Person | Whether data may be changed | Explicit confirmation | A change runs only after confirmation |
| MCP Apps sandbox | What a third-party application can reach | Host: isolated iframe, `_meta.ui.csp`, `_meta.ui.permissions` | The host restricts which tools the app may call, or disables `sendOpenLink` |

## 7. Network

The network itself is described in [`net-mesh`](https://github.com/mess-systems/blueprints/tree/main/net-mesh). Here are only the requirements for the flows of this blueprint:

- the browser talks to the agent over AG-UI on SSE;
- the agent reaches models through the model gateway and tools over MCP;
- an MCP Apps application runs on another origin and loads external resources only from the domains in `_meta.ui.csp`;
- links and images from the model come from allowed domains only;
- there are no requests to a vendor cloud: this is checked in the experiment ([10.2](#102-check-matrix)).

## 8. TLS and encryption

Not applicable: this blueprint adds no encryption requirements of its own.

## 9. Audit

| Log | What is visible | Where it is kept |
|---|---|---|
| `gen_ai.*` spans | Model calls on the gateway and in the agent | Langfuse |
| Reliability loop metrics | Share of valid answers, repairs, empty screens, fallback views | Prometheus |
| MCP Apps audit log | Sandbox events, blocks and consent requests on the host side | MCP Apps host |

In OpenUI the install telemetry of `lang-core` is on by default (random install id, Node and OS versions, CI or Docker flag; the vendor says prompts, code, names and credentials are not sent). In a closed network switch it off with `OPENUI_TELEMETRY_DISABLED=1` or `DO_NOT_TRACK=1`; runtime telemetry is off by default. AI SDK has OpenTelemetry out of the box (`@ai-sdk/otel`); recording of inputs and outputs can be switched off. OpenUI has no OpenTelemetry out of the box, but it has a dependency-free event bus `@openuidev/observability`, from which parse and render errors can be forwarded to OpenTelemetry. Its cloud monitoring is not used. OpenTelemetry or Langfuse support in CopilotKit, assistant-ui and the A2UI SDK was not found in the README files and documentation that were read: to check.

## 10. Deployment

The architecture is described as code: the component catalog, schemas, prompt generators and gateway configuration live in a repository and go through review. Readiness looks like the rows of matrix 10.2 with the status "passed".

### 10.1 Order of changes

| # | Step | Where | Rollback |
|---|---|---|---|
| 1 | Level 1 for a few widgets, AG-UI and OpenTelemetry | Application, agent, gateway | Remove the widget registration: the agent answers with text |
| 2 | The experiment with a level 2 format on a local model | Test bench with local models | The experiment changes nothing in production |
| 3 | Choice of the format and radar cards after approval | Radar, application | Return to level 1: the format hides behind an interface, so replacing it does not require rewriting the application |
| 4 | MCP Apps for third-party and heavy applications after the gateway check | Host, gateway, MCP servers | Disconnect the MCP server with UI resources in the host |

### 10.2 Check matrix

The checks are proposed, none has been run yet.

| Source | Target | Action | Expected | Evidence |
|---|---|---|---|---|
| Browser | Tool | Call a tool with foreign arguments | The tool refuses | Not run yet |
| Agent | Validator | Submit an invalid screen | One repair, then a fallback view, not an empty screen | Not run yet |
| Local model | Level 2 format | Run 30 to 40 reference prompts, 3 runs each | At least 95% valid with one repair | Not run yet |
| Application | Vendor cloud | Switch OpenTelemetry on, SDK telemetry off, watch outgoing traffic | No requests to a vendor cloud | Not run yet |
| Host | MCP Apps application behind the gateway | Open an example from `ext-apps` (`qr-server` or `pdf-server`) in `basic-host`, in `@mcp-ui/client` and in an external host that supports MCP Apps | The application rendered, a call from the application succeeded and is visible in traces, the CSP is honored | Not run yet |
| Gateway | `_meta.ui` and `ui://` | Pass `tools/list`, `resources/read`, `_meta.ui.csp`, `_meta.ui.permissions`; filter and rename a tool | The link to `ui://` stays intact | Not run yet |
| Model | Renderer | Return a link to a domain outside the list | The link is not shown | Not run yet |

### 10.3 Measurements and drills

The measurement of the length of UI description formats in tokens was done on 2026-12-05: the script, the samples and the output are in [measurements/](measurements/), the analysis is in the [article](https://mess.systems/blog/generative-ui-dsl-tokens/). The line DSL OpenUI Lang is shorter than minified JSON of the same tree by 12.5% (`o200k_base`) and 10.5% (Qwen2.5 tokenizer); A2UI Express is shorter than minified A2UI JSON by 46.5% and 43.9%. Reliability of generation on models is not measured, the experiment from [10.2](#102-check-matrix) has not been run.

## 11. Known issues

**Young projects, frequent releases.** OpenUI, the A2UI SDK, json-render and assistant-ui generative-ui are 0.x or a recent 1.x, and breaking changes are possible. Measure: pin versions, hide the format behind an interface, read changelogs.

**One vendor per project.** Thesys (OpenUI), CopilotKit (AG-UI), Vercel (AI SDK, json-render), Google (A2UI). Measure: take open cores, skip cloud layers; MIT and Apache-2.0 allow a fork.

**Cloud dependencies by default.** Gateway, Autofix, Reliability Monitoring, Intelligence, Assistant Cloud and the OpenUI install telemetry. Measure: do not connect, switch telemetry off, check outgoing traffic in the experiment.

**Actions without confirmation.** `Query` and `Mutation` in OpenUI call tools by themselves, and a browser can call any data tool with any arguments. Measure: read only by default, permission checks in tools, confirmation of changes.

**Prompt injection through data.** Tool data can carry instructions that shape the generated UI. Measure: catalog and schema checks, only allowed external links, confirmation of dangerous actions.

**Arbitrary HTML (MCP Apps, the open mode of CopilotKit).** XSS, data leaks, outgoing requests. Measure: another origin, `sandbox`, CSP from `_meta.ui.csp`, audit log.

**Vendor benchmarks.** Token and reliability tables are written by the OpenUI developers; we found no independent reproduction. Measure: own measurement ([10.3](#103-measurements-and-drills)), do not take on trust.

**Small models.** The structure can break: dangling references, empty answers. Measure: repair loop and fallback view; choose the format by the experiment. Not solved, needs research: reliability on the target local model is not measured.

**Disagreeing sources.** `ext-apps`: npm 2.0.4 against GitHub release v2.1.0; license MIT to Apache-2.0. Measure: read current files before adoption.

**Moved repositories.** `google/A2UI` to `a2ui-project/a2ui`, `idosal/mcp-ui` to `MCP-UI-Org/mcp-ui`. Measure: link to the new addresses.

## 12. Alternatives considered

| Option | Radar | Why not now |
|---|---|---|
| OpenAI Apps SDK extensions (`window.openai`) | Hold (proposed) | Work only in ChatGPT. The portable part is MCP Apps; the rest is a hosted proprietary platform. Kept as a reference |
| AI SDK RSC (`streamUI`) | Hold (proposed) | Documented as experimental; the documentation recommends the UI package for production |
| OpenUI cloud: Gateway, Autofix, Reliability Monitoring, `observability-cloud`, C1 | Hold (proposed) | Cloud only; the self-hosted and open source rule excludes them |
| CopilotKit Intelligence, assistant-ui Assistant Cloud | None | Commercial layers next to open SDKs |
| CopilotKit A2UI "Dynamic Schema" mode | Assess (proposed, CopilotKit) | A second LLM generates the schema: an extra call and extra tokens |
| json-render as the main format | Assess (proposed) | 0.x, Labs product, verbose patch stream; stays a candidate for comparison in the experiment |

**Decision.** Transport AG-UI (Trial, proposed), level 1 through a tool call (AI SDK UI, Trial, proposed), level 2 with a declarative format chosen by the experiment (OpenUI core: Assess, proposed; A2UI v1.0: Trial, proposed), level 3 through MCP Apps (Assess, proposed).

## 13. Examples

Example files are not written yet. Candidates: a catalog of about 20 components in Zod, a gateway configuration for MCP Apps after the check from [10.2](#102-check-matrix), validator rules.

The folder [measurements/](measurements/) holds a reproducible measurement of format lengths in tokens with the script, the samples and the results.

## 14. Open questions

1. Behaviour of OpenUI on local models (structural validity, empty answers): not measured.
2. Reliability of A2UI JSON and A2UI Express on local models: not measured; Express is a proposal.
3. Which part of the OpenUI "live dashboards" (`defineDashboard`) works fully locally and under which license: to check.
4. Which version of `ext-apps` is current and which license covers all parts of the code: to check in the repository files.
5. Whether MCP Apps support in specific hosts is current: not checked host by host.
6. Whether agentgateway (and other MCP gateways) pass the MCP Apps extension without changes: `_meta.ui` and `ui://` resources. Not checked; included in the experiment ([10.2](#102-check-matrix)).
7. Real load and requirements of the application platform (number of screens, forms, users): not estimated; they are inputs of the experiment.
8. Which capability code and domain generative UI should get in the naming standard.
9. Whether the token figures of the vendor can be reproduced exactly: the C1 JSON total differs (9,650 in our run against 9,948 in the vendor table); the cause is unknown.

## Sources

Checked 2026-12-05.

- OpenUI: https://github.com/thesysdev/openui (checked at commit 1d0c9f5), https://www.openui.com/docs/openui-lang/comparison, https://www.openui.com/docs/openui-lang/telemetry, https://www.openui.com/docs/production
- A2UI: https://github.com/a2ui-project/a2ui (checked at commit aaf3b14), https://a2ui.org, https://a2ui.org/specification/v1.0-a2ui/, https://github.com/a2ui-project/a2ui/tree/main/specification/proposals/express
- CopilotKit and AG-UI: https://github.com/CopilotKit/CopilotKit, https://github.com/ag-ui-protocol/ag-ui, https://docs.ag-ui.com/concepts/generative-ui-specs
- AI SDK: https://github.com/vercel/ai, https://ai-sdk.dev/docs/ai-sdk-ui/generative-user-interfaces, https://ai-sdk.dev/docs/ai-sdk-core/telemetry
- assistant-ui: https://github.com/assistant-ui/assistant-ui
- json-render: https://github.com/vercel-labs/json-render
- MCP Apps and MCP-UI: https://modelcontextprotocol.io/extensions/apps/overview, https://github.com/modelcontextprotocol/ext-apps/blob/main/specification/2026-01-26/apps.mdx, https://github.com/modelcontextprotocol/ext-apps, https://github.com/MCP-UI-Org/mcp-ui
- OpenAI Apps SDK: https://developers.openai.com/apps-sdk/mcp-apps-in-chatgpt/
