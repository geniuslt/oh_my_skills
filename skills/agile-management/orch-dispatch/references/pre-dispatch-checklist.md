# 分发前自检清单与边界检查

本文件为 `oms-orch-dispatch` Skill 的参考资料，在 Step 4（分发前最后防线检查）时加载使用。

---

## 分发前自检清单（完整版）

在正式唤醒子 Agent 之前，Orchestrator 必须逐项核对以下清单。任何一项未通过，**禁止分发**。

### 1. 拓扑完整性检查

| 检查项 | 操作 | 不通过时处理 |
|--------|------|-------------|
| 前置任务状态 | 读取 TASK_BOARD，确认所有 Dependencies 的 Status = `DONE` | 终止分发，列出阻塞的前置任务 |
| 循环依赖检测 | 检查新任务的依赖链是否存在循环 | 终止分发，通知人类主理人重新规划依赖 |
| 角色 Profile 存在性 | 检查 `.agents/profiles/{role}.md` 是否存在 | 终止分发，提示使用 `oms-scaffold-add-role` 创建 |
| 并行冲突检测 | 检查同一角色是否已有 `IN_PROGRESS` 状态的任务 | 警告可能存在上下文竞争，建议等前一任务完成 |

### 2. Inbox 简报完整性检查

| 段落 | 必须包含 | 常见遗漏 |
|------|---------|---------|
| 状态标记 | `oms:status: IN_PROGRESS` 在 YAML frontmatter 中 | 忘记添加 frontmatter |
| 任务目标 | 2-4 句清晰描述 | 过于笼统，如「完成该功能」 |
| 已有代码 | 列出相关文件路径和当前状态 | 完全省略，导致 Agent 盲目开发 |
| 接口约定 | HTTP 方法 + 路径 + 请求/响应结构 | 仅写「对接后端 API」无具体格式 |
| 需要修改的文件 | 文件路径 + 预期内容描述 | 仅列文件名，无内容指导 |
| 测试要求 | 具体测试数量和覆盖范围 | 「写测试」一笔带过 |
| 遵循规范 | 列出相关 Skill 路径 | 忘记指引技术栈相关 Skill |
| 验收标准 | 可量化、可测试的条件 | 模糊的「功能正常」 |
| 注意事项 | 权限边界和约束 | 忘记指定禁止修改的目录 |

### 3. AC 质量检查

验收标准必须满足 **SMART** 原则：

| 原则 | 说明 | 反例 | 正例 |
|------|------|------|------|
| **S**pecific（具体） | 明确指出要验证的内容 | 「代码写好」 | 「Login API 返回 JWT Token」 |
| **M**easurable（可量化） | 有数字或明确的判定标准 | 「性能可以」 | 「列表接口响应时间 < 200ms」 |
| **A**chievable（可实现） | 在当前技术栈和时间约束内可完成 | 「支持百万并发」 | 「支持 100 并发用户」 |
| **R**elevant（相关） | 与任务目标直接相关 | 「UI 美观」（给后端任务） | 「API 返回格式符合契约」 |
| **T**estable（可测试） | 有明确的验证方法 | 「代码质量好」 | 「Lint 0 Error + 测试通过」 |

### 4. Skill 类任务专项检查

当任务属于 Oh My Skills 仓库自身的 Skill 开发时，额外检查：

- [ ] AC 中包含「SKILL.md < 300 行」
- [ ] AC 中包含「创建 references/ 目录」（如适用）
- [ ] AC 中包含「Few-Shot 正反范例」
- [ ] AC 中包含「Git 提交遵循 Conventional Commits」
- [ ] 遵循规范中列出了 `~/.claude/skills/skill-creator/SKILL.md`

---

## 上下文采集指南

分发前，Orchestrator 需要根据任务性质采集相关上下文，注入到 Inbox 简报中：

### 代码开发类任务

```
采集清单:
1. docs/specs/api_specs.md — 接口契约（如有）
2. docs/2_architecture/ — 架构设计文档
3. 前置任务的执行日志 — .agents/memory/logs/{prev_task}*.md
4. 相关源代码文件 — 抽样阅读关键模块
```

### Skill 类任务

```
采集清单:
1. 当前 SKILL.md — 完整阅读现有内容
2. 标杆 Skill — 阅读同类型已升级 Skill 的模式
3. ~/.claude/skills/skill-creator/SKILL.md — Skill-Creator 工作流
```

### 文档/规划类任务

```
采集清单:
1. docs/0_discovery/ — 前期愿景文档
2. docs/1_prd/ — 产品需求文档
3. 相关行业调研资料
```

---

## 子 Agent 唤醒 Prompt 模板

```
你是 [{角色名}]，隶属于 [{项目名}] 项目。

## 你的身份
请完整阅读你的角色 Profile：`.agents/profiles/{角色名}.md`

## 你的任务
请完整阅读你的 Inbox 工单：`.agents/memory/inbox/{角色名}_{任务ID}.md`

## 执行要求
1. 先阅读 `skills/dev-practices/git-workflow/SKILL.md` 了解 Git 提交规范
2. {任务特定的执行指导}

## 强制收尾 5 连
完成全部工作后，必须依次执行：
A. 修改 `docs/master/TASK_BOARD.md`，将 {任务ID} 的 Status 从 `IN_PROGRESS` 改为 `DONE`
B. 修改 Inbox 工单顶部的 `oms:status` 从 `IN_PROGRESS` 改为 `DONE`
C. 写入执行日志到 `.agents/memory/logs/{任务ID}_{角色名}_{YYYYMMDD}.md`
D. 严格遵循 Conventional Commits 格式提交 Git 代码与文档
E. 打印任务完成报告

## 权限边界
- {该角色的允许/禁止清单}
```
