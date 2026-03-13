# UniApp 跨端适配指南

## 目录
1. [核心概念](#核心概念)
2. [项目配置](#项目配置)
3. [条件编译](#条件编译)
4. [常用模式](#常用模式)
5. [常见陷阱](#常见陷阱)

---

## 核心概念

UniApp 是一个使用 Vue 语法编写跨端应用的框架，支持编译到微信/支付宝/百度/字节小程序、H5、以及 App（通过 uni-app x 原生渲染）。推荐使用 Vue3 + Composition API + TypeScript。

### 何时选择 UniApp

| 场景 | 推荐 |
|------|------|
| Vue 技术栈团队 | UniApp |
| React 技术栈团队 | Taro |
| 需要编译到 App | UniApp（uni-app x） |
| 仅微信小程序 | 原生开发 |

---

## 项目配置

### 项目结构

```
my-uniapp/
├── pages/
│   ├── index/
│   │   └── index.vue
│   └── detail/
│       └── detail.vue
├── components/
│   └── TodoCard.vue
├── composables/                # Vue3 组合式函数
│   ├── useAuth.ts
│   └── useRequest.ts
├── services/                   # API 服务
│   └── todoService.ts
├── stores/                     # Pinia 状态管理
│   └── userStore.ts
├── static/                     # 静态资源（会被打包）
├── utils/
│   ├── request.ts
│   └── storage.ts
├── pages.json                  # 页面路由 + 全局配置
├── manifest.json               # App 配置
├── uni.scss                    # 全局样式变量
└── App.vue                     # 入口组件
```

### 页面配置

```json
// pages.json
{
  "pages": [
    {
      "path": "pages/index/index",
      "style": {
        "navigationBarTitleText": "首页"
      }
    }
  ],
  "subPackages": [
    {
      "root": "packageA",
      "pages": [
        {
          "path": "pages/list/index",
          "style": { "navigationBarTitleText": "列表" }
        }
      ]
    }
  ],
  "preloadRule": {
    "pages/index/index": {
      "network": "all",
      "packages": ["packageA"]
    }
  },
  "globalStyle": {
    "navigationBarTextStyle": "black",
    "navigationBarBackgroundColor": "#ffffff",
    "backgroundColor": "#f5f5f5"
  }
}
```

---

## 条件编译

UniApp 的条件编译是其核心特性，通过注释语法在编译时裁剪代码。

### JS/TS 条件编译

```typescript
// #ifdef MP-WEIXIN
// 仅在微信小程序中编译
wx.getSystemInfoSync();
// #endif

// #ifdef H5
// 仅在 H5 中编译
window.addEventListener('resize', handleResize);
// #endif

// #ifndef MP-ALIPAY
// 除支付宝小程序外都编译
console.log('Not Alipay');
// #endif

// #ifdef MP-WEIXIN || MP-ALIPAY
// 微信或支付宝小程序中编译
uni.getAccountInfoSync();
// #endif
```

### 模板条件编译

```vue
<template>
  <view class="container">
    <!-- #ifdef MP-WEIXIN -->
    <button open-type="share">分享给好友</button>
    <!-- #endif -->

    <!-- #ifdef H5 -->
    <button @click="copyLink">复制链接</button>
    <!-- #endif -->

    <!-- 通用内容 -->
    <view class="content">{{ title }}</view>
  </view>
</template>
```

### 样式条件编译

```scss
.header {
  padding: 20rpx;

  /* #ifdef MP-WEIXIN */
  padding-top: calc(var(--status-bar-height) + 20rpx);
  /* #endif */

  /* #ifdef H5 */
  padding-top: 20px;
  position: sticky;
  top: 0;
  /* #endif */
}
```

### 文件级条件编译

```
components/
├── ShareButton.vue              # 通用
├── ShareButton.mp-weixin.vue    # 微信专用（自动选用）
└── ShareButton.h5.vue           # H5 专用（自动选用）
```

---

## 常用模式

### 页面组件（Composition API）

```vue
<template>
  <view class="page">
    <view v-if="loading" class="loading">
      <uni-load-more status="loading" />
    </view>
    <view v-else class="list">
      <TodoCard
        v-for="item in todoList"
        :key="item.id"
        :todo="item"
        @toggle="handleToggle"
      />
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { onLoad, onShareAppMessage } from '@dcloudio/uni-app';
import TodoCard from '@/components/TodoCard.vue';
import { todoService } from '@/services/todoService';
import type { Todo } from '@/types';

const todoList = ref<Todo[]>([]);
const loading = ref(true);

onLoad(async () => {
  try {
    todoList.value = await todoService.fetchAll();
  } catch (error) {
    uni.showToast({ title: '加载失败', icon: 'none' });
  } finally {
    loading.value = false;
  }
});

onShareAppMessage(() => ({
  title: '我的待办',
  path: '/pages/index/index',
}));

const handleToggle = async (id: number) => {
  const index = todoList.value.findIndex((t) => t.id === id);
  if (index > -1) {
    todoList.value[index].completed = !todoList.value[index].completed;
    await todoService.update(id, todoList.value[index]);
  }
};
</script>

<style lang="scss" scoped>
.page {
  padding: 24rpx;
}
.list {
  display: flex;
  flex-direction: column;
  gap: 16rpx;
}
</style>
```

### Pinia 状态管理

```typescript
// stores/userStore.ts
import { defineStore } from 'pinia';
import { ref, computed } from 'vue';
import { authService } from '@/services/authService';
import type { User } from '@/types';

export const useUserStore = defineStore('user', () => {
  const user = ref<User | null>(null);
  const token = ref<string>('');

  const isLoggedIn = computed(() => !!token.value);

  async function login(code: string): Promise<void> {
    const result = await authService.wxLogin(code);
    token.value = result.token;
    user.value = result.user;
    uni.setStorageSync('token', result.token);
  }

  function logout(): void {
    user.value = null;
    token.value = '';
    uni.removeStorageSync('token');
  }

  // 初始化：从本地存储恢复
  function init(): void {
    const savedToken = uni.getStorageSync('token');
    if (savedToken) {
      token.value = savedToken;
    }
  }

  return { user, token, isLoggedIn, login, logout, init };
});
```

### 请求封装

```typescript
// utils/request.ts
interface RequestConfig {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE';
  data?: Record<string, unknown>;
  header?: Record<string, string>;
  showLoading?: boolean;
}

const BASE_URL = import.meta.env.VITE_API_BASE_URL || '';

export async function request<T>(config: RequestConfig): Promise<T> {
  if (config.showLoading) {
    uni.showLoading({ title: '加载中' });
  }

  const token = uni.getStorageSync('token');

  try {
    const response = await uni.request({
      url: `${BASE_URL}${config.url}`,
      method: config.method || 'GET',
      data: config.data,
      header: {
        'Content-Type': 'application/json',
        ...(token ? { Authorization: `Bearer ${token}` } : {}),
        ...config.header,
      },
    });

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.data as T;
    }

    if (response.statusCode === 401) {
      uni.removeStorageSync('token');
      uni.reLaunch({ url: '/pages/login/index' });
      throw new Error('登录过期');
    }

    throw new Error(
      (response.data as { message?: string })?.message || '请求失败'
    );
  } finally {
    if (config.showLoading) {
      uni.hideLoading();
    }
  }
}
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 使用 `document.getElementById` | 小程序端运行报错 | 使用 `uni.createSelectorQuery()` |
| `v-html` 在小程序中无效 | 内容不渲染 | 使用 `rich-text` 组件 |
| 忽略 `rpx` 和 `px` 区别 | 多设备显示不一致 | 布局尺寸用 `rpx`，细线用 `1px` |
| 在 `setup()` 中调用 uni API | 时序错误 | 在 `onLoad` / `onReady` 生命周期中调用 |
| Pinia 在小程序页面栈中状态丢失 | 返回页面数据不同步 | 使用 `onShow` 刷新数据 |
| 条件编译注释格式错误 | 代码不被裁剪 | 必须是 `// #ifdef` 而非 `/* #ifdef */` |
