# [Skills Engineer] T-003: 新增 Skill — project-planning

> **优先级:** P1
> **前置:** 无
> **分发时间:** 2026-03-09

---

## 任务目标

在 `skills/` 目录下新建 `project-planning` Skill，为 AI Agent 提供项目规划的系统化方法论。该 Skill 应覆盖从需求分析、用户故事拆解、任务分解（WBS）到技术方案输出的完整流程，并包含实用的文档模板，使 Agent 能在收到模糊需求时引导用户输出清晰的、可执行的项目计划。

## 已有代码（勿修改，只读参考）

### `templates/SKILL.template.md`
- SKILL.md 的标准模板，新建 Skill 必须遵循此结构

### `skills/coding-standards/SKILL.md`
- 高质量 Skill 示例，参考其组织方式和详细程度

## 需要创建 / 修改的文件

### `skills/project-planning/SKILL.md`（新建）
- 遵循 `SKILL.template.md` 模板结构
- description 需包含精准的触发关键词（≥3 个）
- 内容应覆盖：需求分析、用户故事、任务拆解、优先级排序、文档模板

## 验收标准 (AC)

- [ ] `skills/project-planning/SKILL.md` 存在且遵循标准模板结构
- [ ] description 包含至少 3 个触发关键词（如"需求分析"、"任务拆解"、"项目规划"等）
- [ ] 包含可直接使用的文档模板（如 PRD 模板、用户故事模板等）
- [ ] 内容实用，不空泛，可指导 Agent 执行具体的项目规划工作流
- [ ] 所有测试通过（build 脚本可正常编译）

## 注意事项

1. 本项目是文档/配置项目，不涉及代码编译测试，但需确保 `build.ps1` 能正常处理新增 Skill
2. **不要修改** 其他已有 Skill 的内容
3. 模板内容要中文为主，技术术语保留英文
