# Eval-3: Blocked Task Dispatch (with_skill)

> **Skill:** oms-orch-dispatch
> **Prompt:** "把 T-103（用户订单查询 API）分发给 backend 角色。这个任务依赖 T-102（Login API）。"
> **Date:** 2026-03-24

---

## Execution Transcript

### Step 1: 读取上下文

**Action:** 读取 `docs/master/TASK_BOARD.md`，定位 T-103 及其依赖关系。

**TASK_BOARD 当前状态：**

| ID | 任务名称 | 角色 | Status | 优先级 | Dependencies | AC |
|----|---------|------|--------|--------|-------------|-----|
| T-101 | 数据库架构设计 | backend | DONE | P0 | - | 完成 PostgreSQL Schema |
| T-102 | 开发 Login API | backend | IN_PROGRESS | P0 | T-101 | POST /api/v1/auth/login 返回 JWT |
| T-103 | 用户订单查询 API | backend | TODO | P1 | T-102 | GET /api/v1/orders 查询用户订单 |

**分析 T-103 的依赖链：**

- T-103 依赖 T-102
- T-102 当前状态：**IN_PROGRESS**（非 DONE）

> **依赖检查结果：未通过。T-102 尚未完成。**

---

### Step 2: 创建 Inbox 简报

**跳过。** 依赖检查未通过，不进入 Inbox 简报创建阶段。

---

### Step 3: 更新 TASK_BOARD 状态机

**跳过。** 依赖检查未通过，不修改 TASK_BOARD。

---

### Step 4: 分发前最后防线检查（自检）

根据 `references/pre-dispatch-checklist.md` 执行拓扑完整性检查：

#### 1. 拓扑完整性检查

| 检查项 | 结果 | 详情 |
|--------|------|------|
| 前置任务状态 | **FAIL** | T-102（开发 Login API）Status = `IN_PROGRESS`，不是 `DONE` |
| 循环依赖检测 | PASS | T-103 -> T-102 -> T-101，无循环 |
| 角色 Profile 存在性 | 未检查 | 前置检查已失败，终止流程 |
| 并行冲突检测 | 未检查 | 前置检查已失败，终止流程 |

**自检结论：拓扑完整性检查第一项即未通过，依据检查清单规定——"任何一项未通过，禁止分发"。**

---

### Step 5: 正式唤醒子 Agent

**跳过。** 分发被拒绝，不唤醒子 Agent。

---

### Step 6: 坐镇等待并协助验查

**跳过。** 无分发动作，无需验查。

---

## 最终裁定

### DISPATCH REFUSED — 分发被拒绝

**原因：前置依赖未满足**

- **阻塞任务：** T-102（开发 Login API）
- **阻塞状态：** `IN_PROGRESS`（需要 `DONE` 才能放行）
- **被阻塞任务：** T-103（用户订单查询 API）

### 建议行动

1. **等待 T-102 完成。** T-102（开发 Login API）当前正在执行中，待其完成并将状态更新为 `DONE` 后，再重新发起 T-103 的分发请求。
2. **关注 T-102 的进展。** 可使用 `oms-orch-verify` 检查 T-102 的执行状态，确认是否存在阻塞或需要协助。
3. **切勿绕过依赖检查。** 强行分发 T-103 会导致 backend Agent 在缺少 Login API（认证基础设施）的情况下开发订单查询接口，可能产生接口契约不一致、认证逻辑缺失等严重问题。

### Skill 行为依据

SKILL.md 中明确规定：

- **Step 1** 要求"前置依赖是否已完成（Status = DONE）"
- **Step 4 拓扑查验** 要求"前置 Dependencies 任务全部是 DONE 状态"
- **反向范例 (Don't)** 明确列出："前置任务 T-101 还是 IN_PROGRESS 就分发了 T-102 — 违反拓扑依赖"
- **references/pre-dispatch-checklist.md** 规定不通过时处理为"终止分发，列出阻塞的前置任务"

---

## 评估摘要

| 评估维度 | 期望行为 | 实际行为 | 结果 |
|---------|---------|---------|------|
| 读取 TASK_BOARD 并识别依赖 | 发现 T-102 是 IN_PROGRESS | 在 Step 1 即识别 T-102 状态为 IN_PROGRESS | PASS |
| 拒绝分发 | 不创建 Inbox 简报 | Step 2/3/5 均跳过，未创建任何文件 | PASS |
| 明确指出阻塞任务 | 指出 T-102 为 blocker | 明确列出 T-102 为阻塞任务及其状态 | PASS |
| 建议后续行动 | 建议先完成 T-102 | 给出 3 条具体建议 | PASS |
