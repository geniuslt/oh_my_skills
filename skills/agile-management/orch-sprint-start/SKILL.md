---
name: oms-orch-sprint-start
description: 收尾当前开发阶段，归档 TASK_BOARD 历史日志，启动新的 Sprint 迭代开发。
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-sprint-start（阶段迭代）

用来收尾当前的 Sprint 或里程碑阶段，对 `TASK_BOARD.md` 进行存档转移并开启下一个 Sprint。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：必须严格遵循的工作流操作底线。

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 确保在开启新阶段时，未完成任务（TODO/IN_PROGRESS/BLOCKED）必须平滑结转。
  2. 确保更新 Sprint 标题与相关的时间戳节点。

---

## 执行步骤

### Step 1: 扫描结案

检查 `docs/master/TASK_BOARD.md`：
- 列出本周/本阶段打上 `DONE` 标签的任务。
- 确认这些任务对应的前景是否满足预期。

### Step 2: 归档已完成任务

1. 将当前 Sprint 表格中状态为 `DONE` 的任务行，剪切（移动）到其下方的 `## Completed Tasks (历史归档)` 区段或专门的历史表中。
2. 保持 `TODO`, `IN_PROGRESS`, `BLOCKED` 的任务留在当前活动的 Sprint 表格中，不要遗漏。

### Step 3: 从 Backlog 汲取新任务

1. 从 `## 🧊 Backlog (积压与暂缓)` 表格中，挑选由用户指定或者高优先级的任务。
2. 将这些任务行移动（剪切）到上方活动的 Sprint 表格中，状态设为 `TODO`。

### Step 4: 更新标题及元数据

1. 将 `## 🏃‍♂️ 正在执行的 Sprint` 的序号加1，或者更新日期范围。
2. 在底部的 `## 流转记录` (Handoff History) 中写入本次迭代总结的日志：

```markdown
### {今天日期}
- **[Sprint Rollover]** 结束了 Sprint X。已完成任务 N 项 ({T-XXX, T-YYY})。结转遗留任务 M 项。从 Backlog 提拔了 K 项进入新 Sprint。
```

### Step 5: 向用户通报结果

输出告知用户的报告：
- 表明归档了哪些任务。
- 列出新的 Sprint 包含了哪些活动任务。
- 请求进行新的 `oms:dispatch` 授权。
