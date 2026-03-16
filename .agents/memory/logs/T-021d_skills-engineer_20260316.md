# T-021d 交付日志 — 批量升级第 4 批脚手架 + 社区 Skill

> **执行者:** Skills Engineer
> **日期:** 2026-03-16
> **状态:** DONE

---

## 升级清单

| # | Skill | SKILL.md 行数 | references/ 文件数 | 升级内容 |
|---|-------|--------------|-------------------|---------|
| 1 | `oms-init-agent-project` | 163 行 | 2 | Description 扩展 8+ 触发关键词；Step 2 引用 scaffold-templates.md 多框架命令；Step 3 引用 directory-structures.md 目录结构；正反 Few-Shot 范例 |
| 2 | `oms-vue-element-plus` | 152 行 | 2 | Description 扩展 12+ 触发关键词；5 步执行流程含组件类型识别表；弹窗/表格/动态表单模式拆入 component-patterns.md；主题定制指南拆入 theme-customization.md |
| 3 | `oms-supabase-patterns` | 144 行 | 3 | Description 扩展 10+ 触发关键词；5 场景路由表；RLS 策略模板库（5 种模式）；Edge Function 模式库（5 种模式）；Migration 最佳实践（5 个模板 + 命名规范） |

## 新增文件

### init-agent-project/references/
- `scaffold-templates.md` — 8 个主流框架的非交互式脚手架命令模板
- `directory-structures.md` — 6 种项目类型的推荐目录布局

### vue-element-plus/references/
- `component-patterns.md` — 3 个高频组件封装模式（弹窗、搜索表格、动态表单）
- `theme-customization.md` — 3 种主题定制方式（CSS 变量、SCSS、运行时）

### supabase-patterns/references/
- `rls-policy-templates.md` — 5 种 RLS 策略模板 + 调试技巧
- `edge-function-patterns.md` — 5 种 Edge Function 开发模式
- `migration-best-practices.md` — 5 个 Migration 模板 + 命名规范

## 验收检查

- [x] 3 个 Skill 全部完成升级
- [x] 每个 Skill 都有 references/ 目录（共 7 个参考文件）
- [x] 每个 SKILL.md < 300 行（163 / 152 / 144）
- [x] 每个 Skill 都有正反 Few-Shot 范例
- [x] 未修改已升级的 Skill 和 .agents/profiles/
