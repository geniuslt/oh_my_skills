---
name: oms-orch-verify
description: 验收指定 Agent 完成的任务日志与代码修改，判定结果并同步更新 TASK_BOARD 状态。
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md", ".agents/memory/logs/*.md"]
---

# Skill: oms-orch-verify（任务验收）

验收由特定 Agent 完成的任务，处理其抛出的协同反馈，最终判定准入并更新看板状态流水。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：必须严格遵循的工作流操作底线。

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 必须根据 Inbox 简报里的 AC (验收标准) 进行逐条核对。
  2. 对于代码修改，必须主动拉取源文件进行严苛验证，不可尽信日志。
  3. Skill 类任务如果 AC 包含 `test.ps1`，则必须实际运行测试并确保 0 Error。

---

## 执行步骤

### Step 1: 捞取原始证据

1. 读取 `.agents/memory/logs/` 下对应任务在结束时生成的工作日志文件。
2. 阅读 `.agents/memory/inbox/` 下当时派发给它的原始简报，提取出里面的目标和 AC（验收标准）。
3. 按照日志声称的修改范围，粗略检查关键目录或文件是否真有预期内容。

### Step 2: 严苛审判 (LLM-as-a-Judge)

必须执行以下死法则，作为 Quality Gates 拦截劣质交付，严禁主观放水：
1. **逐条通缉**：提取 Inbox 简报中的每一条 AC（验收标准），对照工作日志。
2. **主动索证**：如果 AC 提到修改了源文件，Orchestrator 必须主动调用终端或工具命令直接拉取文件核实，绝不可仅凭日志就相信它是正确的。
3. **强制查阅规约 (Code Review)**：如果提交包含代码库修改，除了核对 AC外，你**必须**读取并运用 `skills/dev-practices/coding-standards/SKILL.md` 中的规范进行 Code Review，如果格式或最佳实践不达标（如缺少注释、日志格式不对），即便功能跑通也要予以扣分警告。
4. **强制跑本**：如果是可执行项目（脚本、App构建环境），有能力执行测试脚本（如 `test.ps1`, `npm run build`）就**强制执行**。一旦控制台抛红，直接打回。

对每条 AC 逐一给出判定：
- ✅ PASS — 满足且验明正身。
- ❌ FAIL — 未满足、文件造假或测试崩盘（无情打回）。
- ⚠️ PARTIAL — 等同于不及格。

> **Skill 类任务的铁律**：如针对 `oh_my_skills` 库本身的提交，必须运行工作区内的对应结构测试确保合规（0 Error）。还需要验证是否创建了不虚构的 `TEST_SCENARIOS.md`。

### Step 3: 分发横向协同工单 (处理 Agent Feedback)

这是实现“复杂分工”最重要的一环。在 Agent 留下的工作日志 `Feedback` 区域，审阅它提出的要求：

- **下游阻塞**：比如后端写好接口后说“需要给前端对一下类型”，你立刻新建一条指向 Frontend 的新 TODO 任务（或补充给已有任务），依赖项设为当前已验收通过的任务。
- **需要主裁**：遇到拿不准的架构选择，代为向用户（人类）请求人工审判，结果写入历史随行记录里。
- **还账提议**：Agent 发现了技术债但限于当前任务没法修，将这些坏味道列举出来输入到项目积压区（Backlog）。

### Step 4: 落锤定音与看板更新

根据验证打分判定任务的命运走向：

- **成绩单全优 (PASS)**：将 oms:Status 彻底更新为 `DONE`。
- **未能及格 (FAIL)**：保持 `IN_PROGRESS` 状态。在原有的 Inbox 文件里或新增一条返修记录，指出哪里不符，打回重新执行 oms:dispatch。
- **死路一条 (BLOCKED)**：遇到第三方包崩了、关键设计缺失等它修不好的原因，oms:Status 变更为 `BLOCKED`，标注卡点。

### Step 5: 打印验尸报告

输出简短明快的验收汇报给主理人：

```markdown
## 验收结果：{任务ID} {任务名称}
**状态:** ✅ PASS / ❌ FAIL / ⚠️ BLOCKED

### AC 核查阵列
| 条目 | 结果 | 简评 |
|------|------|------|
| {AC 1} | ✅ | 接口通 |

### 下一步决策建议
- {例如：T-048 已验收，T-049 前置解绑，可立即发起 oms:dispatch Frontend T-049}
```
