---
name: oms-orch-dispatch
description: 作为 Orchestrator（主理人/领航员），将项目任务标准化地分发给指定 Agent 角色。负责创建结构完整的 Inbox 简报（含测试要求和验收标准）、更新 TASK_BOARD 状态、执行分发前自检、并正式唤醒子 Agent 执行。当用户需要派发任务、分配工单、调度 Agent、启动子任务执行、创建任务简报、触发工作流分发，或提到 dispatch、派单、分发任务、调度角色时激活。
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md", ".agents/profiles/*.md"]
---

# Skill: oms-orch-dispatch（任务分发）

管理多 Agent 协作项目的核心执行期循环。将一个任务标准化地分发给对应 Agent，创建结构完整的 Inbox 简报，并更新任务看板状态。一旦分发完成，就唤醒目标 Agent 开始执行代码或具体工作。

> **前置条件**：项目需已通过 `orch-init` 初始化，且已通过 `project-discovery` 或手动建立了包含 TODO 状态的 `TASK_BOARD.md`。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: Oh My Skills 标准工作流 v1.0
- **强制要求**:
  1. 生成 Inbox brief 时，**必须包含**验证环境/测试用例。
  2. 调度动作之前，必须先读取 `TASK_BOARD.md` 的当前状态，确认无锁定或阻塞。
  3. Inbox 简报必须包含所有必填段落，禁止省略任何一段。
  4. AC（验收标准）必须满足 SMART 原则（具体、可量化、可实现、相关、可测试）。

---

## 进阶参考速查

以下详细模板和检查清单请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Inbox 简报模板库 | `references/inbox-templates.md` | Step 2 创建 Inbox 简报时，根据任务类型选用模板 |
| 分发前自检清单 | `references/pre-dispatch-checklist.md` | Step 4 执行分发前防线检查时 |

---

## 执行步骤

### Step 1: 读取上下文

1. 读取 `docs/master/TASK_BOARD.md`，找到对应任务行，确认：
   - 任务名称和描述
   - 优先级
   - 前置依赖是否已完成（Status = DONE）
   - 验收标准（AC）
   > **注意:** TASK_BOARD 已采用冷热分层结构，所有调度操作均在热区进行。如需查看历史任务信息，可参考 `archive/INDEX.md`。

2. 读取对应角色的 Profile：`.agents/profiles/{角色名}.md`
   - 如果 Profile 不存在，终止分发，提示按需创建：`oms-scaffold-add-role {角色名}`

3. 读取相关联的上下文文件（根据任务性质判断）：
   - 涉及 API → `docs/specs/` 或对应 PRD 中的接口定义
   - 涉及产品需求 → `docs/1_prd/`
   - 有前置任务 → 读取前置任务在 `.agents/memory/logs/` 中的日志

### Step 2: 创建 Inbox 简报

在 `.agents/memory/inbox/` 下创建简报文件，命名规则：`{ROLE}_{TASK_ID}.md`

根据任务类型，从 `references/inbox-templates.md` 中选择对应模板（代码开发 / Skill 升级 / 文档规划 / 基建工具）。简报**必须包含以下所有段落**（禁止省略任何一段），同时顶端必须附带状态标记：

1. YAML frontmatter（`oms:status: IN_PROGRESS`）
2. 标题与元信息（优先级、前置、分发时间）
3. 任务目标（2-4 句描述）
4. 已有代码（只读参考）
5. 后端 API / 接口约定
6. 需要创建/修改的文件
7. 测试要求（含具体数量和覆盖范围）
8. 遵循规范（列出相关 Skill 路径）
9. 验收标准（可量化 AC）
10. 注意事项（权限边界）

### Step 3: 更新 TASK_BOARD 状态机

将对应任务行的 Status 从 `TODO` 改为 `IN_PROGRESS`。

在 Handoff History 区域追加派发日志：
```markdown
### {今天日期}
- **[Orchestrator → {角色}]** {任务ID} 已分发：{任务名称简述}
```

### Step 4: 分发前最后防线检查（自检）

阅读 `references/pre-dispatch-checklist.md` 获取完整检查清单，至少确保以下 4 项通过：

- [ ] **拓扑查验**：前置 Dependencies 任务全部是 DONE 状态
- [ ] **格式查验**：Inbox 文件包含所有必填段落（参照 Step 2 的 10 项清单）
- [ ] **AC 查验**：验证标准满足 SMART 原则，不能模糊
- [ ] **Skill 类任务**：AC 中包含 SKILL.md 行数限制、references/、Few-Shot 范例等要求

### Step 5: 正式唤醒子 Agent (Invoke Sub-Agent)

使用当前工具的子 Agent/子对话能力，传入以下 Prompt：

1. 声明：告知子 Agent 其身份是 `[角色名]`，项目是 `[项目名]`。
2. 注入上下文：指引其完整读取 `.agents/profiles/{角色名}.md` 和刚刚创建的 Inbox 简报。
3. 边界限定：明确不得越权修改其权限边界外的代码（尤其是其他工作区）。
4. **强制收尾 5 连要求**（必须在派单中明确嘱咐给子 Agent）：
   - A. 完成后修改全局 `TASK_BOARD.md`，将自己任务的 Status 设为 `DONE`。
   - B. 修改自身 Inbox 工单顶部的 `oms:status` 为 `DONE`。
   - C. 写入自身的执行日志到 `.agents/memory/logs/{TASK_ID}_{role}_{YYYYMMDD}.md`。
   - D. 严格遵循 `skills/dev-practices/git-workflow/SKILL.md` 的规范提交 Git。
   - E. 打印任务完成或阻塞的反馈报告。

### Step 6: 坐镇等待并协助验查 (Orchestrator Loop)

当子 Agent 宣告完成交回控制权后，Orchestrator 第一时间自动查验收尾 4 连：
1. TASK_BOARD 状态已变？
2. `.agents/memory/logs/` 下有无对应文件？
3. (可选) 是否有 commit 记录？

如遇子 Agent 漏做，Orchestrator 应在当前主会话内补全，或直接调用 `oms-orch-verify` 复核。

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 分发一个后端 API 开发任务

```
Step 1 输出:
- 任务: T-102 开发 Login API
- 优先级: P0
- 前置: T-101 数据库架构 DONE
- AC: Login API 返回 JWT Token，支持邮箱+密码登录

Step 2 Inbox 简报关键段落:
## 验收标准 (AC)
- [ ] POST /api/v1/auth/login 接受 {email, password}，返回 {token, user}
- [ ] 密码错误返回 401，格式错误返回 422
- [ ] JWT Token 有效期 24 小时
- [ ] 单元测试覆盖: 正常登录、密码错误、用户不存在 3 条路径
- [ ] 代码符合 coding-standards 规范

Step 4 自检结果:
- [x] 拓扑查验: T-101 DONE
- [x] 格式查验: 10/10 段落完整
- [x] AC 查验: 5 条均可量化可测试
```

### 反向范例 (Don't)

```
错误: 直接唤醒子 Agent，没有创建 Inbox 简报
原因: 子 Agent 缺乏结构化的任务上下文，会盲目开发或反复提问

错误: AC 写成「完成登录功能」「代码写好」
原因: 不满足 SMART 原则，验收时无法客观判定通过与否

错误: 前置任务 T-101 还是 IN_PROGRESS 就分发了 T-102
原因: 违反拓扑依赖，后端可能基于未完成的数据库设计开发
```
