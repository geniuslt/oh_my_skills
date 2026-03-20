---
oms:status: READY_FOR_DEV
---

# `oh_my_skills` 版本叙事结构方案

> **状态:** Draft
> **负责人:** PM
> **日期:** 2026-03-20
> **承接任务:** `T-038`
> **下游任务:** `T-039`

---

## 1. 目标

本方案用于定义 `Roadmap`、`Changelog`、`Release notes` 三类发布叙事资产的职责边界、目标读者和最小结构，避免它们与 `README`、`Example`、`Support` 或发布 gate 文档互相重叠。目标不是提前写完公开正文，而是为后续落地提供一套稳定的信息架构。

本次方案遵循两个原则：

- 对首次访问者，版本叙事是“增强信任”的第二层，不打断 `README -> Quick Start -> Example -> Support` 的首访主链路。
- 对持续使用者和潜在贡献者，版本叙事要回答“接下来会去哪里”“最近改了什么”“这次发布值不值得看”三个不同问题。

## 2. 三类资产的职责边界

| 资产 | 核心问题 | 主要受众 | 更新频率 | 不负责什么 |
|---|---|---|---|---|
| `ROADMAP.md` | 接下来项目会往哪里走 | 潜在采用者、贡献者、维护观察者 | 低频，按阶段更新 | 不记录细碎历史变更，不承担单次发布说明 |
| `CHANGELOG.md` | 仓库已经发生了哪些对外可见变化 | 已使用者、回访者、维护者 | 中高频，按变更持续累积 | 不承诺未来计划，不承担面向新访客的完整介绍 |
| `Release notes` | 这一次发布最值得关注什么 | 回访用户、关注发布的贡献者 | 按发布生成 | 不替代长期路线图，也不承担完整历史索引 |

### 边界说明

- `README` 负责首访解释层，只暴露这些资产的入口，不承担详细版本治理说明。
- `Example` 负责方法论和工作流理解，不承担版本历史或规划。
- `Support` 负责问题反馈与贡献入口，不承担版本总结。
- 发布 gate 文档负责“能不能发”的证据，不承担“发出去后怎么讲”的外部叙事。

## 3. 信息关系与用户路径

推荐的用户关系如下：

1. 首次访问者先通过 `README` 理解项目定位、Quick Start、Example 和 Support。
2. 若用户想判断项目是否持续维护，再从 `README` 或 docs 入口跳到 `ROADMAP.md`。
3. 若用户已在使用或准备升级，再看 `CHANGELOG.md` 了解历史变更。
4. 若用户关注某一轮公开发布，再从发布入口查看当次 `Release notes`。

对应的链接关系建议是：

- `README` 暴露 `Roadmap` 与 `Changelog` 入口
- `ROADMAP.md` 在顶部链接回 `README`，并链接 `CHANGELOG.md`
- `CHANGELOG.md` 在顶部链接 `ROADMAP.md`，并在每个版本段落中链接对应 `Release notes`
- `Release notes` 每期可回链 `CHANGELOG.md` 和相关 `ROADMAP` 项

## 4. 首版最小结构建议

### `ROADMAP.md`

建议包含以下章节：

1. 项目方向说明
2. 当前阶段 / 近期优先项
3. 后续增强项
4. 暂不承诺项
5. 与贡献、反馈和发布节奏的关系

内容口径：

- 以主题和方向为主，不写过细 issue 列表
- 使用 `Now / Next / Later` 或等价三段式
- 明确“规划不是承诺”，避免对时间作刚性保证

### `CHANGELOG.md`

建议包含以下章节：

1. 说明（遵循什么记录原则）
2. 最新版本
3. 历史版本列表
4. 变更分类

内容口径：

- 只记录对外可感知的仓库变化
- 推荐按 `Added / Changed / Fixed / Docs` 分组
- 尚未正式语义化版本化时，可先用日期或阶段编号组织

### `Release notes`

建议采用 `docs/releases/<release-id>.md` 或等价目录单篇存放。

每篇建议包含：

1. 本次发布摘要
2. 重点变化
3. 对使用者的影响
4. 已知限制 / 未解决项
5. 下一步关注方向

内容口径：

- 聚焦“这次为什么值得看”
- 可以引用 `CHANGELOG` 条目，但不重复整份历史
- 若当前发布仍有 blocker，则不生成对外 release notes 正式版

## 5. 与现有发布体系的协同规则

- `Gate A-E`、`release-smoke-checklist`、`release-acceptance-criteria` 继续负责发布判定，不由本方案改写。
- `ROADMAP.md` 和 `CHANGELOG.md` 可以作为“持续维护信号”的公开入口，但不能被表述为“发布 blocker 已解除”的证据。
- 在 Windows `T-040` 补验未完成前，允许先规划并落地入口文件，但不应制造“已完全 ready to release”的对外叙事错觉。

## 6. T-039 Handoff

`T-039` 落地时，建议最少创建以下资产：

| 文件 | 必要性 | 最小内容 |
|---|---|---|
| `ROADMAP.md` | 必须 | 项目方向、Now / Next / Later、非承诺声明、反馈入口 |
| `CHANGELOG.md` | 必须 | 记录原则、当前阶段/最新版本、按分类的变更条目 |
| `README.md` 入口更新 | 必须 | 在合适位置新增 `Roadmap` / `Changelog` 可见入口 |
| `docs/releases/` 或等价约定 | 可选 | 为后续 release notes 预留目录或命名约定 |

### T-039 的实现约束

- 优先先把 `ROADMAP.md` 与 `CHANGELOG.md` 做成一级可发现入口。
- 如果本轮不生成真实 `Release notes` 文件，也必须在结构上预留未来位置与命名规则。
- 不要在 `README` 首屏塞入过长的版本治理说明，避免稀释首访路径。
- `CHANGELOG.md` 只收录对外可感知的关键变化，不把内部任务流转逐条搬进去。

### T-039 的验收口径建议

- `ROADMAP.md` 与 `CHANGELOG.md` 已真实存在且可从 `README` 到达
- 两份文档的职责不重叠
- 当前发布 blocker 与 warning 口径未被误改
- 未来 `Release notes` 的存放位置和链接关系已被预留

## 7. 当前推荐结论

对 `oh_my_skills` 当前阶段，推荐采取以下策略：

- 先落地 `ROADMAP.md` 与 `CHANGELOG.md` 两个稳定入口
- 暂时只规划 `Release notes` 结构，不急着为尚未完全解除 blocker 的发布生成正式对外版本说明
- 待 `T-040` 完成后，再决定是否补第一篇正式 `Release notes`
