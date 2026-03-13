---
oms:status: DONE
---

# [Skills Engineer] T-021a: 批量升级第 1 批核心工作流 Skill

> **优先级:** P0
> **前置:** T-020 ✅
> **分发时间:** 2026-03-13

---

## 任务目标

基于 T-018~T-020 验证成功的 Skill-Creator 升级流程，批量升级以下 4 个核心工作流 Skill。这些 Skill 是 Oh My Skills 多 Agent 协作系统的骨干，每个项目每天都会调用，升级收益最大。

### 升级目标清单

| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `oms-orch-dispatch` | `skills/agile-management/orch-dispatch/SKILL.md` | 137 行 | 补充任务模板库、边界检查清单、分发前自检项模板 |
| 2 | `oms-orch-verify` | `skills/agile-management/orch-verify/SKILL.md` | 79 行 | 补充验收清单模板、自动化检查项、验收评分标准 |
| 3 | `oms-discovery-blueprint` | `skills/agile-management/discovery-blueprint/SKILL.md` | 202 行 | 补充 Lean PRD 模板、User Story Mapping 示例、WBS 拆解范本 |
| 4 | `oms-discovery-conceive` | `skills/agile-management/discovery-conceive/SKILL.md` | 122 行 | 补充 JTBD 访谈引导模板、PR/FAQ 示例、创意评估矩阵 |

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic 官方 Skill-Creator 完整工作流，**必须完整阅读**

### 已升级的 3 个标杆 Skill（参照其升级模式）
- `skills/agile-management/discovery-architecture/SKILL.md` + `references/`
- `skills/scaffold/add-role/SKILL.md` + `references/`
- `skills/tech-stacks/unity-development/SKILL.md` + `references/`

## 后端 API / 接口约定

不适用

## 需要创建 / 修改的文件

### 每个 Skill 需要修改/创建的文件

对以上 4 个 Skill，每个都需要：

1. **修改 `SKILL.md`** — 优化 Description 触发关键词、增强执行步骤指导深度、添加 Few-Shot 正反范例
2. **新建 `references/` 目录** — 按 Progressive Disclosure 拆分详细模板和示例，保持 SKILL.md < 300 行

## 测试要求

对每个 Skill 执行：
1. 创建 ≥ 2 个测试用例（Eval scenarios）
2. 创建 20 条 trigger eval 查询（10 正 + 10 负）
3. 手动评估 assertions pass_rate 和 trigger 触发率

## 遵循规范 (Guidelines)

开始编码前，请**务必调用你的工具自行阅读**以下相关规约：
- `skills/dev-practices/coding-standards/SKILL.md` (必读的通用代码规约)
- `skills/git-workflow/SKILL.md` (必读的 Git 提交与分支规范)
- `~/.claude/skills/skill-creator/SKILL.md` (**必读** — Skill-Creator 的完整改进工作流)

## 验收标准 (AC)

- [ ] 4 个 Skill 全部完成 Skill-Creator 升级闭环
- [ ] 每个 Skill 都有 `references/` 目录，内含详细模板和示例
- [ ] 每个 Skill 的 SKILL.md < 300 行
- [ ] 每个 Skill 的 Description 触发率 ≥ 90%（手动评估）
- [ ] 每个 Skill 的 Eval assertions pass_rate ≥ 85%（手动评估）
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式（可按 Skill 分别提交，也可合并提交）

## 注意事项

1. **必须先完整阅读 `~/.claude/skills/skill-creator/SKILL.md`** 了解改进流程
2. **参照已升级的 3 个标杆 Skill** 作为质量对标
3. **不要修改** 已升级的 Skill（discovery-architecture、add-role、unity-development）
4. **不要修改** `.agents/profiles/` 等其他 Agent 的工作目录
5. 每个 Skill 保持其核心设计理念和执行步骤结构不变，重点是补充深度和模板
6. 交互式 Eval 步骤如无法执行，将内容改进先落地，在日志中标注
