---
name: "oms:vue-element-plus"
description: 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。
globs: ["src/**/*.vue", "src/**/*.ts"]
---

# Skill: vue-element-plus

## 说明
封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。

## 使用方式

```
当涉及 "vue", "vue3", "element plus", "中后台页面" 等关键词，
或需要实现表单验证、数据双向绑定（v-model）、组件封装时激活。
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：Vue 3 组合式 API 开发底线。

- **框架/库版本**: Vue 3.4+, Element Plus.
- **强制要求**:
  1. 始终优先使用 Composition API 的 `<script setup lang="ts">` 语法糖。
  2. 弹窗类组件（Dialog/Drawer）务必通过双向绑定控制可见性，不要在内部写死直接关闭。

---

## 执行步骤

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

---

## Few-Shot 最佳范例 (Examples)

### 🟢 正向范例 (Do)
```vue
<!-- 规范：充分利用 Vue 3.4+ 的 defineModel，极大简化父子组件双向绑定 -->
<script setup lang="ts">
const visible = defineModel<boolean>('visible', { default: false })
</script>

<template>
  <el-dialog v-model="visible" title="提示">
    ...
  </el-dialog>
</template>
```

### 🔴 反向范例 (Don't)
```vue
<!-- 错误：还在使用过时的 emit updates 或者 Option API 写法，代码冗长且容易造成单向数据流报警 -->
<script setup>
const props = defineProps(['modelValue']);
const emit = defineEmits(['update:modelValue']);
</script>
```

