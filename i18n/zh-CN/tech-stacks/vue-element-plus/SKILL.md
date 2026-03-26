---
name: oms-vue-element-plus
description: 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的中后台 UI 组件。在用户需要生成中后台页面、表单验证、数据表格、弹窗封装、组件双向绑定、Element Plus 主题定制时触发。当用户提到「vue」「vue3」「element plus」「中后台」「后台管理」「admin」「表单」「表格」「el-form」「el-table」「el-dialog」「defineModel」「composition api」或任何涉及 Element Plus 组件开发的意图时，必须使用此 Skill。
globs: ["src/**/*.vue", "src/**/*.ts"]
---

# Skill: oms-vue-element-plus（Vue 3 + Element Plus 最佳实践）

封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的中后台 UI 组件。涵盖组件封装模式、表单表格联动、双向绑定和主题定制。

---

## 使用方式

```bash
# 在涉及 Vue 3 + Element Plus 组件开发时自动激活
oms-vue-element-plus
```

---

## Technical Stack & Constraints（技术栈与约束）

- **框架/库版本**: Vue 3.4+、Element Plus 2.x、TypeScript
- **强制要求**:
  1. 始终使用 `<script setup lang="ts">` 组合式 API 语法糖，禁止 Options API
  2. 弹窗类组件（Dialog / Drawer）通过 `defineModel` 双向绑定控制可见性，禁止内部硬编码关闭逻辑
  3. 所有组件 Props 和 Emits 必须有 TypeScript 类型声明
  4. 遵循项目的自动导入配置（`unplugin-vue-components`），模板中直接使用 `<el-xxx>` 无需手动 import

---

## 执行步骤

### Step 1: 确认组件类型

识别用户需求对应的组件模式，从 `references/` 中选择合适的模板：

| 组件类型 | 参考文件 |
|---------|---------|
| 弹窗封装（Dialog / Drawer） | `references/component-patterns.md` > 弹窗组件 |
| 搜索表单 + 表格联动 | `references/component-patterns.md` > 搜索表单 + 表格 |
| 动态表单（多步骤 / 动态字段） | `references/component-patterns.md` > 高级表单 |
| 主题定制 / 暗色模式 | `references/theme-customization.md` |

### Step 2: 使用 setup + TypeScript

- 始终使用 `<script setup lang="ts">`
- Props 使用 `defineProps<T>()` 泛型声明
- Emits 使用 `defineEmits<T>()` 泛型声明
- 双向绑定使用 `defineModel<T>()`（Vue 3.4+）

### Step 3: 实现核心交互逻辑

- **表单验证**: 使用 `el-form` 的 `:rules` + `el-form-item` 的 `prop`，通过 `ref<FormInstance>()` 获取实例调用 `validate()`
- **表格分页**: 搜索时重置 `page = 1`，分页切换时保持筛选条件
- **弹窗生命周期**: 使用 `destroy-on-close` 或 `@open` / `@close` 管理弹窗内部状态

### Step 4: 图标使用

使用 `@element-plus/icons-vue` 中的图标，以组件形式引入，通过 `<el-icon>` 包裹或直接作为 `:icon` 属性传入。

### Step 5: 主题定制（如需）

根据 `references/theme-customization.md` 选择定制方式：
- **轻量定制** → CSS 变量覆盖
- **深度定制** → SCSS 变量覆盖
- **动态主题** → 运行时色阶生成工具函数

---

## 注意事项

- 禁止在同一项目中混用 Options API 和 Composition API
- 所有 Element Plus 组件的类型引用使用其导出的类型（如 `FormInstance`、`TableInstance`）
- 封装 `el-dialog` / `el-drawer` 时，务必通过 `v-model` 管理可见性，禁止在组件内部调用 `dialogVisible = false` 后不通知父组件
- 动态表单项的 `prop` 路径必须与 `:model` 数据结构严格对应（如 `items.${index}.key`）

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 封装一个可复用的确认弹窗组件

```vue
<script setup lang="ts">
const visible = defineModel<boolean>('visible', { default: false })

interface Props {
  title?: string
  confirmText?: string
}

const props = withDefaults(defineProps<Props>(), {
  title: '确认操作',
  confirmText: '确认',
})

const emit = defineEmits<{
  confirm: []
}>()

const loading = ref(false)

async function handleConfirm() {
  loading.value = true
  try {
    emit('confirm')
  } finally {
    loading.value = false
    visible.value = false
  }
}
</script>

<template>
  <el-dialog v-model="visible" :title="props.title" width="420px" destroy-on-close>
    <slot />
    <template #footer>
      <el-button @click="visible = false">取消</el-button>
      <el-button type="primary" :loading="loading" @click="handleConfirm">
        {{ props.confirmText }}
      </el-button>
    </template>
  </el-dialog>
</template>
```

### 反向范例 (Don't)

**错误写法**: 使用 Options API + 手动 emit 模拟双向绑定

```vue
<script>
export default {
  props: ['modelValue'],
  emits: ['update:modelValue'],
  methods: {
    close() {
      this.$emit('update:modelValue', false)
    }
  }
}
</script>
```

**问题**:
1. 使用了过时的 Options API，与项目 Composition API 约定冲突
2. 缺少 TypeScript 类型声明，无法享受类型检查
3. 手动管理 `emit('update:modelValue')` 冗余且易出错，`defineModel` 一行即可替代
