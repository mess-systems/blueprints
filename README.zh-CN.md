[English](README.md) | [Русский](README.ru.md) | **简体中文**

# mess.systems 参考架构

**mess.systems** 的参考架构（blueprints），每项公司能力一份。

参考架构是针对一项能力的现成方案，回答四个问题：

1. **由什么组成。** 组件取自[技术雷达](https://github.com/mess-systems/tech-radar)，每个组件链接到其雷达卡片和环。
2. **各部分如何命名。** 名称、标签依据[命名标准](https://github.com/mess-systems/naming-standard)。
3. **如何配置。** 配置示例。它们只是展示设置形态的骨架，不是运行系统的副本。
4. **为什么这样。** 每个选择的理由以及被否决的方案。

## 参考架构列表

| 目录 | 能力 | 状态 |
|---|---|---|
| [endpoint/](endpoint/) | 员工设备：笔记本和台式机、常驻代理、标准应用 | 草稿，持续演进 |
| [obs-mcp-readonly/](obs-mcp-readonly/) | 代理通过 MCP 只读访问 Kubernetes、指标和日志 | 草稿，持续演进 |
| [net-mesh/](net-mesh/) | 私有网状网络：协调器、组与策略、节点接入、分离 DNS、发布产品 | 草稿，持续演进 |
| [data-sql-access/](data-sql-access/) | 人员访问 PostgreSQL：通过身份提供方登录、密钥库签发临时用户、网状网络策略、TLS、三份日志审计 | 草稿，持续演进 |
| [semantic-layer-cube/](semantic-layer-cube/README.ru.md) | 基于 Cube 的数据语义层：度量、维度和关联在代码中定义一次并存入 git，通过 PostgreSQL 协议的 SQL API、REST 和 GraphQL 对外提供，按安全上下文校验权限，预聚合存放在 Cube Store | 草稿，持续演进 |
| [data-platform-stages/](data-platform-stages/README.ru.md) | 分阶段的数据平台：简单、中等与目标技术组合及过渡条件 | 草稿，持续演进 |
| [adlc-agent-evals/](adlc-agent-evals/README.ru.md) | 在 Kubernetes 中观测和检查 AI 智能体，起步时不另建平台：Tempo 存储链路，从 LLM 网关获取令牌与成本，以实时集群为基准的检查用例，CI 中的回归门禁 | 草稿，持续演进 |
| [sdlc-ci-runners/](sdlc-ci-runners/README.ru.md) | 在 Kubernetes 中自托管 GitHub Actions runner：ARC runner scale sets、带 registry 缓存的 rootless BuildKit，不用 privileged docker，pull request 单独的池 | 草稿，持续演进 |
| [device-workstation-stages/](device-workstation-stages/README.ru.md) | 工作站即代码：分阶段的操作系统标准（现为 Ubuntu LTS，Omarchy 为候选）、操作系统之外的开发环境（Nix、Dev Containers）、以重建代替整盘备份、内核与内存防护、恢复演练 | 草稿，持续演进 |
| [patch-management/](patch-management/README.ru.md) | 在开放技术栈上保持软件更新：期限由公开暴露面和已知利用情况共同决定，而不是只看 CVSS 分数；以 SBOM 作为清单，CI 中扫描，产物签名，按环境推进并可回滚 | 草稿，持续演进 |
| [ai-enablement/](ai-enablement/README.ru.md) | 通过一个网关为每位员工和每个自动智能体提供模型、MCP 工具和智能体访问：提供商密钥只留在服务器，模型编写的代码在隔离区域执行，成本与质量可度量，覆盖三个司法辖区 | 草稿，持续演进 |
| [iam-access-management/](iam-access-management/README.ru.md) | 访问管理：访问类别、角色与权限复核、入转调离、MFA、临时与应急访问、工作负载身份与机密、外部用户与承包商；附参考手册并对照国际标准 | 草稿，持续演进 |
| [generative-ui/](generative-ui/README.zh-CN.md) | 自托管开源技术栈上的生成式界面：三个表达力层级（调用工具得到组件、声明式界面、通过 MCP Apps 接入的第三方应用）、AG-UI 传输、可靠性回路、已测量的格式 token 长度 | 草稿，持续演进 |
| [adlc-app-pipeline/](adlc-app-pipeline/README.md) | 与编码智能体共同生产应用的流水线：需求、OpenSpec 变更、验收场景、智能体提示词、清理扫描、拉取请求、验收、复盘；三层结构（Copier 骨架、可复用工作流、检查包），由 Renovate 推送更新；把每条教训提升为最强防护的规则 | 草稿，持续演进 |
| [iam-crypto/](iam-crypto/README.ru.md) | 加密与密钥管理：以 OpenBao 作为密钥、证书和机密的统一来源；按层给出加密地图（TLS、应用数据、数据库、对象存储、备份、磁盘、Kubernetes），产物签名与审计 | 草稿，持续演进 |
| [infra-backup/](infra-backup/README.ru.md) | 服务器和数据库的备份与恢复：RTO 和 RPO 分级、Proxmox VE 备份到 NAS、Cloudflare R2 中的加密异地副本、恢复与演练 | 草稿，持续演进 |
| [b2c-ai-platform/](b2c-ai-platform/README.ru.md) | 外部用户通过一个账户访问共享语言模型：登录、令牌和费用核算、配额、套餐权限、计费和防滥用 | 草稿，结构概要 |

计划中：AI 网关、身份。

## 三个仓库的关系

| 仓库 | 回答 |
|---|---|
| [naming-standard](https://github.com/mess-systems/naming-standard) | 如何命名 |
| [tech-radar](https://github.com/mess-systems/tech-radar) | 使用哪些技术以及采用程度 |
| blueprints（本仓库） | 技术如何组合成可用的能力 |

每张雷达卡片都列出其参与的参考架构，因此链接是双向的。

## 目录结构

```
<capability>/
  README.md        描述、组成、命名、理由、未决问题
  examples/        配置骨架，明确标注为示例
```

目录名是能力而不是产品（`endpoint`，而不是某个 MDM 工具的名称）。

## 参考架构中绝不包含

主机名、IP 地址、真实配置、密钥路径、访问组、设备清单或代理版本。示例使用 `mess.systems` 域下的名称，例如 `gateway.ai.corp.svc.mess.systems`。

## 修改

修改以 pull request 提交并附简短理由。新组件须先有雷达卡片。

新的参考架构从模板 [TEMPLATE.ru.md](TEMPLATE.ru.md)（目前为俄文）开始：十四个章节，必须包含带过渡条件的阶段，不适用的章节保留标题并说明原因。模板适用于新的参考架构，现有的不重写。

## 许可

文本采用 [CC BY 4.0](LICENSE) 许可。署名："mess.systems blueprints (https://github.com/mess-systems/blueprints), CC BY 4.0"。
