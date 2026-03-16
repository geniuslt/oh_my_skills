# Vue 3 + Element Plus 组件封装模式

> 本文件收录中后台开发中最常见的组件封装模式，供 Agent 在生成组件代码时参考。

---

## 1. 弹窗组件封装（Dialog / Drawer）

弹窗类组件是中后台最高频的封装场景。核心原则：**可见性由父组件控制，弹窗自身不持有显示状态**。

### 标准模板

```vue
<script setup lang="ts">
// 使用 defineModel 双向绑定可见性
const visible = defineModel<boolean>('visible', { default: false })

interface Props {
  title?: string
  width?: string | number
}

const props = withDefaults(defineProps<Props>(), {
  title: '弹窗标题',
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
      <el-button @click="handleCancel">取消</el-button>
      <el-button type="primary" @click="handleConfirm">确认</el-button>
    </template>
  </el-dialog>
</template>
```

### 使用方式

```vue
<script setup lang="ts">
const dialogVisible = ref(false)
</script>

<template>
  <el-button @click="dialogVisible = true">打开弹窗</el-button>
  <MyDialog v-model:visible="dialogVisible" @confirm="handleSave">
    <p>弹窗内容</p>
  </MyDialog>
</template>
```

---

## 2. 搜索表单 + 表格联动组件

### 标准模板

```vue
<script setup lang="ts">
import type { FormInstance } from 'element-plus'

// ---- 类型定义 ----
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

// ---- 状态 ----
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

// ---- 方法 ----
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
  <!-- 搜索区域 -->
  <el-form ref="formRef" :model="queryParams" inline>
    <el-form-item label="关键词" prop="keyword">
      <el-input v-model="queryParams.keyword" placeholder="请输入" clearable />
    </el-form-item>
    <el-form-item label="状态" prop="status">
      <el-select v-model="queryParams.status" placeholder="全部" clearable>
        <el-option label="启用" value="active" />
        <el-option label="禁用" value="inactive" />
      </el-select>
    </el-form-item>
    <el-form-item>
      <el-button type="primary" @click="handleSearch">搜索</el-button>
      <el-button @click="handleReset">重置</el-button>
    </el-form-item>
  </el-form>

  <!-- 表格区域 -->
  <el-table v-loading="loading" :data="tableData" border>
    <el-table-column prop="name" label="名称" />
    <el-table-column prop="status" label="状态">
      <template #default="{ row }">
        <el-tag :type="row.status === 'active' ? 'success' : 'danger'">
          {{ row.status === 'active' ? '启用' : '禁用' }}
        </el-tag>
      </template>
    </el-table-column>
    <el-table-column prop="createdAt" label="创建时间" />
    <el-table-column label="操作" width="200">
      <template #default="{ row }">
        <el-button link type="primary" @click="handleEdit(row)">编辑</el-button>
        <el-popconfirm title="确定删除？" @confirm="handleDelete(row.id)">
          <template #reference>
            <el-button link type="danger">删除</el-button>
          </template>
        </el-popconfirm>
      </template>
    </el-table-column>
  </el-table>

  <!-- 分页 -->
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

## 3. 高级表单封装（多步骤 / 动态字段）

### 动态表单项模板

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
    <el-form-item label="名称" prop="name" :rules="[{ required: true, message: '必填' }]">
      <el-input v-model="formData.name" />
    </el-form-item>

    <el-form-item
      v-for="(item, index) in formData.items"
      :key="index"
      :label="`配置项 ${index + 1}`"
      :prop="`items.${index}.key`"
      :rules="[{ required: true, message: '必填' }]"
    >
      <div style="display: flex; gap: 8px; width: 100%">
        <el-input v-model="item.key" placeholder="键" />
        <el-input v-model="item.value" placeholder="值" />
        <el-button :icon="Delete" circle @click="removeItem(index)" />
      </div>
    </el-form-item>

    <el-form-item>
      <el-button :icon="Plus" @click="addItem">添加配置项</el-button>
    </el-form-item>
  </el-form>
</template>
```
