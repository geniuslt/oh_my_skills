---
oms:status: DONE
---

# [Skills Engineer] T-021e: 批量升级第 5 批轻量 Orch Skill

> **优先级:** P2
> **前置:** T-021a ✅
> **分发时间:** 2026-03-13

---

## 任务目标

批量升级以下 2 个轻量级 Orchestrator Skill。这两个 Skill 行数少、结构简单，但仍需补充模板和 Few-Shot 以提升输出稳定性。

### 升级目标清单

| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `oms-orch-sprint-start` | `skills/agile-management/orch-sprint-start/SKILL.md` | 57 行 | 补充归档模板、Sprint 切换清单、结转规则示例 |
| 2 | `oms-orch-status` | `skills/agile-management/orch-status/SKILL.md` | 56 行 | 补充状态报告模板、进度可视化格式、建议生成规则 |

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- **必须完整阅读**

### 同类标杆
- `skills/agile-management/orch-dispatch/SKILL.md` + `references/`（Orch 类标杆）
- `skills/agile-management/orch-verify/SKILL.md` + `references/`

## 后端 API / 接口约定

不适用

## 需要创建 / 修改的文件

每个 Skill 需要：
1. **修改 `SKILL.md`** — 优化 Description、增强指导深度、添加 Few-Shot
2. **新建 `references/`** — Progressive Disclosure，SKILL.md < 300 行

## 测试要求

手动评估 Description 触发覆盖度和内容实用性。

## 遵循规范 (Guidelines)

- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/git-workflow/SKILL.md`
- `~/.claude/skills/skill-creator/SKILL.md`

## 验收标准 (AC)

- [ ] 2 个 Skill 全部完成升级
- [ ] 每个 Skill 都有 `references/` 目录
- [ ] 每个 SKILL.md < 300 行
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 不要修改已升级的 Skill
2. 不要修改 `.agents/profiles/`
3. 保持核心设计理念不变
