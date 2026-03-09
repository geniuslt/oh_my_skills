# [Skills-Engineer] T-005: 新增 Community Skill: `vue-element-plus` — Vue 3 + Element Plus 模式

> **优先级:** P2
> **前置:** 无
> **分发时间:** 2026-03-09

---

## 任务目标
编写一个适用于 Vue 3 + Element Plus 的社区版（Community）Skill，指导代码生成和开发过程遵循最佳实践（如 Composition API, `<script setup>`, Element Plus 组件库规范）。该文件存放于 `community/` 目录下，作为可选的开发引导模板。

## 已有代码（勿修改，只读参考）
### `templates/SKILL.template.md`
- 提供了标准的 Skill 编写框架和必填字段。
### `templates/TEST_SCENARIOS.template.md`
- 提供了标准测试用例的框架。

## 后端 API / 接口约定
### 无
无相关 API。

## 需要创建 / 修改的文件
### `community/vue-element-plus/SKILL.md`（新建）
- 前端技术栈约定：只使用 Vue 3 (Composition API / script setup) + TypeScript + Element Plus。
- 项目结构约定：区分 views, components, composables, stores。
- Element Plus 使用规范：按需引入还是全局引入（通常默认使用自动按需引入 `unplugin-vue-components`），表格/表单的最佳实践。
- 状态管理：Pinia。

### `community/vue-element-plus/TEST_SCENARIOS.md`（新建）
- 至少编写 1 个测试场景，例如：要求 Agent 按照规范生成一个带有分页的 Element Plus `el-table` 组件。

## 测试要求
无自动化单元测试要求，但必须符合结构化验证。

## 验收标准 (AC)
- [ ] 在 `community/vue-element-plus/` 创建符合模板标准的 `SKILL.md`
- [ ] 包含至少 1 个能够验证该 Skill 生效的场景记录于 `TEST_SCENARIOS.md`
- [ ] Description 字段必须包含至少 3 个能够触发该框架的相关技术栈关键字
- [ ] 运行 `test.ps1` 或 `test.sh` 结构验证通过（尽管 test.ps1 默认检查 skills，但需确保其本身结构合规）

## 注意事项
1. 该任务是放在 `community` 目录而不是 `skills` 下，说明它是可选方案，供有特定技术栈需求的项目参考使用。
2. **不要修改** `.agents/` 下的核心流转机制相关的代码。
