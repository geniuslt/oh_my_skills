# 分包加载策略指南

## 目录
1. [核心概念](#核心概念)
2. [分包配置](#分包配置)
3. [预加载策略](#预加载策略)
4. [独立分包](#独立分包)
5. [分包优化实战](#分包优化实战)
6. [常见陷阱](#常见陷阱)

---

## 核心概念

小程序分包加载是将代码拆分为多个包，按需下载的机制。用户打开小程序时只下载主包，进入分包页面时才下载对应分包。

### 体积限制

| 类型 | 限制 |
|------|------|
| 主包 | ≤ 2MB |
| 单个分包 | ≤ 2MB |
| 总体积 | ≤ 20MB（开通后 30MB） |

### 何时需要分包

- 主包体积接近或超过 2MB
- 有明确的功能模块划分（如：首页/商城/个人中心）
- 有低频页面（如：设置/关于/帮助）
- 有重型页面（如：含大量图表的数据分析页）

---

## 分包配置

### 基本配置

```json
// app.json
{
  "pages": [
    "pages/index/index",
    "pages/mine/mine"
  ],
  "subpackages": [
    {
      "root": "packageShop",
      "name": "shop",
      "pages": [
        "pages/list/index",
        "pages/detail/index",
        "pages/cart/index"
      ]
    },
    {
      "root": "packageSettings",
      "name": "settings",
      "pages": [
        "pages/profile/index",
        "pages/about/index",
        "pages/feedback/index"
      ]
    }
  ]
}
```

### 分包后目录结构

```
miniprogram/
├── app.js                    # 主包
├── app.json
├── pages/                    # 主包页面
│   ├── index/
│   └── mine/
├── components/               # 主包组件（跨分包共享）
├── utils/                    # 主包工具（跨分包共享）
│
├── packageShop/              # 商城分包
│   ├── pages/
│   │   ├── list/
│   │   ├── detail/
│   │   └── cart/
│   └── components/           # 分包专用组件
│
└── packageSettings/          # 设置分包
    └── pages/
        ├── profile/
        ├── about/
        └── feedback/
```

### 分包引用规则

```
主包 → 可引用主包内的所有资源
分包 → 可引用自身分包内的资源 + 主包的资源
分包 → 不可引用其他分包的资源
```

---

## 预加载策略

预加载让小程序在用户尚未进入分包页面时，提前在后台下载分包代码。

### 配置预加载

```json
// app.json
{
  "preloadRule": {
    "pages/index/index": {
      "network": "all",
      "packages": ["packageShop"]
    },
    "pages/mine/mine": {
      "network": "wifi",
      "packages": ["packageSettings"]
    }
  }
}
```

### 预加载策略选择

| 策略 | network | 适用场景 |
|------|---------|----------|
| 激进预加载 | `"all"` | 高频进入的分包（如首页→商城） |
| 保守预加载 | `"wifi"` | 低频分包（如设置页面） |
| 不预加载 | 不配置 | 极低频的独立功能 |

### 编程式预加载

```javascript
// 在合适时机手动触发预加载
wx.preDownloadSubpackage({
  packages: ['packageShop'],
  success: () => console.log('Shop package preloaded'),
  fail: (err) => console.warn('Preload failed:', err),
});
```

---

## 独立分包

独立分包可以不依赖主包独立运行，适合功能独立的页面（如活动页、分享落地页）。

### 配置

```json
{
  "subpackages": [
    {
      "root": "packageActivity",
      "name": "activity",
      "independent": true,
      "pages": [
        "pages/promo/index"
      ]
    }
  ]
}
```

### 独立分包限制

```javascript
// 独立分包中 getApp() 可能返回 undefined（主包未加载）
const app = getApp({ allowDefault: true });

// 独立分包不能使用主包的：
// - 公共组件（需复制到独立分包内）
// - 公共工具函数（需复制或使用 npm）
// - 插件（需在独立分包中单独声明）
```

### 独立分包与主包通信

```javascript
// 独立分包：存储数据到本地
wx.setStorageSync('activityData', { source: 'promo', id: 123 });

// 主包：读取独立分包存储的数据
const activityData = wx.getStorageSync('activityData');
if (activityData) {
  // 处理从活动页来的数据
}
```

---

## 分包优化实战

### 步骤 1：分析当前包体积

```bash
# 微信开发者工具 → 详情 → 代码依赖分析
# 查看各文件/模块的体积占比
```

### 步骤 2：识别可分包的模块

```
主包应保留：
├── 首页（tabBar 页面必须在主包）
├── 登录页
├── 公共组件
└── 公共工具函数

可分包的模块：
├── 二级及更深的功能页面
├── 低频使用的页面（设置、关于、帮助）
├── 独立功能（活动页、分享落地页）
└── 重型功能（含大量依赖的页面）
```

### 步骤 3：优化主包体积

```javascript
// 1. 图片资源上 CDN
// 错误
<image src="/static/banner.png" />
// 正确
<image src="https://cdn.example.com/banner.png" />

// 2. 按需引入 npm 包
// 错误：引入整个 lodash
import _ from 'lodash';
// 正确：只引入需要的函数
import debounce from 'lodash/debounce';

// 3. 删除未使用的页面和组件
// 检查 app.json 中是否有不再使用的页面路径
// 检查 usingComponents 中是否有不再使用的组件
```

### 步骤 4：验证分包效果

在开发者工具中确认：
- 主包 ≤ 2MB
- 各分包 ≤ 2MB
- 预加载配置合理
- 分包页面可正常跳转和返回

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| TabBar 页面放在分包中 | 编译错误 | TabBar 页面必须在主包 |
| 分包引用其他分包资源 | 运行报错 | 共享资源放主包 |
| 独立分包依赖主包组件 | 组件加载失败 | 复制组件到独立分包 |
| 预加载太多分包 | 带宽浪费、流量增加 | 只预加载高频分包 |
| 分包路径写错 | 页面 404 | 路径不包含 root 前缀 |
| npm 包被重复打包 | 体积膨胀 | 公共依赖放主包，配置 `optimization.splitChunks` |
