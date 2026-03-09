---
name: agent-orchestration
description: Agent 团队编排系统 — 管理多 Agent 协作项目的任务分发、验收、进度查看和 Sprint 管理。使用子命令：dispatch（分发任务）、verify（验收任务）、status（查看进度）、sprint-start（启动新 Sprint）。适用于需要多个专家 Agent 协作的中大型项目。
---

# Skill: Agent Orchestration（团队编排）

管理多 Agent 协作项目的完整生命周期。本 Skill 包含 4 个子命令。

> **前置条件**：项目需已通过 `init-agent-project` skill 初始化 Agent 协作脚手架。

---

## 子命令一览

| 命令 | 用途 | 示例 |
|------|------|------|
| `dispatch [角色] [任务ID]` | 将任务分发给专家 Agent | dispatch Flutter T-049 |
| `verify [任务ID]` | 验收 Agent 完成的任务 | verify T-048 |
| `status` | 查看项目当前进度 | status |
| `sprint-start [名称]` | 启动新 Sprint | sprint-start "Phase 3" |

---

## 一、Dispatch（任务分发）

将一个任务标准化地分发给对应 Agent，创建结构完整的 Inbox 简报，并更新任务看板状态。

### 执行步骤

#### Step 1: 读取上下文

1. 读取 `docs/master/TASK_BOARD.md`，找到对应任务行，确认：
   - 任务名称和描述
   - 优先级
   - 前置依赖是否已完成（Status = DONE）
   - 验收标准（AC）

2. 读取对应角色的 ROLE_CARD（参考 `references/role-card-templates.md` 中的路径规则）

3. 读取相关联的上下文文件（根据任务性质判断）：
   - 涉及 API → `docs/specs/` 中的接口定义
   - 涉及产品需求 → `docs/prd/`
   - 有前置任务 → 读取前置任务的日志

#### Step 2: 创建 Inbox 简报

在 `.agents/inbox/` 下创建文件，命名规则：`{ROLE}_{TASK_ID}.md`

**简报必须包含以下所有段落**（禁止省略任何一段）：

```markdown
# [{角色名}] {任务ID}: {任务名称}

> **优先级:** {P0/P1/P2}
> **前置:** {前置任务ID} ✅ / 无
> **分发时间:** {今天日期}

---

## 任务目标
{用 2-4 句话描述要实现什么}

## 已有代码（勿修改，只读参考）
### {文件路径}
- {简要说明当前状态}

## 后端 API / 接口约定
### {接口名称}
{HTTP方法} {路径}
Body: {请求体结构}
Response: {响应结构}

## 需要创建 / 修改的文件
### {文件路径}（新建/修改）
{描述该文件要实现的内容}

## 测试要求
在 `{测试目录}/` 下创建 ≥{N} 个测试

## 验收标准 (AC)
- [ ] {可量化的验收条件 1}
- [ ] {可量化的验收条件 2}
- [ ] 所有测试通过

## 注意事项
1. {重要约束}
2. **不要修改** `{其他 Agent 的工作目录}`
```

#### Step 3: 更新 TASK_BOARD

将对应任务行的 Status 从 `TODO` 改为 `IN_PROGRESS`。

在 Handoff History 区域追加：
```markdown
### {今天日期}
- **[Orchestrator → {角色}]** {任务ID} 已分发：{任务名称简述}
```

#### Step 4: 分发前自检

- [ ] 前置任务全部 DONE
- [ ] Inbox 文件包含所有必填段落
- [ ] AC 条目具体可验证（不是模糊描述）
- [ ] 涉及 API 的任务已包含完整接口定义
- [ ] 已标注不可修改的文件/目录
- [ ] 涉及新建 Skill 的任务：AC 中包含「创建 TEST_SCENARIOS.md 且含 ≥1 个场景」
- [ ] 涉及新建 Skill 的任务：AC 中包含「运行 test.ps1/test.sh 结构验证通过」

#### Step 5: 启动子 Agent

使用当前工具支持的子 Agent 能力，传入以下 prompt 要点：

1. 告知子 Agent 其角色身份和项目名称
2. 指引其读取 ROLE_CARD 和 Inbox 简报
3. 明确其职责边界（不越权修改其他 Agent 工作区）
4. **强制收尾步骤**（必须包含在 prompt 中）：
   - A. 更新 TASK_BOARD（Status → DONE，勾选 AC）
   - B. 写入 Agent 日志（`.agents/logs/{TASK_ID}_{role}_{YYYYMMDD}.md`）
   - C. Git 提交（代码 + TASK_BOARD + log 一次性提交）
   - D. 打印完成确认

#### Step 6: 验收（Agent 返回后）

Orchestrator 在 Agent 返回后立即检查：
1. TASK_BOARD 对应任务 Status = DONE ✅
2. `.agents/logs/` 存在对应日志文件 ✅
3. git log 最新 commit 包含任务 ID ✅

如有任一项缺失，在当前会话内直接补全。

---

## 二、Verify（任务验收）

验收一个 Agent 已完成的任务，处理反馈，并更新任务看板。

### 执行步骤

#### Step 1: 读取产出

1. 读取 `.agents/logs/` 下对应任务的日志文件
2. 读取 `.agents/inbox/` 下对应的简报文件，找到验收标准 (AC)
3. 根据日志中的产出清单，逐一检查关键文件是否存在

#### Step 2: 逐条核查 AC

对每条 AC 逐一验证：
- ✅ PASS — 完全满足
- ❌ FAIL — 未满足
- ⚠️ PARTIAL — 部分满足

**Skill 类任务额外核查：**
- 运行 `test.ps1` 或 `test.sh` 确认新 Skill 结构验证通过
- 检查 `TEST_SCENARIOS.md` 是否存在且包含有意义的测试场景

#### Step 3: 处理 Agent 反馈

读取日志中的 **Agent 反馈 (Feedback)** 区域：

- **需要其他 Agent 配合** → 创建对应 Inbox 文件
- **需要用户决定** → 向用户汇总询问，决策记录到 Handoff History
- **改进建议** → 评估是否采纳，不采纳的录入 Backlog

#### Step 4: 判定结果并更新 TASK_BOARD

- **PASS**：Status → `DONE`，追加验收通过记录
- **FAIL**：保持 `IN_PROGRESS`，更新 Inbox 添加返工说明，重新 dispatch
- **BLOCKED**：Status → `BLOCKED`，记录阻塞原因

#### Step 5: 输出验收报告

```
## 验收结果：{任务ID} {任务名称}
**状态:** ✅ PASS / ❌ FAIL / ⚠️ BLOCKED

### AC 核查
| 条目 | 结果 |
|------|------|
| {AC 1} | ✅ |

### 下一步
- {建议的后续动作}
```

---

## 三、Status（进度查看）

快速读取项目当前状态，输出格式化的进度报告。

### 执行步骤

#### Step 1: 读取数据源

并行读取：
1. `docs/master/TASK_BOARD.md` — 任务状态
2. `.agents/logs/` — 最近 3 个日志文件

#### Step 2: 统计并输出

```
## 项目状态报告 — {今天日期}

### 当前 Sprint: Phase {N} — {Sprint名称}
**进度:** {DONE数}/{总数} ({完成率}%)

### 任务状态
| 状态 | 数量 | 任务 |
|------|------|------|
| ✅ DONE       | {N} | {任务ID列表} |
| 🔄 IN_PROGRESS | {N} | {任务ID列表} |
| ⛔ BLOCKED    | {N} | {任务ID列表} |
| 📋 TODO       | {N} | {任务ID列表} |

### ⚠️ 需要关注
- {阻塞项或风险}

### 建议下一步
1. dispatch {角色} {最高优先级TODO} — {任务名称}
```

**特殊情况**：
- TASK_BOARD 不存在 → 提示使用 `init-agent-project`
- 所有任务 DONE → 提示使用 `sprint-start`

---

## 四、Sprint Start（启动新 Sprint）

初始化一个新的 Sprint，归档上一个 Sprint，创建新任务区块。

### 执行步骤

#### Step 1: 读取当前状态

读取 `docs/master/TASK_BOARD.md`，统计当前 Sprint 完成情况。

#### Step 2: 收集新 Sprint 信息

询问用户：
- Sprint 目标（一句话）
- 核心策略（技术路径或执行重点）
- 本 Sprint 包含的任务
- 关键决策（如有）

#### Step 3: 归档当前 Sprint

将当前 Sprint 标题改为 `~~{原名称}~~ ✅ DONE — {日期}`，添加归档摘要。

#### Step 4: 创建新 Sprint 区块

在 TASK_BOARD 顶部插入新 Sprint，包含遗留任务和新任务。

#### Step 5: 输出确认

```
## Sprint {N} 已启动 🚀
**目标:** {Sprint目标}
**任务数:** {N} 个（含 {遗留数} 个遗留）

**建议第一步:** dispatch {角色} {首个P0任务ID}
```
