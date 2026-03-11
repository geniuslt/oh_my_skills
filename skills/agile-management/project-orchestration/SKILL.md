---
name: "oms:agent-orchestration"
description: 作为主理人/领航员，调度分配具体的技能任务给其他具体角色的 AI，完成 Inbox brief 投递并更新看板。
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md"]
---

# Skill: Project Orchestration（任务分发与验收）

管理多 Agent 协作项目的核心执行期循环。本 Skill 包含 2 个子命令，专注于根据看板派发任务和验收结果。

> **前置条件**：项目需已通过 `init-agent-project` 初始化，且已通过 `project-discovery` 或手动建立了包含 TODO 状态的 `TASK_BOARD.md`。

---

## 子命令一览

主理人发起任务调度或确认验收时触发。通常你通过以下命令显式指挥该 Agent：
- `oms:dispatch [角色] [任务ID]`：创建带有测试要求的前溯简报 (Inbox brief) 并更新看板，通知对应角色去执行任务。
- `oms:verify [任务ID]`：对已完成的 Inbox brief 进行验收并在看板上记录状态。
- `oms:status`：生成当期的状态总结。
- `oms:sprint-start`：收尾当前阶段，启动新的 Sprint 开发循环。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：必须严格遵循的工作流操作底线。

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 生成 Inbox brief 时，**必须包含**验证环境/测试用例。
  2. 调度动作之前，必须先读取 `TASK_BOARD.md` 的当前状态，确认无锁定或阻塞。

---

## 执行步骤一、oms:Dispatch（任务分发）

将一个任务标准化地分发给对应 Agent，创建结构完整的 Inbox 简报，并更新任务看板状态。一旦分发完成，就唤醒目标 Agent 开始执行代码或具体工作。

### 执行步骤

#### Step 1: 读取上下文

1. 读取 `docs/master/TASK_BOARD.md`，找到对应任务行，确认：
   - 任务名称和描述
   - 优先级
   - 前置依赖是否已完成（oms:Status = DONE）
   - 验收标准（AC）

2. 读取对应角色的 Profile：`.agents/profiles/{角色名}.md`
   - 如果 Profile 不存在，终止分发，提示按需创建：`oms:add-role {角色名}`

3. 读取相关联的上下文文件（根据任务性质判断）：
   - 涉及 API → `docs/specs/` 或对应 PRD 中的接口定义
   - 涉及产品需求 → `docs/1_prd/`
   - 有前置任务 → 读取前置任务在 `.agents/memory/logs/` 中的日志

#### Step 2: 创建 Inbox 简报

在 `.agents/memory/inbox/` 下创建简报文件，命名规则：`{ROLE}_{TASK_ID}.md`

**简报必须包含以下所有段落**（禁止省略任何一段），同时顶端必须附带状态标记：

```markdown
---
oms:status: IN_PROGRESS
---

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

#### Step 3: 更新 TASK_BOARD 状态机

将对应任务行的 oms:Status 从 `TODO` 改为 `IN_PROGRESS`。

在 Handoff History / Completed Tasks 区域（或对应的流转记录区）追加派发日志：
```markdown
### {今天日期}
- **[Orchestrator → {角色}]** {任务ID} 已分发：{任务名称简述}
```

#### Step 4: 分发前最后防线检查 (自检)

- [ ] 拓扑查验：前置 Dependencies 任务全部是 DONE 状态
- [ ] 格式查验：Inbox 文件包含所有必填段落
- [ ] AC 查验：验证标准是具体可测试的，不能模糊
- [ ] Skill 类任务：AC 中包含「创建 TEST_SCENARIOS.md」和「运行 test.ps1/test.sh 结构验证通过」

#### Step 5: 正式唤醒子 Agent (Invoke Sub-Agent)

使用当前工具的子 Agent/子对话能力，传入以下 Prompt：

1. 声明：告知子 Agent 其身份是 `[角色名]`，项目是 `[项目名]`。
2. 注入上下文：指引其完整读取 `.agents/profiles/{角色名}.md` 和刚刚创建的 Inbox 简报。
3. 边界限定：明确不得越权修改其权限边界外的代码（尤其是其他工作区）。
4. **强制收尾 5 连要求**（必须在派单中明确嘱咐给子 Agent）：
   - A. 完成后修改全局 `TASK_BOARD.md`，将自己任务的 oms:Status 设为 `DONE`。
   - B. 修改自身 Inbox 工单 (`.agents/memory/inbox/{ROLE}_{TASK_ID}.md`) 顶部的 `oms:status` 为 `DONE`，形成单体状态闭环。
   - C. 完成后写入自身的执行日志到 `.agents/memory/logs/{TASK_ID}_{role}_{YYYYMMDD}.md`。
   - D. Git 提交代码与文档。
   - E. 打印任务圆满完成或遭遇阻塞的反馈报告。

#### Step 6: 坐镇等待并协助验查 (Orchestrator Loop)

当子 Agent 宣告完成交回控制权后，Orchestrator 第一时间自动查验收尾 4 连：
1. TASK_BOARD 状态已变？
2. `.agents/memory/logs/` 下有无对应文件？
3. (可选) 是否有 commit 记录？

如遇子 Agent 漏做，Orchestrator 应在当前主会话内帮忙擦屁股补全，或直接调用 `oms:verify` 命令复核。

---

## 二、oms:Verify（任务验收）

验收由特定 Agent 完成的任务，处理其抛出的协同反馈，最终判定准入并更新看板状态流水。

### 执行步骤

#### Step 1: 捞取原始证据

1. 读取 `.agents/memory/logs/` 下对应任务在结束时生成的工作日志文件。
2. 阅读 `.agents/memory/inbox/` 下当时派发给它的原始简报，提取出里面的目标和 AC（验收标准）。
3. 按照日志声称的修改范围，粗略检查关键目录或文件是否真有预期内容。

#### Step 2: 严苛审判 (LLM-as-a-Judge)

必须执行以下死法则，作为 Quality Gates 拦截劣质交付，严禁主观放水：
1. **逐条通缉**：提取 Inbox 简报中的每一条 AC（验收标准），对照工作日志。
2. **主动索证**：如果 AC 提到修改了源文件，Orchestrator 必须主动调用终端或工具命令直接拉取文件核实，绝不可仅凭日志就相信它是正确的。
3. **强制跑本**：如果是可执行项目（脚本、App构建环境），有能力执行测试脚本（如 `test.ps1`, `npm run build`）就**强制执行**。一旦控制台抛红，直接打回。

对每条 AC 逐一给出判定：
- ✅ PASS — 满足且验明正身。
- ❌ FAIL — 未满足、文件造假或测试崩盘（无情打回）。
- ⚠️ PARTIAL — 等同于不及格。

> **Skill 类任务的铁律**：如针对 `oh_my_skills` 库本身的提交，必须运行工作区内的对应结构测试确保合规（0 Error）。还需要验证是否创建了不虚构的 `TEST_SCENARIOS.md`。

#### Step 3: 分发横向协同工单 (处理 Agent Feedback)

这是实现“复杂分工”最重要的一环。在 Agent 留下的工作日志 `Feedback` 区域，审阅它提出的要求：

- **下游阻塞**：比如后端写好接口后说“需要给前端对一下类型”，你立刻新建一条指向 Frontend 的新 TODO 任务（或补充给已有任务），依赖项设为当前已验收通过的任务。
- **需要主裁**：遇到拿不准的架构选择，代为向用户（人类）请求人工审判，结果写入历史随行记录里。
- **还账提议**：Agent 发现了技术债但限于当前任务没法修，将这些坏味道列举出来输入到项目积压区（Backlog）。

#### Step 4: 落锤定音与看板更新

根据验证打分判定任务的命运走向：

- **成绩单全优 (PASS)**：将 oms:Status 彻底更新为 `DONE`。
- **未能及格 (FAIL)**：保持 `IN_PROGRESS` 状态。在原有的 Inbox 文件里或新增一条返修记录，指出哪里不符，打回重新执行 oms:dispatch。
- **死路一条 (BLOCKED)**：遇到第三方包崩了、关键设计缺失等它修不好的原因，oms:Status 变更为 `BLOCKED`，标注卡点。

#### Step 5: 打印验尸报告

输出简短明快的验收汇报给主理人：

```
## 验收结果：{任务ID} {任务名称}
**状态:** ✅ PASS / ❌ FAIL / ⚠️ BLOCKED

### AC 核查阵列
| 条目 | 结果 | 简评 |
|------|------|------|
| {AC 1} | ✅ | 接口通 |

### 下一步决策建议
- {例如：T-048 已验收，T-049 前置解绑，可立即发起 oms:dispatch Frontend T-049}
```


