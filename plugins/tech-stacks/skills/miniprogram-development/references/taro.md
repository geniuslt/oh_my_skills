# Taro 跨端适配指南

## 目录
1. [核心概念](#核心概念)
2. [项目配置](#项目配置)
3. [多端差异处理](#多端差异处理)
4. [常用模式](#常用模式)
5. [常见陷阱](#常见陷阱)

---

## 核心概念

Taro 是一个使用 React 语法编写跨端应用的框架，支持编译到微信/支付宝/百度/字节小程序以及 H5。核心原理是将 React 代码编译为各平台的模板语法。

### 何时选择 Taro

| 场景 | 推荐方案 |
|------|----------|
| 仅微信小程序 | 原生开发（简单直接） |
| 微信 + 支付宝 + H5 | Taro（React 团队） |
| 微信 + 支付宝 + H5 | UniApp（Vue 团队） |
| 需要深度原生能力 | 原生 + 适量跨端组件 |

---

## 项目配置

### 项目结构

```
my-taro-app/
├── config/
│   ├── index.ts              # 通用配置
│   ├── dev.ts                # 开发环境
│   └── prod.ts               # 生产环境
├── src/
│   ├── app.ts                # 入口文件
│   ├── app.config.ts         # 全局配置（对应 app.json）
│   ├── app.scss              # 全局样式
│   ├── pages/
│   │   ├── index/
│   │   │   ├── index.tsx
│   │   │   ├── index.config.ts
│   │   │   └── index.scss
│   │   └── detail/
│   ├── components/
│   │   └── Card/
│   │       ├── index.tsx
│   │       └── index.scss
│   ├── services/             # API 服务
│   ├── stores/               # 状态管理
│   └── utils/
├── taro.config.ts
├── tsconfig.json
└── package.json
```

### 全局配置

```typescript
// src/app.config.ts
export default defineAppConfig({
  pages: [
    'pages/index/index',
    'pages/detail/detail',
  ],
  subPackages: [
    {
      root: 'packageA',
      pages: ['pages/list/index'],
    },
  ],
  window: {
    navigationBarTitleText: 'My App',
    navigationBarBackgroundColor: '#ffffff',
  },
  // Taro 3.6+ 支持
  lazyCodeLoading: 'requiredComponents',
});
```

---

## 多端差异处理

### 编译时条件编译

```typescript
// 通过 process.env.TARO_ENV 区分平台
if (process.env.TARO_ENV === 'weapp') {
  // 微信小程序特有逻辑
} else if (process.env.TARO_ENV === 'h5') {
  // H5 特有逻辑
}
```

### 文件级条件编译

```
src/
├── utils/
│   ├── share.ts              # 通用实现
│   ├── share.weapp.ts        # 微信小程序版本（自动选用）
│   └── share.h5.ts           # H5 版本（自动选用）
```

### API 差异抹平

```typescript
import Taro from '@tarojs/taro';

// Taro 统一了大部分 API，但仍有差异
class StorageService {
  static set(key: string, value: unknown): void {
    // Taro.setStorageSync 在各端表现一致
    Taro.setStorageSync(key, value);
  }

  static get<T>(key: string): T | null {
    return Taro.getStorageSync<T>(key) || null;
  }

  // 支付宝小程序不支持同步 API，需要异步兜底
  static async getAsync<T>(key: string): Promise<T | null> {
    try {
      const { data } = await Taro.getStorage({ key });
      return data as T;
    } catch {
      return null;
    }
  }
}
```

### 样式差异

```scss
// 使用 Taro 的编译时 CSS 变量处理多端样式
.container {
  // 小程序中 rpx 自适应，H5 转为 rem
  padding: 32px; // Taro 自动将 px 转为 rpx（小程序）或 rem（H5）

  /* 平台特有样式 */
  /*  #ifdef weapp  */
  background: var(--weui-BG-0);
  /*  #endif  */

  /*  #ifdef h5  */
  max-width: 750px;
  margin: 0 auto;
  /*  #endif  */
}
```

---

## 常用模式

### 页面组件

```tsx
import { View, Text, Image } from '@tarojs/components';
import Taro, { useLoad, useShareAppMessage } from '@tarojs/taro';
import { useState, useCallback } from 'react';

import type { FC } from 'react';

const IndexPage: FC = () => {
  const [list, setList] = useState<Todo[]>([]);
  const [loading, setLoading] = useState(true);

  useLoad(async () => {
    try {
      const data = await todoService.fetchAll();
      setList(data);
    } catch (error) {
      Taro.showToast({ title: '加载失败', icon: 'none' });
    } finally {
      setLoading(false);
    }
  });

  // 分享配置
  useShareAppMessage(() => ({
    title: '我的待办列表',
    path: '/pages/index/index',
  }));

  const handleItemClick = useCallback((id: number) => {
    Taro.navigateTo({ url: `/pages/detail/detail?id=${id}` });
  }, []);

  if (loading) {
    return <View className="loading">加载中...</View>;
  }

  return (
    <View className="index-page">
      {list.map((item) => (
        <View
          key={item.id}
          className="todo-item"
          onClick={() => handleItemClick(item.id)}
        >
          <Text>{item.title}</Text>
        </View>
      ))}
    </View>
  );
};

export default IndexPage;
```

### 请求封装

```typescript
import Taro from '@tarojs/taro';

interface RequestOptions {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE';
  data?: Record<string, unknown>;
  header?: Record<string, string>;
}

const BASE_URL = process.env.TARO_APP_API_BASE_URL || '';

export const request = async <T>(options: RequestOptions): Promise<T> => {
  const token = Taro.getStorageSync('token');

  const response = await Taro.request({
    url: `${BASE_URL}${options.url}`,
    method: options.method || 'GET',
    data: options.data,
    header: {
      'Content-Type': 'application/json',
      ...(token ? { Authorization: `Bearer ${token}` } : {}),
      ...options.header,
    },
  });

  if (response.statusCode >= 200 && response.statusCode < 300) {
    return response.data as T;
  }

  if (response.statusCode === 401) {
    Taro.removeStorageSync('token');
    Taro.redirectTo({ url: '/pages/login/index' });
  }

  throw new Error(
    (response.data as { message?: string })?.message || '请求失败'
  );
};
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 使用 DOM API（querySelector 等） | 编译报错或运行异常 | 使用 Taro.createSelectorQuery() |
| 在 JSX 中使用 `&&` 短路渲染 | 小程序可能渲染出 `0` 或 `false` | 使用三元表达式 `condition ? <X /> : null` |
| H5 和小程序路由混用 | 导航异常 | 统一使用 `Taro.navigateTo` 等 API |
| 忽略 `useReady` 和 `useLoad` 区别 | 时序错误（DOM 未就绪） | 需要 DOM 的操作放 `useReady`，数据加载放 `useLoad` |
| 全局状态用 React Context | 跨页面状态丢失（小程序页面栈独立） | 使用 `zustand` / `mobx` 等外部状态管理 |
| CSS 使用 viewport 单位（vw/vh） | 小程序不支持 | 使用 px（Taro 自动转换） |
