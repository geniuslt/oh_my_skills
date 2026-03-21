---
oms:status: READY_FOR_DEV
---

# `oh_my_skills` docs 入口与学习路径导航 IA

> **状态:** Draft
> **负责人:** PM
> **日期:** 2026-03-21
> **承接任务:** `T-034`
> **下游任务:** `T-035`

---

## 1. 目标

本方案用于定义 `docs/` 层的入口组织方式和学习路径导航，让用户在完成 README 首访后，能够自然地进入“开始使用 / 深入理解 / 贡献 / 维护”四类阅读路径，而不是在文档树中自行摸索。它的目标不是重写已有内容，而是把现有文档按用户问题重新编排成一条更清楚的导航线。

本方案遵循三个原则：

- `README` 负责首访解释层，`docs` 负责递进理解层。
- 入口优先于内容堆叠，用户先知道“去哪看”，再去看“看什么”。
- 学习路径和维护路径可以相连，但不能互相吞并职责。

## 2. 目标用户

| 用户 | 主要诉求 | 进入 docs 的时机 |
|---|---|---|
| 首次访问者 | 想从 README 继续理解仓库结构与上手方式 | 看完 README 之后 |
| 准备试用者 | 想继续确认安装、示例和路径是否足够完整 | 跑完 Quick Start 之前或之后 |
| 潜在贡献者 | 想知道从哪份文档开始参与、怎么提问题、怎么改文档 | 找到贡献入口之后 |
| 维护观察者 | 想判断项目是否持续推进、下一步会往哪里走 | 关注 Roadmap / Changelog 时 |

## 3. 推荐信息架构

建议将 `docs/` 的公开入口组织为一个明确的 landing page，再按主题分区：

```text
docs/index.md
├── 开始使用
├── 深入理解
├── 贡献
└── 维护
```

### 一级分区职责

| 分区 | 目标问题 | 主要内容 | 推荐入口 |
|---|---|---|---|
| `开始使用` | 我怎么先跑起来 | 安装、Quick Start、最短验证路径、Example | `README`、`docs/testing/*`、`docs/examples/*` |
| `深入理解` | 这套仓库怎么组织 | PRD、架构、系统契约、设计说明 | `docs/1_prd/*`、`docs/2_architecture/*`、`docs/specs/*` |
| `贡献` | 我怎么参与和反馈 | Contributing、Issue/PR 模板、安全入口、支持入口 | `CONTRIBUTING.md`、`.github/*`、`SECURITY.md`、`README` |
| `维护` | 项目会不会继续推进 | Roadmap、Changelog、Release notes、CI / smoke 结果 | `ROADMAP.md`、`CHANGELOG.md`、`docs/testing/*` |

## 4. 页面结构建议

### `docs/index.md`

建议作为 `docs` 的单一入口页，首屏提供四个路径卡片或等价分区：

1. `开始使用`
2. `深入理解`
3. `贡献`
4. `维护`

每个分区建议满足三件事：

- 一句话说明这个分区解决什么问题
- 列出 2-4 个最推荐打开的文档
- 提供一个“下一步去哪里”的明确跳转

### `开始使用`

建议顺序：

1. `README.md`
2. `docs/examples/reading-list-walkthrough.md`
3. `docs/testing/install-quickstart-validation-plan.md`
4. `docs/testing/install-quickstart-validation-report.md`

说明：

- 这一层只回答“如何快速理解并跑起来”
- 不把架构和治理内容提前塞进来

### `深入理解`

建议顺序：

1. `docs/1_prd/prd_feature_open-source-launch.md`
2. `docs/1_prd/example-design.md`
3. `docs/2_architecture/architecture.md`
4. `docs/specs/system_interfaces.md`

说明：

- 这一层负责把“为什么这样设计”讲清楚
- 适合已经理解 README、并想继续深入的人

### `贡献`

建议顺序：

1. `CONTRIBUTING.md`
2. `.github/ISSUE_TEMPLATE/*`
3. `.github/PULL_REQUEST_TEMPLATE.md`
4. `SECURITY.md`

说明：

- 这一层负责把“如何参与协作”讲清楚
- `Support` 入口可以继续保留在 README，但 docs 不重复创建新口径

### `维护`

建议顺序：

1. `ROADMAP.md`
2. `CHANGELOG.md`
3. `docs/testing/release-smoke-checklist.md`
4. `docs/testing/release-acceptance-criteria.md`

说明：

- 这一层负责把“项目会不会持续推进”讲清楚
- `Release notes` 仍保留结构预留，不应在 docs 首页伪造正式发布节奏

## 5. 与现有入口的关系

| 入口 | 职责 | 与 docs 的关系 |
|---|---|---|
| `README` | 首访解释层 | `docs/index.md` 的前置入口，负责把用户带到正确路径 |
| `Example` | 方法论 walkthrough | 归入 `开始使用` 与 `深入理解` 的交界处 |
| `Roadmap` | 未来方向 | 归入 `维护`，负责告诉用户项目接下来会去哪里 |
| `Changelog` | 已发生变化 | 归入 `维护`，负责告诉用户最近改了什么 |
| `Contributing` | 参与协作 | 归入 `贡献`，负责告诉用户如何加入 |

### 不重叠规则

- `README` 只负责把人带进来，不负责把所有 docs 讲完。
- `Example` 只负责展示一条端到端故事线，不负责 docs 导航本身。
- `Roadmap` 与 `Changelog` 只负责维护层表达，不要反向占用 README 的首访首屏。
- `docs/index.md` 只负责导航，不写过多产品叙事正文。

## 6. `T-035` Handoff

`T-035` 落地时，建议最少创建以下资产：

| 文件 | 必要性 | 最小内容 |
|---|---|---|
| `docs/index.md` | 必须 | docs landing page，包含四类路径卡片与明确跳转 |
| `README.md`（如有需要的最小补充） | 可选 | 仅补一条指向 `docs/index.md` 的入口，不改首访主链路 |
| `docs/1_prd/docs-navigation-ia.md` | 必须 | 作为本次 IA 方案与验收依据 |

### `T-035` 的实现约束

- 优先落地单一入口 `docs/index.md`，避免先散落成多个入口页。
- `docs/index.md` 不应重复 README 的首屏定位，只做“下一步去哪看”的导航。
- 如果需要目录级规划，先把四条路径写清楚，再展开更细的二级页面。
- 任何新链接都要能回到上一级导航，避免用户陷入单向深链。

### `T-035` 的验收口径建议

- 用户从 README 进入 docs 后，可以明确选到“开始使用 / 深入理解 / 贡献 / 维护”四条路径中的任意一条
- `docs/index.md` 不与 README、Example、Roadmap、Changelog、Contributing 重复职责
- 每条路径至少有 2 个推荐文档可点
- `T-035` 不需要重新定义 IA，只需按本方案落地

## 7. 当前推荐结论

对 `oh_my_skills` 当前阶段，推荐采用以下信息架构：

- `README` 作为首访第一层
- `docs/index.md` 作为 docs 单一入口
- `docs/1_prd`、`docs/2_architecture`、`docs/specs`、`docs/examples`、`docs/testing` 作为主题分区
- `Roadmap` / `Changelog` / `Contributing` 作为 docs 维护与协作的关键补充入口

这样可以让新访客、试用者和潜在贡献者都从同一个入口找到自己的路径，同时不破坏现有首访体验。
