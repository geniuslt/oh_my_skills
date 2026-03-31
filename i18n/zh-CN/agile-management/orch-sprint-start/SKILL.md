---
name: oms-orch-sprint-start
description: 作为 Orchestrator（主理人/领航员），收尾当前 Sprint 并启动新迭代。负责扫描结案、归档已完成任务、结转未完成任务、从 Backlog 汲取新任务、更新 Sprint 元数据和流转日志。当用户需要切换 Sprint、结束当前阶段、开启新迭代、归档任务、Sprint 轮转、阶段收尾、里程碑切换，或提到 sprint start、新阶段、迭代切换、phase rollover 时激活。
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-sprint-start（阶段迭代）

收尾当前 Sprint 并启动新迭代。对 `TASK_BOARD.md` 中已完成的任务进行归档封存，将未完成任务平滑结转到新 Sprint，并从 Backlog 中提拔新任务，确保项目持续推进。

> **前置条件**：项目已通过 `orch-init` 初始化，`TASK_BOARD.md` 中有可操作的 Sprint 任务列表。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 切换 Sprint 时，未完成任务（TODO / IN_PROGRESS / BLOCKED）**必须平滑结转**，不得遗漏。
  2. 已完成任务的归档**必须保留完整历史信息**（ID、Owner、完成日期、备注）。
  3. 更新 Sprint 标题与时间戳时，**必须遵循既定命名格式**。
  4. 操作前**必须先读取 TASK_BOARD.md 完整内容**，确认当前状态。

---

## 进阶参考速查

以下详细模板和检查清单请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| 归档模板与结转规则 | `references/archive-and-carryover.md` | Step 2-3 归档和结转任务时 |
| 归档外迁操作模板 | `references/archive-and-carryover.md` § 5-8 | Step 2.5 Phase 外迁至冷区时 |
| Sprint 切换检查清单 | `references/sprint-switch-checklist.md` | Step 5 最终检查时 |
| 归档契约（只读） | `docs/specs/system_interfaces.md` § 11 | 参考：`[ArchivePhase]` 操作序列 |

---

## 执行步骤

### Step 1: 扫描结案

读取 `docs/master/TASK_BOARD.md`，分析当前 Sprint 状态：

1. **统计各状态任务数量**：DONE / IN_PROGRESS / BLOCKED / TODO / DEFERRED
2. **确认结案条件**：
   - 是否有 P0 任务仍为 IN_PROGRESS 或 BLOCKED？（如有，警告用户）
   - 是否有需要用户决策才能结转的 BLOCKED 任务？
3. **输出扫描摘要**给用户确认后再继续

### Step 2: 归档已完成任务

参考 `references/archive-and-carryover.md` 获取完整归档模板。

1. 将当前 Sprint 区域**转为归档格式**：
   - 标题前添加删除线 `~~Phase N - 标题~~`
   - 追加归档状态标记 `DONE — {归档日期}`
   - 添加归档摘要区块（完成数/总数、阻塞数、归档日期）
   - 添加遗留任务说明
2. 编写「完成内容」小节，概述本 Sprint 的关键产出（3-6 条）
3. 如有关键决策，保留「关键决策」小节
4. 将 DONE 状态的任务行移入底部的 `## Completed Tasks` 表格

### Step 2.5: 归档外迁（Phase 迁移至冷区）

当 TASK_BOARD 中存在已完成的 Phase 段落（标记为 `✅ DONE`）时，在创建新 Sprint 之前将其迁移至 `docs/master/archive/`。详细模板参考 `references/archive-and-carryover.md` § 5-8。

> **触发条件**：TASK_BOARD 中有一个或多个 Phase 的所有活跃任务均为 DONE。
> **契约对齐**：对应 `system_interfaces.md` § 11.1 的 `[ArchivePhase]`。

**Step 2.5.1 — 创建 `archive/phase_{N}.md`**
1. 从 TASK_BOARD 中提取已完成 Phase 的完整段落（从标题到下一个 `---` 分隔符前）
2. 提取 Completed Tasks 表格中属于该 Phase 的行
3. 提取 Handoff History 中属于该 Phase 时间范围的日期段落（参见 references 中的 `[HandoffHistorySplit]` 规则）
4. 按 `[ArchiveFileTemplate]` 格式组装为独立文件 — 文件必须可独立阅读

**Step 2.5.2 — 更新 `archive/INDEX.md`**
1. 追加一行：`| Phase {N} | {主题} | {时间范围} | {完成数}/{总数} | [phase_{N}.md](phase_{N}.md) |`
2. 如 `INDEX.md` 不存在，先按 `[ArchiveIndexTemplate]` 表头创建

**Step 2.5.3 — 从 TASK_BOARD 中删除**
1. 删除已归档 Phase 的完整段落（标题 + 摘要 + 决策 + 任务行）
2. 删除 Completed Tasks 表格中属于该 Phase 的行
3. 删除已迁移的 Handoff History 日期段落
4. 更新归档摘要区域：`> Phase 1~{N} 已归档封存（共 {X} 个任务），详见 [归档索引](archive/INDEX.md)。`

**Step 2.5.4 — 零丢失校验**
1. 确认：归档文件中的任务 ID 集合 = 从 TASK_BOARD 中移除的任务 ID 集合
2. 确认：归档文件中的 Handoff 日期段落数 = 从 TASK_BOARD 中移除的日期段落数
3. 如校验失败，暂停并报告差异，不继续后续步骤

### Step 3: 结转未完成任务

参考 `references/archive-and-carryover.md` 获取结转规则。

1. **必须结转的状态**：TODO、IN_PROGRESS、BLOCKED
2. **可选结转的状态**：DEFERRED（需用户确认是否继续激活）
3. 结转时在归档摘要中注明：`遗留任务: {列出结转任务 ID}`
4. 结转的任务在新 Sprint 中**保持原有 Status 不变**

### Step 4: 从 Backlog 汲取新任务

1. 检查 `## Backlog` 表格中是否有可提拔的任务
2. **优先级排序**：按 Priority 排序，P0 > P1 > P2 > P3
3. **依赖检查**：确认前置依赖是否已满足
4. 将用户指定或高优先级的任务移入新 Sprint，Status 设为 `TODO`
5. 如用户未指定，列出候选任务请用户选择

### Step 5: 创建新 Sprint 区块并更新元数据

1. 创建新 Sprint 区块，格式严格遵循既定模板：

```markdown
## Current Sprint: Phase {N+1} - {Sprint 主题} IN PROGRESS

> **目标:** {1-2 句描述本期目标}
> **策略:** {执行策略概述}
> **启动日期:** {今天日期}
```

2. 创建新 Sprint 任务列表表格（含结转 + 新增任务）
3. 在 `## Handoff History` 追加 Sprint 切换日志：

```markdown
### {今天日期}
- **[Sprint 切换]** Phase {N} 全部竣工（{完成数}/{总活跃数} 活跃任务完成），归档封存。Phase {N+1}「{Sprint 主题}」启动！
- **[Backlog → Sprint]** {列出从 Backlog 提拔的任务}
- {其他结转说明}
```

4. 参考 `references/sprint-switch-checklist.md` 进行最终检查

### Step 6: 向用户通报结果

输出一份结构化的切换报告：

```markdown
## Sprint 切换报告

**归档:** Phase {N} — 完成 {X}/{Y} 项任务
**结转:** {M} 项未完成任务已结转
**新增:** 从 Backlog 提拔 {K} 项
**新 Sprint:** Phase {N+1}「{主题}」已启动

### 新 Sprint 活动任务
| ID | Task | Status | Priority |
|----|------|--------|----------|
| ... | ... | ... | ... |

> 请授权 `oms:dispatch` 开始分发任务。
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: Phase 3 完成，切换到 Phase 4

```
Step 1 扫描结果:
- DONE: 9 项（T-008 ~ T-020 中的 9 个活跃任务）
- DEFERRED: 4 项（T-011 ~ T-014）
- IN_PROGRESS: 0 项
- BLOCKED: 0 项
→ 结案条件满足，无 P0 阻塞

Step 2 归档输出:
## ~~Phase 3 - 标准化提效 & 最佳实践沉淀~~ DONE — 2026-03-13

> **归档摘要:** 完成 9/9 个活跃任务 | 0 个阻塞 | 4 个 DEFERRED 结转至 Phase 4 | 2026-03-13 归档
> **遗留任务:** T-011 ~ T-014（DEFERRED，结转至 Phase 4）

### 完成内容
- 业界最佳实践调研（Cursor Rules、GitHub Copilot、Claude Code、Gemini）
- 全量 Skill 重构（YAML globs、技术栈门槛、Few-Shot 范例）
...

Step 5 新 Sprint 区块:
## Current Sprint: Phase 4 - 技能生态扩展 & 全量升级推广 IN PROGRESS
> **目标:** 激活 Phase 3 暂缓的新增 Skill，同时推广 Skill-Creator 升级流程
> **启动日期:** 2026-03-13

Step 5 流转日志:
### 2026-03-13
- **[Sprint 切换]** Phase 3 全部竣工（9/9 活跃任务完成），归档封存。Phase 4 启动！
- **[Backlog → Sprint]** B-007 提拔为 T-021，T-011~T-014 从 DEFERRED 恢复为 TODO
```

### 反向范例 (Don't)

```
错误: 有 P0 任务仍为 IN_PROGRESS 时直接切换 Sprint
原因: 可能丢失正在执行中的重要工作上下文，应先确认完成或显式结转

错误: 归档时只写「Phase 3 完成」，不列具体完成内容
原因: 失去历史追溯能力，无法快速回顾每个阶段的关键产出

错误: 结转时将 DEFERRED 任务自动激活为 TODO 而不询问用户
原因: DEFERRED 可能有暂缓原因尚未消除，需用户确认是否恢复

错误: 新 Sprint 区块不写目标和策略，直接放任务表格
原因: 缺乏方向性指引，后续 dispatch 时无法对齐优先级和执行策略
```
