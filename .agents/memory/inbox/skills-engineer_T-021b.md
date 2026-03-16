---
oms:status: DONE
---

# [Skills Engineer] T-021b: 批量升级第 2 批开发实践 Skill

> **优先级:** P1
> **前置:** T-021a ✅
> **分发时间:** 2026-03-13

---

## 任务目标

基于已验证的 Skill-Creator 升级流程，批量升级以下 4 个开发实践 Skill。这些 Skill 是开发者日常编码直接依赖的规范类工具，覆盖代码风格、版本管理、Prompt 编写和会话交接。

### 升级目标清单

| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `oms-git-workflow` | `skills/dev-practices/git-workflow/SKILL.md` | 202 行 | 补充 commit message 示例库、分支策略模板、PR 规范模板 |
| 2 | `oms-coding-standards` | `skills/dev-practices/coding-standards/SKILL.md` | 170 行 | 补充多语言代码审查清单、命名规范速查表、代码异味识别指南 |
| 3 | `oms-prompt-engineering` | `skills/dev-practices/prompt-engineering/SKILL.md` | 173 行 | 补充 Few-Shot 范例库、评估框架、多模型 Prompt 适配指南 |
| 4 | `oms-session-handoff` | `skills/dev-practices/session-handoff/SKILL.md` | 187 行 | 补充状态日志模板、恢复流程示例、上下文压缩策略 |

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 完整工作流，**必须完整阅读**

### 已升级的标杆 Skill（参照其升级模式）
- `skills/agile-management/discovery-architecture/SKILL.md` + `references/`
- `skills/scaffold/add-role/SKILL.md` + `references/`
- `skills/tech-stacks/unity-development/SKILL.md` + `references/`
- `skills/agile-management/orch-dispatch/SKILL.md` + `references/`（T-021a 刚升级）

## 后端 API / 接口约定

不适用

## 需要创建 / 修改的文件

对以上 4 个 Skill，每个都需要：

1. **修改 `SKILL.md`** — 优化 Description 触发关键词、增强执行步骤指导深度、添加 Few-Shot 正反范例
2. **新建 `references/` 目录** — 按 Progressive Disclosure 拆分详细模板和示例，保持 SKILL.md < 300 行

## 测试要求

对每个 Skill 执行手动评估：
1. Description 触发关键词覆盖度评估
2. 内容深度和模板实用性评估

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 4 个 Skill 全部完成 Skill-Creator 升级闭环
- [ ] 每个 Skill 都有 `references/` 目录，内含详细模板和示例
- [ ] 每个 Skill 的 SKILL.md < 300 行
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **参照已升级的标杆 Skill** 作为质量对标
2. **不要修改** 已升级的 Skill（discovery-architecture、add-role、unity-development、T-021a 的 4 个）
3. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
4. 每个 Skill 保持其核心设计理念和执行步骤结构不变，重点是补充深度和模板
5. 交互式 Eval 步骤如无法执行，将内容改进先落地，在日志中标注
