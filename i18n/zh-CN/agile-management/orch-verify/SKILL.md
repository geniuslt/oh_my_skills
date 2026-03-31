---
name: oms-orch-verify
description: 验收指定 Agent 完成的任务，对照 Inbox 简报中的验收标准逐条核查代码和文档修改，执行自动化测试，判定结果（PASS/FAIL/BLOCKED）并同步更新 TASK_BOARD 状态。处理 Agent 提出的横向协同反馈，分发后续工单。当用户需要验收任务、审查交付物、核查 Agent 产出、判定任务是否通过、执行 Code Review，或提到 verify、验收、审判、核查、检查交付时激活。
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md", ".agents/memory/logs/*.md"]
---

# Skill: oms-orch-verify（任务验收）

验收由特定 Agent 完成的任务，处理其抛出的协同反馈，最终判定准入并更新看板状态流水。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 必须根据 Inbox 简报里的 AC (验收标准) 进行逐条核对。
  2. 对于代码修改，必须主动拉取源文件进行严苛验证，不可尽信日志。
  3. Skill 类任务如果 AC 包含 `test.ps1`，则必须实际运行测试并确保 0 Error。
  4. 验收判定必须有证据支撑，每条 AC 附带验证方式说明。

---

## 进阶参考速查

以下详细检查清单和评分标准请参阅 `references/` 目录。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| 验收检查清单与评分标准 | `references/verification-checklist.md` | Step 2 执行严苛审判时，获取完整检查项和评分规则 |

---

## 执行步骤

### Step 1: 捞取原始证据

1. 读取 `.agents/memory/logs/` 下对应任务的工作日志文件。
2. 阅读 `.agents/memory/inbox/` 下当时派发的原始简报，提取 AC（验收标准）。
3. 按照日志声称的修改范围，粗略检查关键目录或文件是否真有预期内容。

> **注意:** TASK_BOARD 已采用冷热分层结构，所有验收操作均在热区进行。历史任务的归档信息在 `archive/` 目录下，但不需要用于当前验收。

### Step 2: 严苛审判 (LLM-as-a-Judge)

阅读 `references/verification-checklist.md` 获取完整检查项和评分规则，然后执行以下死法则：

1. **逐条通缉**：提取 Inbox 简报中的每一条 AC，对照工作日志和实际文件。
2. **主动索证**：如果 AC 提到修改了源文件，必须主动调用终端命令直接拉取文件核实，绝不可仅凭日志就相信。
3. **强制查阅规约 (Code Review)**：如果提交包含代码库修改，**必须**读取并运用 `skills/dev-practices/coding-standards/SKILL.md` 中的规范进行 Code Review。
4. **强制跑本**：如果是可执行项目，有能力执行测试脚本就**强制执行**。一旦控制台抛红，直接打回。

对每条 AC 逐一给出判定（参照 `references/verification-checklist.md` 中的评分标准）：
- ✅ PASS — 满足且验明正身
- ❌ FAIL — 未满足、文件造假或测试崩盘
- ⚠️ PARTIAL — 等同于不及格

> **Skill 类任务的铁律**：必须验证 SKILL.md 行数 < 300、YAML frontmatter 完整、references/ 目录存在、Few-Shot 正反范例存在。

### Step 3: 分发横向协同工单 (处理 Agent Feedback)

在 Agent 留下的工作日志 `Feedback` 区域，审阅它提出的要求（详见 `references/verification-checklist.md` 中的横向协同指南）：

- **下游阻塞**：新建指向下游角色的 TODO 任务，依赖设为当前任务
- **需要主裁**：代为向用户（人类）请求审判，结果记入 Handoff History
- **还账提议**：将技术债录入 Backlog

### Step 4: 落锤定音与看板更新

根据验证打分判定任务命运（参照 `references/verification-checklist.md` 中的整体判定规则）：

- **全优 (PASS)** → Status 更新为 `DONE`，记录到 Completed Tasks
- **有 FAIL** → 保持 `IN_PROGRESS`，在 Inbox 文件追加返修记录
- **外部阻塞 (BLOCKED)** → Status 变更为 `BLOCKED`，标注卡点

### Step 5: 打印验收报告

输出结构化验收汇报（参照 `references/verification-checklist.md` 中的报告模板）：

```markdown
## 验收结果：{任务ID} {任务名称}
**状态:** ✅ PASS / ❌ FAIL / ⚠️ BLOCKED

### AC 核查阵列
| # | 条目 | 结果 | 验证方式 | 简评 |
|---|------|------|---------|------|
| 1 | {AC 1} | ✅ | {实际验证方法} | {评价} |

### 收尾 5 连检查
| 项目 | 状态 |
|------|------|
| TASK_BOARD 更新 | ✅/❌ |
| Inbox 状态闭环 | ✅/❌ |
| 执行日志 | ✅/❌ |
| Git 提交 | ✅/❌ |
| Conventional Commits | ✅/❌ |

### 下一步决策建议
- {例如：T-048 已验收，T-049 前置解绑，可立即发起 oms-orch-dispatch}
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 验收一个后端 API 开发任务 T-102

```
Step 1:
- 读取日志: .agents/memory/logs/T-102_backend_20260313.md
- 读取 Inbox: .agents/memory/inbox/backend_T-102.md
- AC 提取: 5 条验收标准

Step 2 逐条核查:
| # | AC | 结果 | 验证方式 |
|---|-----|------|---------|
| 1 | POST /api/v1/auth/login 返回 JWT | ✅ | 直接读取 src/auth/login.controller.ts 确认路由和返回体 |
| 2 | 密码错误返回 401 | ✅ | 读取 auth.service.ts 确认异常处理逻辑 |
| 3 | JWT 有效期 24h | ✅ | 读取 jwt.config.ts 确认 expiresIn: '24h' |
| 4 | 3 条单元测试 | ✅ | 执行 npm test -- --grep auth 确认 3/3 通过 |
| 5 | coding-standards 合规 | ✅ | 无 any 类型、命名规范、注释完整 |

整体判定: PASS — Status → DONE
```

### 反向范例 (Don't)

```
错误: 仅看日志写了「所有 AC 通过」就判定 PASS，没有实际核查文件
原因: 违反「主动索证」原则，Agent 日志可能有遗漏或不准确

错误: 发现 1 条 FAIL 但因为「其他都通过了」给了 PASS
原因: 任意 AC 为 FAIL 必须整体判定 FAIL，严禁主观放水

错误: 验收报告只写「通过」两个字，没有逐条核查表
原因: 缺乏结构化证据链，无法追溯验收过程
```
