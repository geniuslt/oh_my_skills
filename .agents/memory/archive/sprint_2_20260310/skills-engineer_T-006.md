---
oms:status: DONE
---

# [Skills Engineer] T-006: 新增 Community Skill: supabase-patterns

> **优先级:** P2
> **前置:** 无
> **分发时间:** 2026-03-10

---

## 任务目标
创建一个新的 Community Skill: `supabase-patterns`，用于指导如何在使用 Supabase 时运用 Edge Functions、RLS（行级安全）和 Migration（数据库迁移）的开发模式和最佳实践。

## 已有代码（勿修改，只读参考）
### templates/SKILL.template.md
- 请参考该模板格式及其他 skills 的结构来编写。

## 后端 API / 接口约定
无

## 需要创建 / 修改的文件
### community/supabase-patterns/SKILL.md（新建）
- 生成包含 Edge Functions, RLS, 和 Migration 最佳实践的详细指南。
### community/supabase-patterns/TEST_SCENARIOS.md（新建）
- 提供配套的技能测试案例。

## 测试要求
在 `community/supabase-patterns/` 目录下创建 ≥1 个测试场景文档，并使用 `test.ps1`/`test.sh` 验证整个目录结构通过。

## 验收标准 (AC)
- [ ] 覆盖之前项目中的常用模式（Edge Functions，RLS，Migration）。
- [ ] 创建 TEST_SCENARIOS.md。
- [ ] 运行 test.ps1/test.sh 结构验证且 0 错误通过。
- [ ] 所有测试规范遵循 Oh My Skills 的统一标准。

## 注意事项
1. 所有文件需放置于 `community/supabase-patterns`，由于它是 Community Skill，所以不要放进核心 `skills/` 目录。
2. **不要修改** `skills/` 和其他不在该任务职责内的文件。
