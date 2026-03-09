# 测试场景: vue-element-plus

## 场景 1: 基础表单组件生成
- **输入**: "创建一个包含用户名和密码的登录表单，添加必填验证，并使用 Element Plus 样式。"
- **预期输出**: 包含 `el-form`, `el-input`, `rules` (使用 `FormRules`) 和 `ref` (使用 `FormInstance`) 的代码，结构符合 `<script setup lang="ts">`。

## 场景 2: 自定义组件 v-model 绑定
- **输入**: "封装一个名为 MyInput 的组件，内部包含 Element Plus 的 el-input，支持双向绑定。"
- **预期输出**: 使用 `defineModel()` 将父组件的值透传给 `el-input` 的代码。

## 场景 3: 弹出框组件封装
- **输入**: "创建一个用户详情弹出框，包裹在 el-dialog 中，并通过 defineModel 控制显示隐藏。"
- **预期输出**: 使用 `defineModel<boolean>` 绑定到 `el-dialog` 的 `v-model`。
