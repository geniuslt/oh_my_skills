---
name: vue-element-plus
description: 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。
---

# Skill: vue-element-plus

## 说明
封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。

## 触发条件
- 当需要进行 Vue 3 组件开发或使用 Element Plus 组件库时。
- 当需要实现表单验证、数据双向绑定（v-model）或组件封装时。
- 当涉及 "vue", "vue3", "element plus", "中后台页面" 等关键词时。

## 执行

### Step 1: 使用 setup 和 TypeScript
始终优先使用 Composition API 的 `setup` 语法糖，并声明 `lang="ts"`。
- 示例：`<script setup lang="ts">`

### Step 2: 实现双向绑定 (defineModel)
对于自定义组件，使用 Vue 3.4+ 提供的 `defineModel()` 宏，简化父子组件间的数据流。
- 示例：`const model = defineModel<string>()`

### Step 3: 表单验证 (Form Validation)
- 使用 `el-form` 的 `:rules` 属性绑定校验规则。
- 使用 `el-form-item` 的 `prop` 属性对应数据字段。
- 通过 `ref<FormInstance>()` 获取表单实例并调用 `validate()` 进行异步校验。

### Step 4: 组件自动导入
遵循项目的自动导入配置（`unplugin-vue-components`），直接在模板中使用组件（如 `<el-button>`），无需手动 import。

### Step 5: 图标使用
使用 `@element-plus/icons-vue` 中的图标，推荐以组件形式引入，并通过 `el-icon` 包裹。

## 注意事项

- 避免在同个项目中混用 Options API。
- 确保所有 Element Plus 组件的使用都符合类型安全要求，使用 `ComponentPublicInstance` 或特定组件类型。
- 封装 `el-dialog` 或 `el-drawer` 时，务必通过 `v-model` 处理好其可见性。
