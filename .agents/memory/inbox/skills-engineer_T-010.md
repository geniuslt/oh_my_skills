---
oms:status: DONE
---

# [Skills Engineer] T-010: 重构现有的所有 Skills 以匹配最佳实践

> **优先级:** P0
> **前置:** T-008 ✅
> **分发时间:** 2026-03-10

---

## 任务目标
将 `skills/` 和 `community/` 目录下**所有旧的** `SKILL.md` 文档改造成包含 `globs`、`Technical Stack & Constraints`（技术栈门槛）及 `Few-Shot 最佳范例` 的结构，以对齐在 T-008 中沉淀的业界最佳实践（参考已更新的 `templates/SKILL.template.md`）。

## 已有代码（勿修改，只读参考）
### templates/SKILL.template.md
- **严格参考此最新模板的结构。**

## 需要修改的文件
### 搜索目标
- 找出 `skills/` 下所有的子目录里的 `SKILL.md`。
- 找出 `community/` 下所有的子目录里的 `SKILL.md`。
### 修改动作要求
1. **YAML Frontmatter**: 必须增加 `globs: [...]` 字段（根据该 skill 的适用域编写，如 flutter 就写 `["*.dart"]`，如果是项目管理类的宏观 skill，可以写全局正则或 README/docs 路径）。
2. **Technical Stack & Constraints**: 在 "使用方式" 后插入此小节，结合各自技能上下文写 1-2 条强制约束。
3. **Few-Shot 最佳范例**: 在 "注意事项" 后插入此小节，至少包含一对简单的 `🟢 正向范例 (Do)` 和 `🔴 反向范例 (Don't)`。

## 验收标准 (AC)
- [ ] 所有旧版 `SKILL.md` (总计应在 10 个左右) 已完整包含 3 大新增结构（YAML globs, Tech Stack, Few-Shot）。
- [ ] 确保所有的修改依然能通过 `test.ps1`/`test.sh` 的结构检查。

## 注意事项
1. 这个任务工作量较大，因为需要修改十几个文件。你可以编写自动化替换脚本批量处理（如 Python / Node），或者如果不多，逐个快速手动补全也可以（如果嫌啰嗦可以只提供占位符样例 `[TODO: 具体范例]` 交给后人完善，但**结构必须到位**）。
2. 只要文件不抛错、格式对齐，就算达标。
