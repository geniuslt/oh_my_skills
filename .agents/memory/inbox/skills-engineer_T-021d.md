---
oms:status: DONE
---

# [Skills Engineer] T-021d: 批量升级第 4 批脚手架 + 社区 Skill

> **优先级:** P2
> **前置:** T-021a ✅
> **分发时间:** 2026-03-13

---

## 任务目标

批量升级以下 3 个 Skill（1 个脚手架 + 2 个社区），补充 Progressive Disclosure references/、优化 Description、添加 Few-Shot 范例。

### 升级目标清单

| # | Skill | 路径 | 当前行数 | 升级重点 |
|---|-------|------|---------|---------|
| 1 | `oms-init-agent-project` | `skills/scaffold/init-agent-project/SKILL.md` | 110 行 | 补充项目模板、目录结构示例、多框架脚手架配置 |
| 2 | `oms-vue-element-plus` | `community/vue-element-plus/SKILL.md` | 86 行 | 补充组件封装示例、表单/表格高级模式、主题定制指南 |
| 3 | `oms-supabase-patterns` | `community/supabase-patterns/SKILL.md` | 135 行 | 补充 RLS 策略模板、Edge Function 模式库、Migration 最佳实践 |

## 已有代码（勿修改，只读参考）

### `~/.claude/skills/skill-creator/SKILL.md`
- **必须完整阅读**

### 同类标杆
- `skills/scaffold/add-role/SKILL.md` + `references/`（脚手架类标杆）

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

- [ ] 3 个 Skill 全部完成升级
- [ ] 每个 Skill 都有 `references/` 目录
- [ ] 每个 SKILL.md < 300 行
- [ ] 每个 Skill 都有正反 Few-Shot 范例
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 不要修改已升级的 Skill
2. 不要修改 `.agents/profiles/`
3. 保持核心设计理念不变
