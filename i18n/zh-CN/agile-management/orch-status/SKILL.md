---
name: oms-orch-status
description: 作为 Orchestrator（主理人/领航员），基于 TASK_BOARD 生成当前 Sprint 的执行状态报告，并可选地执行看板梳理操作。负责统计任务进度、识别阻塞风险、分析执行趋势、生成可视化摘要和行动建议。在用户确认后，可直接执行看板调整（优先级变更、任务拆分、Backlog 增删、解除阻塞）。当用户需要查看项目状态、了解进度、检查阻塞、Sprint 回顾、任务统计、状态播报、进度汇报、调整看板、梳理任务、变更优先级，或提到 status、进展、看板状态、sprint report、怎么样了、进度如何、调整优先级、拆分任务、加个需求时激活。
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-status（状态播报与看板梳理）

读取 `TASK_BOARD.md`，向用户快速总结当前 Sprint 的项目进展情况。输出结构化的状态报告，包含进度总览、阻塞分析、执行趋势和行动建议。用户确认后，可直接执行看板调整操作。

> **前置条件**：项目已通过 `orch-init` 初始化，`TASK_BOARD.md` 中有活跃的 Sprint 任务列表。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 必须读取 `TASK_BOARD.md` 的**完整内容**（包括 Sprint 任务列表、Backlog、Handoff History）。
  2. 统计数据必须**精确**，不得估算或遗漏任务。
  3. 报告格式必须**结构化**，使用固定模板输出。
  4. 行动建议必须**基于数据**，不得凭空臆测。

---

## 进阶参考速查

以下详细模板和规则请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| 状态报告模板与可视化格式 | `references/report-templates.md` | Step 3 生成报告时 |
| 建议生成规则与风险识别 | `references/recommendation-rules.md` | Step 4 生成行动建议时 |

---

## 执行步骤

### Step 1: 读取看板

获取 `docs/master/TASK_BOARD.md` 的完整内容，识别：

1. **归档摘要** — 读取 TASK_BOARD 头部的归档摘要区，提取已归档的 Phase 范围（1~{N}）和归档任务总数（{X}）。如果无归档摘要则跳过此子步骤。
2. **当前活跃 Sprint** — 找到标记为 `IN PROGRESS` 的 Sprint 区块
3. **任务列表** — 提取所有任务行及其字段（ID、Task、Owner、Status、Priority、Dependencies、AC）
4. **Handoff History** — 获取最近的流转日志（最近 5-10 条）
5. **Backlog** — 检查待办池中的候选任务

### Step 2: 汇总统计

对当前 Sprint 的任务进行分类统计：

| 维度 | 统计内容 |
|------|---------|
| **按状态** | DONE / IN_PROGRESS / BLOCKED / TODO / DEFERRED 各多少项 |
| **按优先级** | P0 / P1 / P2 各多少项，其中未完成的分别是哪些 |
| **按 Owner** | 每个 Agent 负责多少项，完成多少项 |
| **完成率** | `DONE数 / (总数 - DEFERRED数)` × 100% |

额外分析：
- **阻塞任务**：列出每个 BLOCKED 任务的卡点原因和持续时间
- **长期 IN_PROGRESS**：标记超过 2 天仍为 IN_PROGRESS 的任务
- **依赖链风险**：检查是否有 TODO 任务的前置依赖仍未完成

### Step 3: 生成报告

参考 `references/report-templates.md` 选择合适的报告模板。标准报告格式：

```markdown
## Sprint 状态报告

**Sprint:** Phase {N} - {主题}
**报告日期:** {今天日期}
**完成率:** {X}% ({DONE数}/{活跃总数})
**历史归档:** Phase 1~{N}，共 {X} 个任务，详见 [archive/INDEX.md](docs/master/archive/INDEX.md)

---

### 进度总览

| 状态 | 数量 | 任务 |
|------|------|------|
| DONE | {X} | {T-XXX, T-YYY} |
| IN_PROGRESS | {Y} | {T-ZZZ (@Owner)} |
| BLOCKED | {Z} | {T-WWW (卡点简述)} |
| TODO | {W} | {T-VVV} |

### 进度条

{完成率可视化 — 使用文本进度条}

### 最新动态

{归纳 Handoff History 最近 3-5 条关键事件}

### 风险与阻塞

{列出需要关注的风险项，如无则写「当前无阻塞风险」}

### 建议下一步

{基于数据分析的 2-4 条行动建议}
```

### Step 4: 生成行动建议

参考 `references/recommendation-rules.md` 生成数据驱动的建议。基本规则：

1. **有 BLOCKED 任务** → 建议优先解除阻塞
2. **有长期 IN_PROGRESS** → 建议检查进度或拆分任务
3. **完成率 > 80%** → 建议准备 Sprint 切换（`oms-orch-sprint-start`）
4. **P0 任务未开始** → 建议立即分发（`oms-orch-dispatch`）
5. **Backlog 中有就绪任务** → 如当前 Sprint 容量允许，建议提拔
6. **用户请求历史对比** → 读取 `archive/INDEX.md` 定位目标 Phase，然后加载对应 `archive/phase_{N}.md` 获取历史数据。始终标注数据来源（如「来源: archive/phase_3.md」），使用户明确该数据来自冷区归档而非热区看板。

### Step 5: 看板梳理（可选，需用户确认）

> 本步骤仅在用户主动要求调整看板时执行，或在 Step 4 的建议中提出具体调整方案后用户确认时执行。如果用户只是查看状态，到 Step 4 即可结束。

根据 Step 4 的分析结果或用户的具体指令，执行以下看板操作：

| 操作类型 | 说明 | 修改目标 |
|----------|------|----------|
| **调整优先级** | 变更任务的 Priority 字段（P0/P1/P2） | TASK_BOARD 任务行 |
| **拆分任务** | 将过大任务拆为子任务（T-XXXa, T-XXXb），保留原任务 ID 前缀 | TASK_BOARD 新增行 |
| **追加 Backlog** | 向 Backlog 区追加新发现的需求或技术债务 | TASK_BOARD Backlog 段 |
| **解除阻塞** | 将 BLOCKED 任务状态改为 TODO（阻塞原因已解决时） | TASK_BOARD Status 字段 |
| **调整依赖** | 修正任务间的 Dependencies 关系 | TASK_BOARD Dependencies 字段 |
| **DEFERRED 延期** | 将非紧急任务标记为 DEFERRED | TASK_BOARD Status 字段 |

**操作规则：**
- 每次操作前，先向用户展示变更预览（改前 → 改后），用户确认后才写入
- 修改完成后，在 Handoff History 中追加一条记录：`[看板梳理] {操作摘要}`
- 禁止删除已有任务，只能标记为 DEFERRED
- 拆分任务时，新子任务的 Owner 和 Priority 继承原任务
- **看板梳理仅作用于热区。** `archive/` 下的归档文件为只读，不可通过 orch-status 修改。

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: Phase 4 中期状态查询

```
Step 2 统计结果:
- DONE: 4 项 (T-021a, T-021b, T-021c, T-021d)
- IN_PROGRESS: 1 项 (T-021e @Skills Engineer)
- TODO: 4 项 (T-011, T-012, T-013, T-014)
- 完成率: 44% (4/9)

Step 3 报告输出:
## Sprint 状态报告

**Sprint:** Phase 4 - 技能生态扩展 & 全量升级推广
**报告日期:** 2026-03-16
**完成率:** 44% (4/9)

### 进度总览

| 状态 | 数量 | 任务 |
|------|------|------|
| DONE | 4 | T-021a, T-021b, T-021c, T-021d |
| IN_PROGRESS | 1 | T-021e (@Skills Engineer) |
| TODO | 4 | T-011, T-012, T-013, T-014 |

### 进度条
[████████░░░░░░░░░░] 44%

### 最新动态
- T-021d 第 4 批脚手架+社区 Skill 升级完成
- T-021e 第 5 批轻量 Orch Skill 正在执行中

### 建议下一步
- T-021e 即将完成，建议准备分发 T-011 (api-design)
- T-011~T-014 均为 TODO，建议按 P1 > P2 顺序分发
```

**场景**: 用户要求调整优先级并追加需求（Step 5）

```
用户: T-013 优先级应该提到 P0，另外加一个需求到 Backlog：支持导出 PDF 报告

Step 5 变更预览:
1. T-013: Priority P1 → P0
2. Backlog 新增: T-041 「支持导出 PDF 报告」Priority P2

确认后写入 TASK_BOARD，并追加 Handoff History:
- 2026-03-24 [看板梳理] T-013 提升至 P0；新增 Backlog T-041
```

### 反向范例 (Don't)

```
错误: 只输出「项目进展顺利，大部分任务已完成」
原因: 缺乏具体数据，用户无法判断实际进度和风险

错误: 统计时遗漏了 DEFERRED 状态的任务
原因: 导致完成率计算失真，可能给用户错误的进度预期

错误: 建议写成「继续努力」「加油完成」
原因: 行动建议必须具体可操作，指向明确的下一步动作和对应 Skill

错误: 不读 Handoff History 就生成报告
原因: 缺失最新动态信息，报告只有数字没有上下文，用户需要额外询问

错误: 用户只是查看状态，却自动执行看板修改
原因: Step 5 是可选步骤，必须用户明确要求或确认后才能执行写操作
```
