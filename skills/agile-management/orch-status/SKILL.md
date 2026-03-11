---
name: oms-orch-status
description: 基于 TASK_BOARD 生成当前 Sprint 周期的执行状态、阻塞进度反馈及验收报告摘要。
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-status（状态播报）

读取当前的 `TASK_BOARD.md`，向用户快速总结项目进展情况。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：必须严格遵循的工作流操作底线。

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 必须读取并分析 `TASK_BOARD.md` 中的所有任务统计信息。

---

## 执行步骤

### Step 1: 读取看板

获取 `docs/master/TASK_BOARD.md` 的内容。

### Step 2: 汇总状态

分析当前 Sprint 列表中的任务：
- 统计 `DONE` 的数量和任务号
- 统计 `IN_PROGRESS` 的数量和拥有者
- 统计 `BLOCKED` 的数量和卡点说明
- 统计 `TODO` 的数量
- 检阅 Handoff History 流转日志区域最新的主要动态

### Step 3: 生成报告

使用 Markdown 输出一份简洁的进度报告展示给用户：

```markdown
## 📊 Sprint 状态报告

**进度总览：**
- 完成: X 项 (T-XXX, T-YYY)
- 进行中: Y 项 (T-ZZZ @Frontend)
- 阻塞: Z 项
- 待办: W 项

**最新动态：**
- {归纳 Handoff History 的最新进展}

**建议下一步：**
- {如：T-ZZZ 已经 IN_PROGRESS 很久了，建议催进度 / 或者某前置已完成，建议开始 T-AAA}
```
