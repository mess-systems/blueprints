[English](README.md) | [Русский](README.ru.md) | **简体中文**

# 参考架构：generative-ui

在自托管的开源技术栈上实现生成式界面（generative UI）：智能体和机器人用表单、表格、图表和确认对话框作答，界面由公司自己的组件目录拼装而成。本文回答这些问题：需要哪些层，三个表达力层级分别适合什么任务，用什么传输事件，如何搭建可靠性回路，要观测什么，以及在选定格式之前要检查什么。本参考架构规定范围、分阶段组成、请求路径、命名、凭据、权限、网络、加密、审计、部署、已知问题、备选方案和未决问题。

**状态：** 参考架构草稿。创建于 2026-12-05。译文仅供参考；规范文本为[英文版](README.md)。mess.systems 公司是虚构的，这是一个模型化的组成，不是落地报告。下文名称均为 `mess.systems` 域下的示例，不属于任何运行中的系统。版本和日期取自 2026-12-05 的 npm registry 和 GitHub API，采用前应重新核对。新技术的环**仅为提议**，等待批准。本文唯一的测量是成品文本的 token 长度，见 [10.3](#103-测量与演练) 和文章[《界面 DSL 到底能省多少 token》](https://mess.systems/zh/blog/generative-ui-dsl-tokens/)。模型上的任何指标都没有测量过。

**能力代码。** [命名标准](https://github.com/mess-systems/naming-standard/blob/main/i18n/zh-CN/01-naming-conventions.md#43-能力代码在所有域中唯一)中目前没有 generative UI 的能力代码。文件夹名 `generative-ui` 遵循“最左是能力”的规则；代码和域是未决问题（[14](#14-未决问题)）。相邻代码已经存在：模型网关是 `gateway`，LLM 追踪是 `llm-traces`，都在域 `ai` 下。

**平面。** 初步决定：`corp`，即域 `ai` 的默认平面。不引入单独的平面。

**相关参考架构。** 通过网关统一访问模型：[`ai-enablement`](https://github.com/mess-systems/blueprints/tree/main/ai-enablement)。智能体通过 MCP 只读访问工具和数据，人和智能体的认证：[`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly)。智能体的追踪和检查：[`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md)。网络：[`net-mesh`](https://github.com/mess-systems/blueprints/tree/main/net-mesh)。

## 1. 范围

| 包含 | 不包含 |
|---|---|
| 来自设计系统的组件目录，以及由它生成的一切 | 视觉设计本身和设计系统的维护流程：不在本集合内 |
| 三个表达力层级：调用工具得到现成组件、声明式界面、第三方和重型应用 | 模型的选择及其部署：见 [`ai-enablement`](https://github.com/mess-systems/blueprints/tree/main/ai-enablement) |
| 智能体与浏览器之间的传输 | 人和智能体的认证：见 [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly) |
| 生成界面的可靠性回路 | 提示词的红队测试：不在本集合内 |
| 生成与渲染的可观测性 | 追踪的存储与保留：见 [`adlc-agent-evals`](https://github.com/mess-systems/blueprints/blob/main/adlc-agent-evals/README.ru.md) |
| 风险，以及选定格式前的实验 | 厂商的云服务（列入被否决项，[12](#12-已考虑的备选方案)） |

## 2. 组成

雷达中已有卡片的技术：

| 部分 | 作用 | 产品 | 雷达 |
|---|---|---|---|
| 协议 | 为智能体提供工具和数据 | Model Context Protocol | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/mcp.md) |
| 模型网关 | 通往模型的统一 OpenAI 兼容入口 | agentgateway | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/agentgateway.md) |
| 本地推理 | 小型本地模型 | llama.cpp | [Assess](https://github.com/mess-systems/tech-radar/blob/main/technologies/llama-cpp.md) |
| 智能体编排 | 智能体循环 | LangGraph 或自写循环 | [LangGraph: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/langgraph.md) |
| 追踪 | span 和 LLM 日志 | OpenTelemetry、Langfuse | [OpenTelemetry: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/opentelemetry.md)、[Langfuse: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/langfuse.md) |
| 指标 | 可靠性回路的计数器 | Prometheus | [Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/prometheus.md) |
| 评估 | 跨模型的基准提示词 | promptfoo、DeepEval | [promptfoo: Trial](https://github.com/mess-systems/tech-radar/blob/main/technologies/promptfoo.md)、[DeepEval: Adopt](https://github.com/mess-systems/tech-radar/blob/main/technologies/deepeval.md) |

新技术。**环是提议的，尚未批准，雷达卡片也还没有。** “先有卡片再有组成”的规则在本版中没有满足：卡片将在环获批之后补上。每一行都是雷达的一条新增行：

| 技术 | 在本参考架构中的作用 | 提议的环 | 理由 |
|---|---|---|---|
| AG-UI（协议） | 智能体与浏览器之间的传输 | Trial（提议） | MIT，1.0 版，基于 SSE 的事件，LangGraph、CopilotKit、OpenUI 和 A2UI 均支持；不强加界面格式 |
| A2UI v1.0 | 声明式格式，层级 2 | Trial（提议） | 规范标记为“current”，Apache-2.0，有 React、Lit、Angular、Flutter、SwiftUI 和 Compose 渲染器，严格的“界面即数据”模式；SDK 仍为 0.x |
| AI SDK（UI：工具部件和 OpenTelemetry） | 层级 1，调用工具得到组件 | Trial（提议） | Apache-2.0，从工具到组件最简单的路径，内置 OpenTelemetry |
| OpenUI（核心：lang-core、react-lang、react-ui） | 声明式格式，层级 2 | Assess（提议） | 紧凑的 DSL 和运行时，MIT；项目年轻，单一厂商，云部分除外；需要在本地模型上做实验 |
| CopilotKit（SDK，不含 Intelligence） | 基于 AG-UI 的前端栈 | Assess（提议） | MIT；Intelligence 层是商业产品 |
| assistant-ui | 面向 React 的现成聊天组件 | Assess（提议） | MIT，有自己的 Generative UI 词汇表并支持 A2UI；旁边有商业的 Assistant Cloud |
| json-render（Vercel Labs） | 声明式格式，备选 | Assess（提议） | Apache-2.0，渲染器种类最多；0.x，Labs 产品，补丁格式冗长 |
| MCP Apps（及客户端 `@mcp-ui/client`） | 层级 3，第三方和重型应用 | Assess（提议） | 规范已稳定；界面由服务器作者事先写好；需要宿主客户端、iframe 和 CSP 的工作，并需检查 MCP 网关是否透传 `_meta.ui` 和 `ui://` |
| A2UI Express（DSL，提案） | 紧凑版 A2UI | Assess（提议） | 通过环境变量启用的提案：观察，不采用 |
| OpenAI Apps SDK（`window.openai`） | 仅供参考 | Hold（提议） | 在 ChatGPT 中的专有托管；可移植的部分是 MCP Apps |
| AI SDK RSC（`streamUI`、`@ai-sdk/rsc`） | 无 | Hold（提议） | 文档标注为实验性；生产环境推荐 UI 包 |
| Thesys 云：OpenUI Gateway、Autofix、Reliability Monitoring、`observability-cloud`、C1 | 无 | Hold（提议） | 仅有云版本；自托管规则将其排除 |

2026-12-05 的事实（来自 npm registry 和 GitHub API）：

| 项目 | 许可证 | 最新版本（发布日期） | 备注 |
|---|---|---|---|
| OpenUI | MIT | `@openuidev/react-lang` 1.2.1（2026-12-04），`react-ui` 0.20.3（2026-12-03），`a2ui` 0.5.0（2026-10-12，实验性） | 仓库创建于 2024-12-02；每隔几天发布一次包 |
| CopilotKit | MIT（仓库） | `@copilotkit/react-core` 1.91.0（2026-12-01） | Intelligence 是单独的商业产品 |
| AG-UI | MIT | `@ag-ui/core` 1.0.5（2026-11-17） | 集成众多 |
| A2UI | Apache-2.0 | 协议 v1.0“current”；`@a2ui/web_core` 和渲染器 0.17.0（2026-12-01）；Python `a2ui-agent-sdk` 0.13.0 | 已从 `google/A2UI` 迁到 `a2ui-project/a2ui`；协议 1.0 搭配 0.x 的 SDK |
| AI SDK（Vercel） | Apache-2.0 | `ai` 7.1.1，`@ai-sdk/otel` 1.0.191（2026-12-04） | 每天发布 |
| assistant-ui | MIT | `@assistant-ui/react` 0.15.38（2026-11-22），`@assistant-ui/generative-ui` 0.0.13（2026-11-24） | 可选的商业 Assistant Cloud |
| json-render | Apache-2.0 | `@json-render/core` 0.23.2（2026-11-19） | Labs 产品，0.x |
| MCP Apps（`ext-apps`） | LICENSE 中说明由 MIT 过渡到 Apache-2.0；npm 上为 MIT | 规范“Stable (2026-01-26)”；npm 2.0.4（2026-10-27）对 GitHub 发布 v2.1.0（2026-11-10）：不一致，待核实 | 仓库没有维护中的宿主，只有示例 `basic-host` |
| MCP-UI | Apache-2.0 | `@mcp-ui/client` 7.1.1（2026-05-09） | 2026 年 5 月以来没有发布；实现 MCP Apps |

### 2.1 各部分的目标与任务

| 部分 | 目标 | 任务 | 完成标准 |
|---|---|---|---|
| 组件目录 | 模型可以展示什么的唯一事实来源 | 用 Zod 模式描述组件；通过 Code Connect 把 Figma 组件映射到代码；把 Figma 变量导出为 CSS token；由目录生成提示词、校验器和渲染器 | 存在约 20 个组件的目录（卡片、表格、图表、表单、列表、标签页、确认），提示词、校验器和渲染器都由它生成 |
| 传输 | 让界面格式和客户端可以独立变化 | 通过 AG-UI 和 SSE，把界面载荷作为自定义事件的一种或工具结果来传输 | 层级 1 和层级 2 的载荷通过同一通道到达浏览器 |
| 层级 1 | 最简单、最安全的小部件 | 注册 5 到 15 个带类型参数的组件 | 模型以正确参数调用组件 |
| 层级 2 | 基于目录的任意界面 | 通过实验选定格式（OpenUI Lang 或 A2UI）；把它藏在“解析器、树、渲染器”接口后面 | 在目标本地模型上，一次修复后至少 95% 的回答有效，且没有对厂商云的调用 |
| 层级 3 | 第三方和重型应用 | 连接带界面资源的 MCP 服务器；在另一个源的 iframe 中配合 CSP 展示 | 应用渲染成功，来自应用的工具调用成功并在追踪中可见，CSP 得到遵守 |
| 可靠性回路 | 用户总能看到一个界面 | 解析、对照目录校验、一次修复、兜底视图 | 收集有效回答、修复和空屏的计数器，从不展示空屏 |
| 可观测性 | 看到生成与渲染 | 在网关和智能体上记录 `gen_ai.*` span，导出到 Langfuse，回路指标进入 Prometheus；关闭 SDK 遥测 | 追踪在 Langfuse 中可见，SDK 遥测已关闭，没有发现通往厂商云的出站流量 |
| 评估 | 依据数据选择格式 | 30 到 50 个基准提示词，多个模型，多次运行 | 算出各项指标：结构有效率、token、首 token 时间和完整界面时间、兜底视图占比 |

### 2.2 分阶段组成

阶段为提议。简单阶段适合一两个人的工作量。

| 角色 | 简单 | 中等 | 目标 |
|---|---|---|---|
| 传输 | 基于 SSE 的 AG-UI | 相同 | 相同 |
| 界面 | 层级 1：通过工具调用的 5 到 15 个小部件 | 层级 2：基于目录的声明式格式 | 层级 2 加层级 3 |
| 目录 | 来自设计系统的目录，由目录生成提示词 | 由目录生成校验器和渲染器 | 相同 |
| 可靠性回路 | 用兜底视图代替空屏 | 解析、校验、一次修复、计数器 | 相同 |
| 第三方应用 | 无 | 无 | 沙箱中的 MCP Apps，在网关检查之后 |
| 可观测性 | 网关和智能体上的 OpenTelemetry | Prometheus 中的回路指标 | 相同 |
| 评估 | 手动检查小部件 | 跨多个模型的基准提示词 | 相同，并定期运行 |

**何时进入中等阶段。** 需要无法用 5 到 15 个固定形状小部件表达的界面：仪表盘、表单、按需生成的报告。在本地模型上的实验显示，至少一种格式在一次修复后达到至少 95% 的有效回答。

**何时进入目标阶段。** 需要第三方或重型应用（地图、3D、PDF、编辑器），并且 [14](#14-未决问题) 中的 MCP 网关检查已通过：`_meta.ui` 和 `ui://` 资源能够通过，来自 iframe 的调用遵循相同策略。

### 2.3 结论与选择规则

没有唯一的赢家，因为这些项目解决四个不同的任务：

1. 智能体与应用如何交换事件：**AG-UI**。
2. 模型用什么格式描述界面：**A2UI**、**OpenUI Lang**、**json-render**、assistant-ui 的规范。
3. 如何展示来自第三方服务器的现成应用：**MCP Apps**。
4. 用什么在浏览器中绘制：CopilotKit、assistant-ui、AI SDK UI、OpenUI 的运行时。

这些项目可以相互衔接。把“OpenUI 对 CopilotKit”直接比较，是把层混在了一起。

本参考架构的决定：

1. **传输用 AG-UI。** 它不把技术栈绑定到某个界面格式，并能承载下面任何一种格式。
2. **最初的小部件：调用工具，使用自己的组件。** AI SDK UI、CopilotKit `useComponent` 或 assistant-ui Tool UI。模型从事先写好的组件中选择并填写带类型的字段。token 少，攻击面最小，带参数的调用也是本地模型最容易产出的。
3. **灵活的界面（仪表盘、表单、报告）：基于目录的声明式格式。** 现实的候选是 OpenUI Lang 和 A2UI v1.0。json-render 的渲染器种类最多，但它是 Vercel Labs 的实验性产品，版本为 0.x，补丁流冗长。
4. **第三方和重型应用：只用 MCP Apps。** HTML 和 JavaScript 由 MCP 服务器的作者事先写好。工具通过 `_meta.ui.resourceUri` 指向这个界面，即一个 `ui://` 资源。宿主在带 CSP 的沙箱 iframe 中渲染它。应用和宿主通过 `postMessage` 以 MCP 方言通信。这个层级用于第三方应用和重型应用：地图、3D、PDF、编辑器。自己的灵活界面留在基于目录的声明式格式上（层级 2）。提议的环：Assess。
5. **OpenUI：只取核心**（`lang-core`、`react-lang`、`react-ui`）。项目强大且活跃，但年轻，归商业公司所有，其云部分不符合自托管规则。提议的环：Assess，并在本地模型上做一次简短实验。

关于“比 JSON 少最多 67% 的 token”：这取决于基线。相对于带缩进的 JSON，节省约 50%；相对于 json-render 的 JSON Patch 流约 53%；相对于同一组件树的压缩 JSON 约 12.5%。67.1% 这个数字是一个场景对 json-render 的结果。A2UI 有自己的紧凑提案 A2UI Express，比压缩的 A2UI JSON 短 44% 到 47%。紧凑的行式 DSL 是一种通用手法。详见[文章](https://mess.systems/zh/blog/generative-ui-dsl-tokens/)。

关于“开放标准”：OpenUI Lang 是单个项目的格式（MIT，单一厂商）。协议地位属于 A2UI（有版本的规范、多个渲染器、AG-UI 和 CopilotKit 的支持）和 MCP Apps（MCP 的扩展）。

### 2.4 层级 2：比较什么

| | OpenUI Lang | A2UI v1.0 | json-render |
|---|---|---|---|
| 模型如何描述界面 | 行式 DSL `id = Component(位置参数)`；提示词由 Zod 目录生成 | 按 `id` 排列的扁平组件列表，外加独立的数据模型；按模式的 JSON；Express 是紧凑提案 | JSON 规范（`root` 加 `elements`）或 RFC 6902 补丁；也可用 YAML |
| 流式 | 渐进式解析和渲染 | 消息的 JSONL 流 | SpecStream |
| 安全模型 | 语言中没有 HTML 和 JS；渲染器只绘制已注册的组件。`Query` 和 `Mutation` 不询问用户就调用工具，浏览器可以用任意参数调用任何数据工具，所以授权要放在每个工具里 | 声明式中最严格：模式校验，目录设定信任范围，没有可执行代码 | 目录限制组件和动作 |
| 框架 | React、Vue 3、Svelte 5、Angular、邮件 | React、Angular、Lit、Flutter、SwiftUI、Jetpack Compose | React、Vue、Svelte、Solid、React Native、PDF、邮件等 |
| 厂商风险 | 中：MIT 和 A2UI 配置档降低锁定，格式属于 Thesys | 低到中：Apache-2.0，有专门组织，SDK 为 0.x | 中：Labs 产品，0.x |

同样的界面在不同格式下的 token 长度，在[文章](https://mess.systems/zh/blog/generative-ui-dsl-tokens/)中测量过。简要结论：紧凑的行式 DSL 比 JSON 短，幅度取决于基线（相对压缩 JSON 约 12.5%），A2UI Express 与 OpenUI Lang 处于同一量级。所以 token 长度不是在 OpenUI Lang 和 A2UI 之间做选择的有力理由。带标题、数值和趋势的统计卡片，用固定参数的工具调用是 31 个 token，A2UI Express 是 48，OpenUI Lang 是 51，A2UI JSON v1.0 是 103，json-render 的 JSON 规范是 120（编码 `o200k_base`；仅作说明）。格式取决于结构在目标本地模型上的可靠性，而这一可靠性尚未测量。

## 3. 请求路径

```mermaid
flowchart LR
  subgraph DS["设计系统"]
    F["Figma：组件和变量"]
    T["样式 token：CSS 变量"]
    C["组件目录：Zod 模式和描述"]
    F -->|"Code Connect，变量导出"| T
    F -->|"组件映射"| C
  end
  subgraph APP["应用（浏览器）"]
    CH["聊天和界面区域"]
    RN["目录渲染器"]
    V1["输出校验器和兜底视图"]
    SB["MCP Apps 沙箱：iframe 和 CSP"]
    CH --> V1 --> RN
    CH --> SB
  end
  subgraph SRV["服务器"]
    AG["智能体：编排"]
    PG["由目录生成提示词"]
    AU["每个工具中的权限检查"]
    TL["工具：MCP，默认只读"]
    AG --> PG
    AG --> AU --> TL
  end
  GW["模型网关：OpenAI 兼容 API"]
  LM["本地模型：llama.cpp"]
  OB["可观测性：OpenTelemetry 到 Langfuse，指标"]
  C --> RN
  C --> PG
  T --> RN
  CH <-->|"AG-UI (SSE)"| AG
  AG --> GW --> LM
  AG -.-> OB
  V1 -.-> OB
  GW -.-> OB
```

1. **用户的问题。** 用户在聊天中输入；聊天和智能体通过 SSE 交换 AG-UI 事件。
2. **由目录生成提示词。** 智能体使用由组件目录生成的系统提示词，通过模型网关把请求发给本地模型。
3. **模型的回答。** 层级 1 是带类型参数的工具调用，层级 2 是声明式格式的文本。
4. **校验。** 校验器对照目录检查回答：未知组件、必填字段、悬空引用、被截断的输出。出错时有一次带错误文本的修复尝试，然后是兜底视图（表格或文本）。
5. **渲染。** 渲染器只绘制目录中的组件，使用设计系统的样式 token。
6. **动作。** 界面事件作为带类型的动作发给智能体或后端；工具自己检查权限，默认只读。
7. **层级 3。** 工具描述带有 `_meta.ui.resourceUri`；宿主读取 `ui://` 资源，并在另一个源的 iframe 中展示。

### 3.1 各标准之间的关系

用 AG-UI 文档的话来说：A2UI、MCP Apps 和 Open-JSON-UI 是生成式界面的**规范**（智能体想展示什么），AG-UI 是**运行时协议**（它以及其余一切如何在智能体与应用之间传输）。MCP 给智能体工具，A2A 连接智能体，AG-UI 连接智能体与用户。

- **AG-UI** 是管道。它承载文本、工具调用、状态和自定义事件。A2UI、OpenUI Lang 和 MCP Apps 都经由它传输。
- **A2UI** 是“界面即数据”：消息 `createSurface`、`updateComponents`、`updateDataModel`、`deleteSurface`，以及允许组件的目录。规范不定义传输。
- **OpenUI Lang** 是由模型生成的行式 DSL，带运行时和流式解析器。包 `@openuidev/a2ui`（实验性配置档）把它的操作符放进 A2UI v1.0 信封，`@openuidev/langchain` 通过 AG-UI 发送 OpenUI。
- **MCP Apps** 是由 MCP 服务器作者事先写好的现成 HTML 应用。工具通过 `_meta.ui.resourceUri`（一个 `ui://` 资源）声明它。宿主在沙箱 iframe 中展示。应用通过 `postMessage` 以 MCP 方言与宿主通信。在 OpenUI Lang 和 A2UI 中，是模型用目录拼装界面。

### 3.2 层级 3 详解：MCP Apps

规范的状态是“Stable (2026-01-26)”。界面由 MCP 服务器作者事先写成 HTML 和 JavaScript，通常打包在一个资源里。工具通过 `_meta.ui.resourceUri` 指向它，该字段指明一个 `ui://` 资源。宿主可以在调用工具之前预加载这个资源，然后读取它（`resources/read`，类型 `text/html;profile=mcp-app`）。

Web 宿主通常在沙箱 iframe 中渲染页面。资源可以声明 `_meta.ui.csp`（应用可以加载哪些外部源）和 `_meta.ui.permissions`（额外能力，例如麦克风或摄像头）。如果宿主本身是网页，宿主与视图之间有一个沙箱代理，它们运行在不同的源上。通信使用基于 `postMessage` 的 JSON-RPC，构成 MCP 的一种方言：一些方法与核心协议相同（`tools/call`），一些相似（`ui/initialize`），多数是新的，以 `ui/` 开头。应用可以通过宿主请求工具调用，宿主可以把新结果推给应用。宿主可以拦截消息或请求用户同意。

OpenUI Lang 和 A2UI 的做法不同：由模型用目录拼装界面。本参考架构中的规则：自己的灵活界面走声明式格式（层级 2）；第三方和重型应用（地图、3D、PDF、编辑器）走沙箱中的 MCP Apps。提议的环：Assess。

代价比目录方式更高：每个工具都带来自己的 HTML 应用。仓库没有维护中的宿主，只有示例 `basic-host`，`mcp-ui` 自 2026 年 5 月以来没有发布。

### 3.3 层与决定

1. **组件目录是唯一的事实来源。** 一份用 Zod 描述的目录说明模型可以展示什么。系统提示词、校验器和渲染器都由它生成。目录来自设计系统：Figma 组件通过 Code Connect 映射到代码，Figma 变量导出为 CSS token。这样生成的界面和应用其余部分外观一致，设计师改外观时不必编辑提示词。
2. **三个表达力层级：选最小够用的。**
   - 层级 1，调用工具得到组件（AI SDK UI、CopilotKit `useComponent`、assistant-ui Tool UI）：5 到 15 个固定形状的小部件。
   - 层级 2，基于目录的声明式格式（OpenUI Lang 或 A2UI，实验之后选定）：任意界面。格式藏在“解析器、树、渲染器”接口后面，因此可以替换而不必重写应用。
   - 层级 3，现成应用：MCP Apps，始终放在另一个源的隔离 iframe 中，CSP 由 `_meta.ui.csp` 构建。用于第三方应用和重型应用（地图、3D、PDF、编辑器）。自己的灵活界面使用层级 2。
3. **传输是基于 SSE 的 AG-UI。** 界面载荷是自定义事件的一种或工具结果。这样格式和客户端可以独立变化。
4. **可靠性回路（自建，无需云）。** 解析，然后对照目录校验，然后一次修复尝试，然后用兜底视图代替空屏。计数器：结构有效回答的占比、修复次数、空屏。
5. **动作与数据。** 界面事件作为带类型的动作发给智能体或直接发给后端。工具默认只读；修改要经过明确的人工确认。权限在工具内部检查：浏览器可以用任意参数调用工具，所以在界面里检查什么也保证不了。数据查询的结果除非回答需要，否则不返回给模型。
6. **可观测性。** 网关和智能体上的 OpenTelemetry span（属性 `gen_ai.*`），导出到 Langfuse；可靠性回路的指标进入 Prometheus。SDK 默认开启的遥测（例如 OpenUI 的安装遥测）要关闭并检查。
7. **评估。** 一组 30 到 50 个基准提示词，多个模型，多次运行。雷达中已有的工具即可胜任：promptfoo 和 DeepEval。
8. **安全。** 模型不在我们的源中编写 HTML 或 JavaScript。目录无法表达的内容，通过沙箱中的 MCP Apps 提供。来自模型的链接和图片只使用允许的域；用户在表单中的输入在服务器上校验。

## 4. 命名

不适用：generative UI 没有能力代码，没有它就无法推导服务名、标签和密钥的名称。相邻对象用各自的代码命名：模型网关 `gateway`，LLM 追踪 `llm-traces`。代码和域将作为命名标准的单独变更提出（[14](#14-未决问题)）。

## 5. 认证与凭据

### 5.1 要求

1. 权限在每个工具内部检查，因为浏览器可以用任意参数调用任何工具。
2. 来自 MCP Apps iframe 的工具调用与所有其他调用走相同的策略和认证（在 [10.2](#102-检查矩阵) 中检查）。
3. 工具默认只读；修改需要人的明确确认。
4. SDK 的安装遥测已关闭，不连接任何厂商云服务。

### 5.2 人和智能体

不适用：本参考架构不引入自己的认证。人的登录、智能体客户端和委托见 [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly)。

### 5.3 不放在设备和配置中的内容

不适用：本参考架构不引入自己的凭据。令牌和密钥的规则与 [`obs-mcp-readonly`](https://github.com/mess-systems/blueprints/tree/main/obs-mcp-readonly) 相同。

## 6. 权限

| 层 | 回答的问题 | 位置 | 示例 |
|---|---|---|---|
| 目录 | 模型可以展示什么 | Zod 模式、校验器 | 未知组件被拒绝 |
| 工具 | 可以调用什么、用什么参数 | 服务器上的工具本身 | 浏览器用别人的参数调用工具，工具拒绝 |
| 人 | 是否允许修改数据 | 明确确认 | 只有确认后才执行修改 |
| MCP Apps 沙箱 | 第三方应用能触及什么 | 宿主：隔离 iframe、`_meta.ui.csp`、`_meta.ui.permissions` | 宿主限制应用可以调用哪些工具，或禁用 `sendOpenLink` |

## 7. 网络

网络本身在 [`net-mesh`](https://github.com/mess-systems/blueprints/tree/main/net-mesh) 中描述。这里只列出本参考架构各流量的要求：

- 浏览器通过 SSE 上的 AG-UI 与智能体通信；
- 智能体通过模型网关访问模型，通过 MCP 访问工具；
- MCP Apps 应用运行在另一个源上，只从 `_meta.ui.csp` 中列出的域加载外部资源；
- 来自模型的链接和图片只来自允许的域；
- 没有对厂商云的请求：在实验中检查（[10.2](#102-检查矩阵)）。

## 8. TLS 与加密

不适用：本参考架构不增加自己的加密要求。

## 9. 审计

| 日志 | 能看到什么 | 存放位置 |
|---|---|---|
| `gen_ai.*` span | 网关和智能体中的模型调用 | Langfuse |
| 可靠性回路指标 | 有效回答占比、修复、空屏、兜底视图 | Prometheus |
| MCP Apps 审计日志 | 宿主侧的沙箱事件、拦截和同意请求 | MCP Apps 宿主 |

OpenUI 的 `lang-core` 安装遥测默认开启（随机安装 ID、Node 和操作系统版本、CI 或 Docker 标志；厂商称不发送提示词、代码、名称和凭据）。在封闭网络中用 `OPENUI_TELEMETRY_DISABLED=1` 或 `DO_NOT_TRACK=1` 关闭；运行时遥测默认关闭。AI SDK 开箱即带 OpenTelemetry（`@ai-sdk/otel`）；输入和输出的记录可以关闭。OpenUI 开箱没有 OpenTelemetry，但有一个无依赖的事件总线 `@openuidev/observability`，可以把解析和渲染错误转发给 OpenTelemetry。其云监控不使用。在已阅读的 README 和文档中，没有找到 CopilotKit、assistant-ui 和 A2UI SDK 对 OpenTelemetry 或 Langfuse 的支持：待核实。

## 10. 部署

架构以代码形式描述：组件目录、模式、提示词生成器和网关配置存放在仓库中并经过评审。就绪的标志是矩阵 10.2 的各行状态为“已通过”。

### 10.1 变更顺序

| # | 步骤 | 位置 | 回滚 |
|---|---|---|---|
| 1 | 为少量小部件启用层级 1，加上 AG-UI 和 OpenTelemetry | 应用、智能体、网关 | 移除小部件注册：智能体回到文本回答 |
| 2 | 在本地模型上对层级 2 的格式做实验 | 带本地模型的测试台 | 实验不改变生产环境 |
| 3 | 批准后选定格式并建立雷达卡片 | 雷达、应用 | 回到层级 1：格式藏在接口后面，替换它不需要重写应用 |
| 4 | 网关检查之后，为第三方和重型应用启用 MCP Apps | 宿主、网关、MCP 服务器 | 在宿主中断开带界面资源的 MCP 服务器 |

### 10.2 检查矩阵

检查项为提议，尚未运行。

| 来源 | 目标 | 操作 | 预期 | 证据 |
|---|---|---|---|---|
| 浏览器 | 工具 | 用别人的参数调用工具 | 工具拒绝 | 尚未运行 |
| 智能体 | 校验器 | 提交一个无效界面 | 一次修复，然后是兜底视图，而不是空屏 | 尚未运行 |
| 本地模型 | 层级 2 格式 | 运行 30 到 40 个基准提示词，每个 3 次 | 一次修复后至少 95% 有效 | 尚未运行 |
| 应用 | 厂商云 | 开启 OpenTelemetry，关闭 SDK 遥测，观察出站流量 | 没有对厂商云的请求 | 尚未运行 |
| 宿主 | 网关后面的 MCP Apps 应用 | 在 `basic-host`、`@mcp-ui/client` 和一个支持 MCP Apps 的外部宿主中打开 `ext-apps` 的示例（`qr-server` 或 `pdf-server`） | 应用渲染成功，来自应用的调用成功并在追踪中可见，CSP 得到遵守 | 尚未运行 |
| 网关 | `_meta.ui` 和 `ui://` | 让 `tools/list`、`resources/read`、`_meta.ui.csp`、`_meta.ui.permissions` 通过；过滤并重命名一个工具 | 指向 `ui://` 的链接保持完整 | 尚未运行 |
| 模型 | 渲染器 | 返回一个名单之外域的链接 | 链接不显示 | 尚未运行 |

### 10.3 测量与演练

界面描述格式的 token 长度测量于 2026-12-05 完成：脚本、样例和输出在 [measurements/](measurements/) 中，分析在[文章](https://mess.systems/zh/blog/generative-ui-dsl-tokens/)里。行式 DSL OpenUI Lang 比同一棵树的压缩 JSON 短 12.5%（`o200k_base`）和 10.5%（Qwen2.5 分词器）；A2UI Express 比压缩的 A2UI JSON 短 46.5% 和 43.9%。模型上的生成可靠性没有测量，[10.2](#102-检查矩阵) 中的实验尚未运行。

## 11. 已知问题

**项目年轻，发布频繁。** OpenUI、A2UI SDK、json-render 和 assistant-ui generative-ui 是 0.x 或刚出的 1.x，可能有破坏性变更。措施：固定版本，把格式藏在接口后面，阅读变更日志。

**每个项目背后是单一厂商。** Thesys（OpenUI）、CopilotKit（AG-UI）、Vercel（AI SDK、json-render）、Google（A2UI）。措施：采用开放的核心，跳过云层；MIT 和 Apache-2.0 允许分叉。

**默认的云依赖。** Gateway、Autofix、Reliability Monitoring、Intelligence、Assistant Cloud 以及 OpenUI 的安装遥测。措施：不连接，关闭遥测，在实验中检查出站流量。

**不经确认的动作。** OpenUI 中的 `Query` 和 `Mutation` 自行调用工具，浏览器可以用任意参数调用任何数据工具。措施：默认只读，在工具中检查权限，修改要确认。

**经由数据的提示词注入。** 工具数据可能带有影响所生成界面的指令。措施：目录和模式校验，只允许放行的外部链接，危险动作需确认。

**任意 HTML（MCP Apps、CopilotKit 的开放模式）。** XSS、数据泄露、出站请求。措施：另一个源、`sandbox`、来自 `_meta.ui.csp` 的 CSP、审计日志。

**厂商的基准数据。** token 和可靠性表格由 OpenUI 的开发者编写；我们没有找到独立复现。措施：自己测量（[10.3](#103-测量与演练)），不轻信。

**小模型。** 结构可能出错：悬空引用、空回答。措施：修复回路和兜底视图；通过实验选择格式。未解决，需要研究：目标本地模型上的可靠性尚未测量。

**来源不一致。** `ext-apps`：npm 2.0.4 对 GitHub 发布 v2.1.0；许可证由 MIT 到 Apache-2.0。措施：采用前阅读当前文件。

**仓库已迁移。** `google/A2UI` 到 `a2ui-project/a2ui`，`idosal/mcp-ui` 到 `MCP-UI-Org/mcp-ui`。措施：链接到新地址。

## 12. 已考虑的备选方案

| 方案 | 雷达 | 当前不选的原因 |
|---|---|---|
| OpenAI Apps SDK 扩展（`window.openai`） | Hold（提议） | 只能在 ChatGPT 中工作。可移植的部分是 MCP Apps；其余是托管的专有平台。保留作参考 |
| AI SDK RSC（`streamUI`） | Hold（提议） | 文档标注为实验性；文档推荐生产环境使用 UI 包 |
| OpenUI 云：Gateway、Autofix、Reliability Monitoring、`observability-cloud`、C1 | Hold（提议） | 仅有云版本；自托管和开源规则将其排除 |
| CopilotKit Intelligence、assistant-ui Assistant Cloud | 无 | 开放 SDK 旁边的商业层 |
| CopilotKit 的 A2UI“Dynamic Schema”模式 | Assess（提议，CopilotKit） | 第二个 LLM 生成模式：多一次调用，多耗 token |
| 以 json-render 作主格式 | Assess（提议） | 0.x，Labs 产品，补丁流冗长；仍是实验中用于比较的候选 |

**决定。** 传输用 AG-UI（Trial，提议），层级 1 通过工具调用（AI SDK UI，Trial，提议），层级 2 用实验选定的声明式格式（OpenUI 核心：Assess，提议；A2UI v1.0：Trial，提议），层级 3 通过 MCP Apps（Assess，提议）。

## 13. 示例

示例文件尚未编写。候选：一份约 20 个组件的 Zod 目录、[10.2](#102-检查矩阵) 检查之后用于 MCP Apps 的网关配置、校验器规则。

文件夹 [measurements/](measurements/) 中是可复现的格式 token 长度测量，包含脚本、样例和结果。

## 14. 未决问题

1. OpenUI 在本地模型上的表现（结构有效率、空回答）：未测量。
2. A2UI JSON 和 A2UI Express 在本地模型上的可靠性：未测量；Express 是提案。
3. OpenUI“实时仪表盘”（`defineDashboard`）的哪一部分能完全在本地工作，以及适用什么许可证：待核实。
4. `ext-apps` 的哪个版本是当前版本，以及哪种许可证涵盖全部代码：待在仓库文件中核实。
5. 具体宿主对 MCP Apps 的支持是否是最新的：没有逐个宿主核实。
6. agentgateway（以及其他 MCP 网关）是否原样透传 MCP Apps 扩展：`_meta.ui` 和 `ui://` 资源。未核实；已纳入实验（[10.2](#102-检查矩阵)）。
7. 应用平台的实际负载和要求（界面数量、表单、用户数）：未估算；它们是实验的输入。
8. generative UI 在命名标准中应得到哪个能力代码和域。
9. 厂商的 token 数字能否精确复现：C1 JSON 的总数不同（我们的运行是 9 650，厂商表格是 9 948）；原因不明。

## 参考资料

检查于 2026-12-05。

- OpenUI：https://github.com/thesysdev/openui（检查时的提交 1d0c9f5）、https://www.openui.com/docs/openui-lang/comparison、https://www.openui.com/docs/openui-lang/telemetry、https://www.openui.com/docs/production
- A2UI：https://github.com/a2ui-project/a2ui（检查时的提交 aaf3b14）、https://a2ui.org、https://a2ui.org/specification/v1.0-a2ui/、https://github.com/a2ui-project/a2ui/tree/main/specification/proposals/express
- CopilotKit 和 AG-UI：https://github.com/CopilotKit/CopilotKit、https://github.com/ag-ui-protocol/ag-ui、https://docs.ag-ui.com/concepts/generative-ui-specs
- AI SDK：https://github.com/vercel/ai、https://ai-sdk.dev/docs/ai-sdk-ui/generative-user-interfaces、https://ai-sdk.dev/docs/ai-sdk-core/telemetry
- assistant-ui：https://github.com/assistant-ui/assistant-ui
- json-render：https://github.com/vercel-labs/json-render
- MCP Apps 和 MCP-UI：https://modelcontextprotocol.io/extensions/apps/overview、https://github.com/modelcontextprotocol/ext-apps/blob/main/specification/2026-01-26/apps.mdx、https://github.com/modelcontextprotocol/ext-apps、https://github.com/MCP-UI-Org/mcp-ui
- OpenAI Apps SDK：https://developers.openai.com/apps-sdk/mcp-apps-in-chatgpt/
