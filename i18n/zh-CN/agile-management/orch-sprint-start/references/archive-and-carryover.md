# 归档模板与结转规则

本文件为 `oms-orch-sprint-start` Skill 的参考资料，在 Step 2（归档已完成任务）和 Step 3（结转未完成任务）时加载使用。

---

## 1. Sprint 归档模板

将已完成的 Sprint 区块改写为以下格式：

```markdown
## ~~Phase {N} - {Sprint 主题}~~ DONE — {归档日期}

> **归档摘要:** 完成 {完成数}/{活跃总数} 个任务 | {阻塞数} 个阻塞 | {DEFERRED 数} 个 DEFERRED 结转至 Phase {N+1} | {归档日期} 归档
> **遗留任务:** {列出结转任务 ID 和状态}（如无则写「无」）

### 完成内容
- {关键产出 1 — 用一句话概述}
- {关键产出 2}
- {关键产出 3}
...（控制在 3-6 条）

### 关键决策（如有）
| 日期 | 决策 | 原因 |
|------|------|------|
| {日期} | {决策内容} | {决策原因} |
```

### 归档摘要字段说明

| 字段 | 计算方式 | 示例 |
|------|---------|------|
| 完成数 | 当前 Sprint 中 Status = DONE 的任务总数 | 9 |
| 活跃总数 | 当前 Sprint 中排除 DEFERRED 的任务总数 | 9 |
| 阻塞数 | 当前 Sprint 中 Status = BLOCKED 的任务总数 | 0 |
| DEFERRED 数 | 当前 Sprint 中 Status = DEFERRED 的任务总数 | 4 |
| 归档日期 | 执行归档的日期 | 2026-03-13 |

### 完成内容编写规则

1. **聚焦产出而非过程** — 写「完成了什么」而非「做了什么步骤」
2. **按主题归类** — 相关任务合并为一条（如 3 个 Skill 升级合并为一条）
3. **控制条目数** — 3-6 条为宜，过多说明粒度太细
4. **包含关键数据** — 如有具体数字（通过率、文件数等）应包含

---

## 2. Completed Tasks 表格模板

将 DONE 状态的任务行移入底部的 `## Completed Tasks` 表格：

```markdown
## Completed Tasks

| ID | Task | Owner | Completed | Notes |
|----|------|-------|-----------|-------|
| {ID} | {任务名称} | {Owner} | {完成日期} | {简要备注} |
```

### 表格字段说明

| 字段 | 来源 | 说明 |
|------|------|------|
| ID | Sprint 任务列表的 ID | 保持原始 ID 不变 |
| Task | Sprint 任务列表的 Task | 可适当精简名称 |
| Owner | Sprint 任务列表的 Owner | 保持原始 Owner |
| Completed | 任务实际完成日期 | 从 Handoff History 中查找 |
| Notes | 归纳关键成果 | 1 句话概述产出（如：「3 个 references/ + Eval 100%」） |

---

## 3. 任务结转规则

### 结转状态矩阵

| 原状态 | 结转行为 | 新 Sprint 中的状态 | 是否需要用户确认 |
|--------|---------|-------------------|----------------|
| `TODO` | **自动结转** | `TODO` | 否 |
| `IN_PROGRESS` | **自动结转** + 警告 | `IN_PROGRESS` | 否，但需在报告中标注 |
| `BLOCKED` | **自动结转** + 标注卡点 | `BLOCKED` | 是 — 需确认卡点是否仍然存在 |
| `DEFERRED` | **需用户确认** | `TODO` 或保持 `DEFERRED` | 是 — 需确认暂缓原因是否消除 |
| `DONE` | **归档，不结转** | — | 否 |

### 结转注意事项

1. **IN_PROGRESS 任务**：结转时应在 Handoff History 中记录「结转原因」，避免信息断裂
2. **BLOCKED 任务**：结转时必须保留并更新卡点说明，检查阻塞条件是否发生变化
3. **DEFERRED 任务**：
   - 如果暂缓原因已消除 → 恢复为 `TODO`
   - 如果暂缓原因仍在 → 保持 `DEFERRED` 或移入 Backlog
   - 如果已不再需要 → 移除并在 Handoff History 记录

### 结转日志模板

在 Handoff History 中记录结转详情：

```markdown
### {今天日期}
- **[Sprint 切换]** Phase {N} 竣工（{完成数}/{活跃数} 活跃任务完成），归档封存。Phase {N+1}「{主题}」启动！
- **[结转]** {M} 项任务结转至 Phase {N+1}：{T-XXX (STATUS), T-YYY (STATUS)}
- **[Backlog → Sprint]** {从 Backlog 提拔的任务说明}
- **[DEFERRED 处置]** {T-ZZZ 暂缓原因已消除，恢复为 TODO / T-WWW 移入 Backlog}
```

---

## 4. 新 Sprint 区块模板

```markdown
## Current Sprint: Phase {N+1} - {Sprint 主题} IN PROGRESS

> **目标:** {1-2 句描述本期目标}
> **策略:** {执行策略概述}
> **启动日期:** {今天日期}

### 关键决策

| 日期 | 决策 | 原因 |
|------|------|------|
| {今天日期} | {初始决策} | {原因} |

---

### Sprint {N+1} 任务列表

| ID | Task | Owner | Status | Priority | Dependencies | AC |
|----|------|-------|--------|----------|--------------|-----|
| {结转任务} | ... | ... | {保持原状态} | ... | ... | ... |
| {新增任务} | ... | ... | TODO | ... | ... | ... |
```

### Sprint 命名规则

- 格式：`Phase {递增数字} - {主题关键词}`
- 主题应反映本期的核心目标（如：「质量加固 & 生态扩展」「标准化提效」）
- 避免过于笼统的主题（如：「继续开发」「第二期」）

---

## 5. 归档外迁 — 归档文件创建模板

> 对齐 `system_interfaces.md` § 11.4 的 `[ArchiveFileTemplate]`。

创建 `docs/master/archive/phase_{N}.md`，结构如下：

```markdown
# Phase {N} 归档 — {Phase 主题}

> **状态:** ARCHIVED
> **时间范围:** {开始日期} ~ {结束日期}
> **完成任务:** {X}/{Y} 个
> **归档日期:** {归档执行日期}

---

## Sprint 目标与策略

> **目标:** {原 Sprint 目标}
> **策略:** {原 Sprint 策略}

---

## 关键决策

| 日期 | 决策 | 原因 |
|------|------|------|

---

## 任务列表

| ID | Task | Owner | Completed | Notes |
|----|------|-------|-----------|-------|

---

## Handoff History

### {日期}
- {该 Phase 期间的 Handoff 记录}
```

### 内容填充规则

1. **任务列表**：包含该 Phase 的所有任务（DONE + 结转的），非仅完成任务
2. **关键决策**：从 Phase 段落中复制；如无则写「（无）」
3. **Handoff History**：仅包含该 Phase 时间范围内的日期段落
4. **自包含**：文件必须脱离 TASK_BOARD 上下文即可独立阅读

---

## 6. 归档外迁 — INDEX.md 更新模板

> 对齐 `system_interfaces.md` § 11.5 的 `[ArchiveIndexTemplate]`。

如 `docs/master/archive/INDEX.md` 不存在，先创建：

```markdown
# 归档索引 — Task Board Archive

> 每个已归档 Phase 占一行。详细内容点击链接查阅。

| Phase | 主题 | 时间范围 | 任务完成 | 链接 |
|-------|------|---------|---------|------|
```

每次归档追加一行：

```
| Phase {N} | {主题} | {开始日期} ~ {结束日期} | {完成数}/{总数} | [phase_{N}.md](phase_{N}.md) |
```

---

## 7. 归档外迁 — TASK_BOARD 瘦身规则

> 对齐 `system_interfaces.md` § 11.6 的 `[HotZoneTaskBoardTemplate]`。

归档后，TASK_BOARD 热区仅保留：

1. **归档摘要区域** — 一行 blockquote，链接到 `archive/INDEX.md`
2. **当前 Sprint** — 活跃 Sprint 段落及任务表
3. **Backlog** — 未排期的未来任务
4. **Handoff History** — 仅当前 Sprint 起始后的记录

### 删除清单

| 需删除的内容 | 范围 |
|-------------|------|
| 已归档 Phase 段落 | 标题 + 摘要 + 决策 + 任务行 |
| Completed Tasks 行 | 仅属于已归档 Phase 的行 |
| Handoff History 段落 | 属于已归档 Phase 时间范围的日期段落 |

### 归档摘要更新

每次归档后更新摘要区域：

```markdown
## 归档摘要

> Phase 1~{N} 已归档封存（共 {X} 个任务），详见 [归档索引](archive/INDEX.md)。
```

---

## 8. 零丢失校验与 Handoff History 切割

> 对齐 `[ArchivePhase]` Step 2.5.4 及 § 11.2 的 `[HandoffHistorySplit]`。

### 零丢失校验步骤

1. **任务 ID 校验**：收集写入 `phase_{N}.md` 的所有任务 ID → 与从 TASK_BOARD 中移除的任务 ID 比对 → 集合必须相等
2. **Handoff 日期段落校验**：统计归档文件中 `### YYYY-MM-DD` 段落数 → 必须等于从 TASK_BOARD 中移除的段落数
3. **索引行校验**：确认 `INDEX.md` 已新增 `Phase {N}` 对应行
4. 任一校验失败 → 暂停，报告差异，不继续执行 Step 3

### Handoff History 归属判定规则

> 对齐 `system_interfaces.md` § 11.2 的 `[HandoffHistorySplit]`。

| 场景 | 归属 | 操作 |
|------|------|------|
| 日期段落在 Phase N 的时间范围内 | Phase N | 迁入 `phase_{N}.md`，从 TASK_BOARD 删除 |
| 日期段落在当前 Sprint 启动日期之后 | 当前 Sprint | 保留在 TASK_BOARD 热区 |
| 日期段落跨 Phase 边界（如 Sprint 切换记录） | 两个 Phase | 同时写入两个归档文件，从 TASK_BOARD 删除 |
