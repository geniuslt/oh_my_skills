---
name: oms-vue-element-plus
description: Best practices for Vue 3 + Element Plus, guiding AI Agents to write high-quality admin panel UI components. Triggered when users need to generate admin pages, form validation, data tables, dialog encapsulation, component two-way binding, or Element Plus theme customization. When the user mentions "vue", "vue3", "element plus", "admin panel", "backend management", "admin", "form", "table", "el-form", "el-table", "el-dialog", "defineModel", "composition api", or any intent involving Element Plus component development, this Skill must be used.
globs: ["src/**/*.vue", "src/**/*.ts"]
---

# Skill: oms-vue-element-plus (Vue 3 + Element Plus Best Practices)

Best practices for Vue 3 + Element Plus, guiding AI Agents to write high-quality admin panel UI components. Covers component encapsulation patterns, form-table linkage, two-way binding, and theme customization.

---

## Usage

```bash
# Automatically activated when working with Vue 3 + Element Plus component development
oms-vue-element-plus
```

---

## Technical Stack & Constraints

- **Framework/Library Versions**: Vue 3.4+, Element Plus 2.x, TypeScript
- **Mandatory Requirements**:
  1. Always use `<script setup lang="ts">` Composition API syntax sugar; Options API is prohibited
  2. Dialog/Drawer components must control visibility via `defineModel` two-way binding; hardcoded close logic inside components is prohibited
  3. All component Props and Emits must have TypeScript type declarations
  4. Follow the project's auto-import configuration (`unplugin-vue-components`); use `<el-xxx>` directly in templates without manual imports

---

## Execution Steps

### Step 1: Identify Component Type

Match the user's requirements to the appropriate component pattern, selecting a suitable template from `references/`:

| Component Type | Reference File |
|---------------|---------------|
| Dialog/Drawer encapsulation | `references/component-patterns.md` > Dialog Component |
| Search form + table linkage | `references/component-patterns.md` > Search Form + Table |
| Dynamic form (multi-step / dynamic fields) | `references/component-patterns.md` > Advanced Form |
| Theme customization / dark mode | `references/theme-customization.md` |

### Step 2: Use setup + TypeScript

- Always use `<script setup lang="ts">`
- Declare Props with `defineProps<T>()` generics
- Declare Emits with `defineEmits<T>()` generics
- Use `defineModel<T>()` for two-way binding (Vue 3.4+)

### Step 3: Implement Core Interaction Logic

- **Form validation**: Use `el-form`'s `:rules` + `el-form-item`'s `prop`, get the instance via `ref<FormInstance>()` to call `validate()`
- **Table pagination**: Reset `page = 1` on search, preserve filter conditions on page change
- **Dialog lifecycle**: Use `destroy-on-close` or `@open` / `@close` to manage dialog internal state

### Step 4: Icon Usage

Use icons from `@element-plus/icons-vue`, import as components, wrap with `<el-icon>` or pass directly as the `:icon` property.

### Step 5: Theme Customization (If Needed)

Choose the customization method based on `references/theme-customization.md`:
- **Light customization** → CSS variable overrides
- **Deep customization** → SCSS variable overrides
- **Dynamic theming** → Runtime color scale generation utility function

---

## Notes

- Mixing Options API and Composition API in the same project is prohibited
- All Element Plus component type references should use their exported types (e.g., `FormInstance`, `TableInstance`)
- When encapsulating `el-dialog` / `el-drawer`, always manage visibility via `v-model`; calling `dialogVisible = false` inside the component without notifying the parent is prohibited
- Dynamic form item `prop` paths must strictly correspond to the `:model` data structure (e.g., `items.${index}.key`)

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Encapsulate a reusable confirmation dialog component

```vue
<script setup lang="ts">
const visible = defineModel<boolean>('visible', { default: false })

interface Props {
  title?: string
  confirmText?: string
}

const props = withDefaults(defineProps<Props>(), {
  title: 'Confirm Action',
  confirmText: 'Confirm',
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
      <el-button @click="visible = false">Cancel</el-button>
      <el-button type="primary" :loading="loading" @click="handleConfirm">
        {{ props.confirmText }}
      </el-button>
    </template>
  </el-dialog>
</template>
```

### Negative Example (Don't)

**Incorrect approach**: Using Options API + manually emitting to simulate two-way binding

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

**Problems**:
1. Uses outdated Options API, conflicting with the project's Composition API convention
2. Missing TypeScript type declarations, unable to benefit from type checking
3. Manually managing `emit('update:modelValue')` is verbose and error-prone; `defineModel` replaces it in a single line
