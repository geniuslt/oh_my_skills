# Vue 3 + Element Plus Component Encapsulation Patterns

> This file contains the most common component encapsulation patterns in admin panel development, for Agents to reference when generating component code.

---

## 1. Dialog/Drawer Component Encapsulation

Dialog components are the most frequently encapsulated pattern in admin panels. Core principle: **Visibility is controlled by the parent component; the dialog itself does not hold display state**.

### Standard Template

```vue
<script setup lang="ts">
// Use defineModel for two-way binding of visibility
const visible = defineModel<boolean>('visible', { default: false })

interface Props {
  title?: string
  width?: string | number
}

const props = withDefaults(defineProps<Props>(), {
  title: 'Dialog Title',
  width: '600px',
})

const emit = defineEmits<{
  confirm: []
  cancel: []
}>()

function handleConfirm() {
  emit('confirm')
  visible.value = false
}

function handleCancel() {
  emit('cancel')
  visible.value = false
}
</script>

<template>
  <el-dialog
    v-model="visible"
    :title="props.title"
    :width="props.width"
    destroy-on-close
    @close="handleCancel"
  >
    <slot />
    <template #footer>
      <el-button @click="handleCancel">Cancel</el-button>
      <el-button type="primary" @click="handleConfirm">Confirm</el-button>
    </template>
  </el-dialog>
</template>
```

### Usage

```vue
<script setup lang="ts">
const dialogVisible = ref(false)
</script>

<template>
  <el-button @click="dialogVisible = true">Open Dialog</el-button>
  <MyDialog v-model:visible="dialogVisible" @confirm="handleSave">
    <p>Dialog content</p>
  </MyDialog>
</template>
```

---

## 2. Search Form + Table Linkage Component

### Standard Template

```vue
<script setup lang="ts">
import type { FormInstance } from 'element-plus'

// ---- Type Definitions ----
interface QueryParams {
  keyword: string
  status: string
  page: number
  pageSize: number
}

interface TableItem {
  id: number
  name: string
  status: string
  createdAt: string
}

// ---- State ----
const formRef = ref<FormInstance>()
const loading = ref(false)
const tableData = ref<TableItem[]>([])
const total = ref(0)

const queryParams = reactive<QueryParams>({
  keyword: '',
  status: '',
  page: 1,
  pageSize: 20,
})

// ---- Methods ----
async function fetchData() {
  loading.value = true
  try {
    const { data, total: t } = await api.getList(queryParams)
    tableData.value = data
    total.value = t
  } finally {
    loading.value = false
  }
}

function handleSearch() {
  queryParams.page = 1
  fetchData()
}

function handleReset() {
  formRef.value?.resetFields()
  handleSearch()
}

function handlePageChange(page: number) {
  queryParams.page = page
  fetchData()
}

onMounted(() => fetchData())
</script>

<template>
  <!-- Search Area -->
  <el-form ref="formRef" :model="queryParams" inline>
    <el-form-item label="Keyword" prop="keyword">
      <el-input v-model="queryParams.keyword" placeholder="Enter keyword" clearable />
    </el-form-item>
    <el-form-item label="Status" prop="status">
      <el-select v-model="queryParams.status" placeholder="All" clearable>
        <el-option label="Active" value="active" />
        <el-option label="Inactive" value="inactive" />
      </el-select>
    </el-form-item>
    <el-form-item>
      <el-button type="primary" @click="handleSearch">Search</el-button>
      <el-button @click="handleReset">Reset</el-button>
    </el-form-item>
  </el-form>

  <!-- Table Area -->
  <el-table v-loading="loading" :data="tableData" border>
    <el-table-column prop="name" label="Name" />
    <el-table-column prop="status" label="Status">
      <template #default="{ row }">
        <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
          {{ row.status === 'active' ? 'Active' : 'Inactive' }}
        </el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="createdAt" label="Created At" />
    <el-table-column label="Actions" width="200">
      <template #default="{ row }">
        <el-button link type="primary" @click="handleEdit(row)">Edit</el-button>
        <el-popconfirm title="Confirm delete?" @confirm="handleDelete(row.id)">
          <template #reference>
            <el-button link type="danger">Delete</el-button>
          </template>
        </el-popconfirm>
      </template>
    </el-table-column>
  </el-table>

  <!-- Pagination -->
  <el-pagination
    v-model:current-page="queryParams.page"
    :page-size="queryParams.pageSize"
    :total="total"
    layout="total, prev, pager, next"
    @current-change="handlePageChange"
  />
</template>
```

---

## 3. Advanced Form Encapsulation (Multi-Step / Dynamic Fields)

### Dynamic Form Item Template

```vue
<script setup lang="ts">
interface FormItem {
  key: string
  value: string
}

const formData = reactive({
  name: '',
  items: [{ key: '', value: '' }] as FormItem[],
})

function addItem() {
  formData.items.push({ key: '', value: '' })
}

function removeItem(index: number) {
  formData.items.splice(index, 1)
}
</script>

<template>
  <el-form :model="formData" label-width="100px">
    <el-form-item label="Name" prop="name" :rules="[{ required: true, message: 'Required' }]">
      <el-input v-model="formData.name" />
    </el-form-item>

    <el-form-item
      v-for="(item, index) in formData.items"
      :key="index"
      :label="`Config Item ${index + 1}`"
      :prop="`items.${index}.key`"
      :rules="[{ required: true, message: 'Required' }]"
    >
      <div style="display: flex; gap: 8px; width: 100%">
        <el-input v-model="item.key" placeholder="Key" />
        <el-input v-model="item.value" placeholder="Value" />
        <el-button :icon="Delete" circle @click="removeItem(index)" />
      </div>
    </el-form-item>

    <el-form-item>
      <el-button :icon="Plus" @click="addItem">Add Config Item</el-button>
    </el-form-item>
  </el-form>
</template>
```
