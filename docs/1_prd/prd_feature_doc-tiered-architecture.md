# 文档分层架构 (Doc Tiered Architecture) Lean PRD

> **状态:** Draft
> **负责人:** PM
> **日期:** 2026-03-27
> **关联愿景:** docs/0_discovery/vision_feature_doc-tiered-architecture.md

---

## 1. 核心目标 (Objective & Value)

- **问题 (Problem)**: 在多迭代 AI 协作项目中，TASK_BOARD 和 Handoff History 随迭代持续膨胀（当前 324 行），其中 ~80% 的内容是已归档的历史信息。人类阅读时信噪比低，Agent 每次加载浪费大量 token 在无关上下文上，且所有信息仅按时间单轴组织，缺乏主题视角。
- **价值主张 (Value Proposition)**: 通过冷热分层 + 归档索引，让 TASK_BOARD 热区始终精简可控，同时确保所有历史信息零丢失、2 步可达。
- **关键假设 (Key Assumptions)**:
  1. Sprint 轮转是归档的最佳触发时机 — 自然的阶段边界，无需复杂判断逻辑
  2. 按 Phase 整体归档的粒度足够 — 不需要更细粒度的逐条归档

## 2. 核心受众 (Target Personas)

### Persona 1: 项目主理人（人类）
- **背景**: 使用 oh_my_skills 管理多迭代 AI 协作项目的工程师
- **核心需求**: 快速了解当前迭代状态，不被历史信息干扰
- **痛点**: 打开 TASK_BOARD 时需要跳过大量已归档的 Phase 信息才能找到当前内容
- **成功标志**: TASK_BOARD 打开即聚焦当前迭代，历史需要时随时可查

### Persona 2: AI Agent（Orchestrator / Skills Engineer 等）
- **背景**: 执行任务分发、状态读取、验收回写等操作的 Agent 角色
- **核心需求**: 用最少的 token 获取当前任务相关上下文
- **痛点**: 每次加载完整 TASK_BOARD 消耗大量上下文窗口，挤占推理空间
- **成功标志**: 默认只加载热区，token 消耗降低 50%+

## 3. 用户故事地图核心骨架 (Story Mapping Backbone)

```
[Sprint 轮转归档]       →    [日常文档读写]       →    [历史追溯查询]
       |                           |                          |
  US-001 自动归档             US-004 按需加载            US-003 归档索引
  US-002 自包含归档           US-005 平滑迁移
```

## 4. 功能需求 (Functional Requirements)

### FR-001: Sprint 轮转自动归档
- **描述**: `orch-sprint-start` 执行 Sprint 轮转时，将已完成 Phase 的任务表、Handoff History、关键决策移入独立归档文件
- **触发条件**: Orchestrator 执行 Sprint 轮转（Phase 标记为 DONE）
- **输入/输出**: 当前 TASK_BOARD → 归档文件 `docs/master/archive/phase_{N}.md` + 瘦身后的 TASK_BOARD
- **优先级**: Must
- **关联 User Story**: US-001

### FR-002: 自包含归档文件
- **描述**: 每个归档文件包含该 Phase 的完整信息（任务表 + Handoff History + 关键决策 + 元数据），可独立阅读
- **触发条件**: 归档操作执行时自动生成
- **输入/输出**: Phase 原始内容 → 结构化的独立 Markdown 文件
- **优先级**: Must
- **关联 User Story**: US-002

### FR-003: 归档索引
- **描述**: 维护一个轻量索引文件 `docs/master/archive/INDEX.md`，每个已归档 Phase 占一行摘要 + 链接
- **触发条件**: 每次归档后自动追加索引条目
- **输入/输出**: 归档元数据 → 索引条目（Phase 编号、时间范围、任务数、链接）
- **优先级**: Must
- **关联 User Story**: US-003

### FR-004: TASK_BOARD 热区模板
- **描述**: 重新定义 TASK_BOARD 的格式，仅保留：元信息头 + 当前 Sprint + Backlog + 最近归档摘要（单行引用）
- **触发条件**: 首次迁移时重构，后续 Sprint 轮转时维持
- **输入/输出**: N/A（格式规范）
- **优先级**: Must
- **关联 User Story**: US-001, US-004

### FR-005: 首次迁移
- **描述**: 将现有 TASK_BOARD 的 Phase 1-5 内容一次性迁移到归档文件，生成索引，瘦身热区
- **触发条件**: 一次性操作
- **输入/输出**: 当前 324 行 TASK_BOARD → 5 个归档文件 + 索引 + ~80-100 行热区 TASK_BOARD
- **优先级**: Must
- **关联 User Story**: US-005

## 5. 非功能需求 (Non-Functional Requirements)

| 类别 | 要求 | 指标 |
|------|------|------|
| 完整性 | 归档过程零信息丢失 | 归档文件 + 热区 = 迁移前完整内容 |
| 可维护性 | 纯 Markdown + 目录结构 | 不引入任何外部工具依赖 |
| 可追溯性 | 任何历史信息 2 步可达 | 索引 → 详情 |
| 兼容性 | 不改变现有 TASK_BOARD 格式语法 | 只改变内容范围和存放位置 |

## 6. 成功指标 (Success Metrics / KPIs)

| 指标 | 当前基线 | 目标值 | 衡量方式 |
|------|---------|--------|---------|
| TASK_BOARD 热区行数 | 324 行（持续增长） | ≤ 100 行（稳定不增长） | `wc -l TASK_BOARD.md` |
| Agent 加载项目管理文档 token | ~12,800 tokens | ≤ 6,000 tokens（↓50%+） | token 计数工具 |
| 历史追溯步数 | 无法快速定位（需滚动翻找） | ≤ 2 步（索引 → 详情） | 操作步骤计数 |
| 信息丢失量 | N/A | 0 | 归档前后内容比对 |

## 7. 绝对不做 (Out-of-Scope / Non-Goals)

- ❌ **绝对不做**: Epic/Feature 主题聚合 — 原因: 属于主题轴改造，复杂度高，放入 Release 2 单独规划
- ❌ **绝对不做**: memory 分层改造 — 原因: memory 体系独立于 TASK_BOARD，需单独评估方案
- ❌ **绝对不做**: 智能分层算法 — 原因: MVP 用 Sprint 轮转作为触发即可，不需要基于访问频率的动态判断
- ❌ **绝对不做**: 自动删除任何历史信息 — 原因: 零丢失是底线
- ⏳ **后续考虑**: 温区（Warm）层级 — 计划: 观察 Hot/Cold 二层是否足够，不足时再引入

## 8. 风险评估 (Risk Assessment)

| 风险 | 影响 | 可能性 | 缓解措施 |
|------|------|--------|---------|
| 归档后 Agent 遗漏重要历史上下文 | 中 | 中 | TASK_BOARD 热区保留最近归档 Phase 的单行摘要 + 索引链接，Agent 可按需加载 |
| 首次迁移过程中信息遗漏或格式错乱 | 高 | 低 | T-045 专项验证，逐行比对迁移前后内容 |
| 改造后的 `orch-sprint-start` 与现有流程不兼容 | 中 | 低 | 先完成迁移（T-042）验证格式可行，再固化到 Skill（T-043） |
| 归档文件随项目增长也变多，索引膨胀 | 低 | 低 | 索引每 Phase 仅一行，即使 20 个 Phase 也只有 ~25 行 |
