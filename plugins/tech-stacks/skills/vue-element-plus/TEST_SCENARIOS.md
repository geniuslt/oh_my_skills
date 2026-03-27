# Test Scenarios: vue-element-plus

## Scenario 1: Basic Form Component Generation
- **Input**: "Create a login form with username and password fields, add required validation, and use Element Plus styling."
- **Expected Output**: Code containing `el-form`, `el-input`, `rules` (using `FormRules`), and `ref` (using `FormInstance`), structured with `<script setup lang="ts">`.

## Scenario 2: Custom Component v-model Binding
- **Input**: "Create a component called MyInput that wraps Element Plus's el-input and supports two-way binding."
- **Expected Output**: Code using `defineModel()` to pass the parent component's value through to `el-input`.

## Scenario 3: Dialog Component Encapsulation
- **Input**: "Create a user details dialog wrapped in el-dialog, with visibility controlled via defineModel."
- **Expected Output**: Code using `defineModel<boolean>` bound to `el-dialog`'s `v-model`.
