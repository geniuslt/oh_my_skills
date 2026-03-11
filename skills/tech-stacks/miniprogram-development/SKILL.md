---
name: "oms:miniprogram-development"
description: 微信小程序 / 跨端小程序 (Taro/UniApp) 开发与调试场景时专属激活。
globs: ["project.config.json", "ext.json", "sitemap.json", "src/**/*.vue", "src/**/*.wxml"]
---

# Skill: 微信小程序开发

微信小程序原生开发的最佳实践和编码规范。

---

## 使用方式

```
开发小程序页面、写 WXML 或者调试真机兼容问题时：
“/skill miniprogram-development 看看我的 app.json 和页面配置，帮我做一个自定义的 NavigationBar”
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：小程序开发的严格域限制标准。

- **框架/库版本**: 微信原生小程序 API、UniApp (Vue3) 或 Taro (React)。
- **强制要求**:
  1. 不可使用 `window`、`document` 等浏览器专属 BOM/DOM API。
  2. 包体积超过 2MB 时必须建议用户引入分包（Subpackage）策略。

---

## 独特环境指南

## 项目结构

```
miniprogram/
├── app.js                        # 应用入口
├── app.json                      # 全局配置
├── app.wxss                      # 全局样式
├── sitemap.json                  # 搜索配置
│
├── pages/                        # 页面
│   ├── index/
│   │   ├── index.js
│   │   ├── index.json
│   │   ├── index.wxml
│   │   └── index.wxss
│   └── detail/
│
├── components/                   # 自定义组件
│   ├── card/
│   │   ├── card.js
│   │   ├── card.json
│   │   ├── card.wxml
│   │   └── card.wxss
│   └── loading/
│
├── utils/                        # 工具函数
│   ├── request.js                # wx.request 封装
│   ├── auth.js                   # 登录/授权
│   └── storage.js                # 本地存储
│
├── services/                     # API 服务层
│   └── api.js
│
├── constants/                    # 常量
│   └── config.js
│
└── packageA/                     # 分包（按需加载）
    └── pages/
```

---

## 组件化规范

### 自定义组件

```json
// card.json
{
  "component": true,
  "usingComponents": {}
}
```

```javascript
// card.js
Component({
  options: {
    multipleSlots: true,
    addGlobalClass: true,    // 允许外部样式影响
  },
  properties: {
    title: { type: String, value: '' },
    image: { type: String, value: '' },
  },
  data: {},
  methods: {
    onTap() {
      this.triggerEvent('tap', { id: this.data.id });
    }
  }
});
```

### 注意事项

- 小程序对并发请求数量有严格限制（10条），切忌在循环中发起网络请求。
- 注意隐私协议声明规则，任何获客 / 收集信息的接口（如手机号、地理位置）前都需确保前置说明。

### 组件通信

- **父 → 子**：通过 `properties` 传值
- **子 → 父**：通过 `triggerEvent` 触发自定义事件
- **跨层级**：使用 `getApp().globalData` 或事件总线
- **复杂状态**：使用 `mobx-miniprogram` 或简单的 Store 模式

---

## 网络请求封装

```javascript
// utils/request.js
const BASE_URL = ''; // 从配置读取，不硬编码

const request = (options) => {
  return new Promise((resolve, reject) => {
    wx.request({
      url: `${BASE_URL}${options.url}`,
      method: options.method || 'GET',
      data: options.data,
      header: {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${wx.getStorageSync('token')}`,
        ...options.header,
      },
      success: (res) => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve(res.data);
        } else if (res.statusCode === 401) {
          // Token 过期，重新登录
          handleTokenExpired();
          reject(new Error('登录过期'));
        } else {
          reject(new Error(res.data?.message || '请求失败'));
        }
      },
      fail: reject,
    });
  });
};

module.exports = { request };
```

---

## 性能优化

### 分包加载

```json
// app.json
{
  "pages": ["pages/index/index"],
  "subpackages": [
    {
      "root": "packageA",
      "pages": ["pages/detail/detail"],
      "independent": false
    }
  ],
  "preloadRule": {
    "pages/index/index": {
      "network": "wifi",
      "packages": ["packageA"]
    }
  }
}
```

### 渲染优化

- 长列表使用 `<recycle-view>` 或虚拟列表
- `setData` 只传必要字段，不传整个 data 对象
- 使用 `wx:key` 提高列表渲染效率
- 图片使用 `lazy-load` 属性
- 避免在 `onPageScroll` 中频繁 `setData`（使用节流）

### 包体积控制

- 主包 ≤ 2MB，总体 ≤ 20MB
- 图片资源上传 CDN，不放本地
- 删除未使用的代码和组件

---

## 登录与授权

```javascript
// utils/auth.js
const login = () => {
  return new Promise((resolve, reject) => {
    wx.login({
      success: (res) => {
        if (res.code) {
          // 发送 code 到后端换取 session
          request({
            url: '/auth/wx-login',
            method: 'POST',
            data: { code: res.code },
          }).then(resolve).catch(reject);
        }
      },
      fail: reject,
    });
  });
};
```

- 使用 `wx.login` 获取临时 code，后端换取 openid/session_key
- Token 存储在 `wx.setStorageSync`
- 用户信息获取使用 `<button open-type="getUserInfo">`（需用户主动触发）

---

## 常用 API 速查

| 场景 | API |
|------|-----|
| 页面导航 | `wx.navigateTo` / `wx.redirectTo` / `wx.switchTab` |
| 网络请求 | `wx.request` |
| 本地存储 | `wx.setStorageSync` / `wx.getStorageSync` |
| 获取位置 | `wx.getLocation`（需配置权限） |
| 扫码 | `wx.scanCode` |
| 支付 | `wx.requestPayment` |
| 分享 | `onShareAppMessage` / `onShareTimeline` |

---

## 常见陷阱

- ❌ 不要在 `setData` 中传递大量数据（单次 ≤ 256KB）
- ❌ 不要在 `app.js` 的 `onLaunch` 中做耗时同步操作
- ❌ 不要忘记在 `app.json` 中声明所需权限（`requiredPrivateInfos`）
- ❌ 不要使用已废弃的 API（如 `wx.getUserInfo` 已改为 `wx.getUserProfile`）
- ❌ 不要在小程序中直接调用第三方域名（需在后台配置合法域名）
- ❌ 不要忽略体验评分（开发者工具 → 审计 → 体验评分）

