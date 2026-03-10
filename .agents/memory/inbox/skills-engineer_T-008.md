---
oms:status: DONE
---

# [Skills Engineer] T-008: 探索 Agent 技能定义业界最佳实践

> **优先级:** P0
> **前置:** 无
> **分发时间:** 2026-03-10

---

## 任务目标
分析并调研当前主流 AI 代码助手（如 Cursor, GitHub Copilot, Windsurf 等）的指令定义、Rules 设定以及自定义技能配置的最佳实践。总结成一份最佳实践报告，并据此优化我们现有的 rules 体系和 Skill 模板。

## 已有代码（勿修改，只读参考）
### rules/
- `language.md`, `thinking.md`, `quality.md`, `safety.md`
### templates/
- `SKILL.template.md`

## 需要创建 / 修改的文件
### docs/best-practices/agent-rules-research.md (新建)
- 调研 Cursor rules、Copilot 配置等业界标准，产出包含洞察与改进建议的总结报告。
### rules/ (可能修改)
- 根据调研结果，更新全局 rules 以符合业界最佳实践。
### templates/SKILL.template.md (可能修改)
- 根据调研结果增强或重构技能编写模板。

## 验收标准 (AC)
- [ ] 产出书面调研报告，涵盖主流工具的指令最佳实践。
- [ ] 将提炼出的指导原则应用并更新到本项目的 `rules/` 和模板中。
- [ ] 确保所有的修改依然能通过 `test.ps1`/`test.sh` 的结构检查。

## 注意事项
1. 不要为了修改而修改，只吸收那些真正有助于大模型更稳定、高质输出的约束规则。
2. **重点**放在：如何写出让大模型不易犯错、不幻觉的 Prompt。
