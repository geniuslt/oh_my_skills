# 小程序性能优化指南

## 目录
1. [setData 优化](#setdata-优化)
2. [渲染优化](#渲染优化)
3. [启动优化](#启动优化)
4. [内存管理](#内存管理)
5. [体验评分](#体验评分)
6. [检查清单](#检查清单)

---

## setData 优化

`setData` 是小程序最核心也最容易出问题的 API。它将数据从逻辑层（JsCore）序列化后通过 Native 桥传输到渲染层（WebView），这个跨线程通信是性能瓶颈。

### 黄金法则

```
每次 setData 只传变更的最小数据集，单次不超过 256KB
```

### 路径更新

```javascript
// 正确：只更新变更的字段（路径更新）
this.setData({
  'userInfo.name': '张三',
});

// 正确：更新列表中某一项
this.setData({
  [`todoList[${index}].completed`]: true,
});

// 错误：替换整个对象
this.setData({
  userInfo: { ...this.data.userInfo, name: '张三' },
});

// 错误：替换整个列表
this.setData({
  todoList: this.data.todoList.map((item, i) =>
    i === index ? { ...item, completed: true } : item
  ),
});
```

### 合并 setData

```javascript
// 错误：连续多次 setData
this.setData({ name: '张三' });
this.setData({ age: 25 });
this.setData({ city: '北京' });

// 正确：合并为一次
this.setData({
  name: '张三',
  age: 25,
  city: '北京',
});
```

### 避免后台页面 setData

```javascript
// 页面不可见时不要 setData
Page({
  data: { isActive: true },

  onShow() {
    this.data.isActive = true;
    // 恢复可见时同步数据
    if (this._pendingData) {
      this.setData(this._pendingData);
      this._pendingData = null;
    }
  },

  onHide() {
    this.data.isActive = false;
  },

  updateData(newData) {
    if (this.data.isActive) {
      this.setData(newData);
    } else {
      // 缓存更新，等页面可见时再同步
      this._pendingData = { ...this._pendingData, ...newData };
    }
  },
});
```

---

## 渲染优化

### 长列表处理

```json
// 方案 1：使用 recycle-view 虚拟列表组件
{
  "usingComponents": {
    "recycle-view": "miniprogram-recycle-view/recycle-view",
    "recycle-item": "miniprogram-recycle-view/recycle-item"
  }
}
```

```xml
<!-- 虚拟列表：只渲染可见区域的 item -->
<recycle-view
  batch="{{batchSetRecycleData}}"
  id="recycleId"
  height="{{windowHeight}}"
>
  <recycle-item wx:for="{{recycleList}}" wx:key="id">
    <view class="item">{{item.title}}</view>
  </recycle-item>
</recycle-view>
```

```javascript
// 方案 2：手动分页加载 + IntersectionObserver 触底检测
Page({
  data: {
    list: [],
    page: 1,
    hasMore: true,
    loading: false,
  },

  onReady() {
    this.createIntersectionObserver()
      .relativeToViewport({ bottom: 100 })
      .observe('#load-trigger', () => {
        if (!this.data.loading && this.data.hasMore) {
          this.loadMore();
        }
      });
  },

  async loadMore() {
    this.setData({ loading: true });
    const newItems = await fetchList(this.data.page);
    this.setData({
      [`list[${this.data.list.length}]`]: newItems, // 追加而非替换
      page: this.data.page + 1,
      hasMore: newItems.length >= 20,
      loading: false,
    });
  },
});
```

### WXS 脚本优化

WXS 运行在渲染层，处理轻量级的数据格式化可以避免跨线程通信。

```xml
<!-- utils.wxs -->
<wxs module="utils">
  module.exports = {
    formatPrice: function(price) {
      return (price / 100).toFixed(2);
    },
    truncate: function(str, len) {
      return str.length > len ? str.substring(0, len) + '...' : str;
    }
  };
</wxs>

<!-- 在模板中使用 -->
<wxs src="./utils.wxs" module="utils" />
<text>{{utils.formatPrice(item.price)}}</text>
<text>{{utils.truncate(item.title, 20)}}</text>
```

### wx:key 优化

```xml
<!-- 正确：使用唯一标识字段 -->
<view wx:for="{{list}}" wx:key="id">
  <text>{{item.title}}</text>
</view>

<!-- 错误：使用 index 作为 key（列表变化时性能差） -->
<view wx:for="{{list}}" wx:key="index">
  <text>{{item.title}}</text>
</view>

<!-- 错误：不设 key（每次全部重新渲染） -->
<view wx:for="{{list}}">
  <text>{{item.title}}</text>
</view>
```

### 图片优化

```xml
<!-- lazy-load：图片进入可视区域才加载 -->
<image
  src="{{item.imageUrl}}"
  lazy-load
  mode="aspectFill"
  style="width: 200rpx; height: 200rpx;"
/>

<!-- webp 格式：体积更小 -->
<!-- 微信 CDN 自动转换：在 URL 后加 /format/webp -->
```

---

## 启动优化

### 按需注入

```json
// app.json — 启用按需注入，不用的组件不加载
{
  "lazyCodeLoading": "requiredComponents"
}
```

### 初始渲染缓存

```json
// 页面配置 — 首次打开后缓存渲染结果
{
  "initialRenderingCache": "static"
}
```

### onLaunch 优化

```javascript
// app.js
App({
  onLaunch() {
    // 正确：只做必要的同步初始化
    this.initGlobalConfig();

    // 正确：异步操作不阻塞启动
    this.checkUpdate();
    this.silentLogin();
  },

  // 错误：不要在 onLaunch 中做同步网络请求
  // onLaunch() {
  //   const res = wx.request(...) // 阻塞！
  // }
});
```

---

## 内存管理

### 页面栈管理

```javascript
// 小程序页面栈最多 10 层
// 适时使用 redirectTo 替代 navigateTo
wx.redirectTo({ url: '/pages/result/result' }); // 替换当前页
wx.navigateBack({ delta: 2 }); // 返回多层

// 检查页面栈深度
const pages = getCurrentPages();
if (pages.length >= 8) {
  wx.redirectTo({ url: targetUrl }); // 栈太深，用替换
} else {
  wx.navigateTo({ url: targetUrl }); // 正常跳转
}
```

### 定时器清理

```javascript
Page({
  data: {},
  _timers: [],

  onLoad() {
    const timer = setInterval(() => {
      this.refreshData();
    }, 5000);
    this._timers.push(timer);
  },

  onUnload() {
    // 页面销毁时清理所有定时器
    this._timers.forEach(clearInterval);
    this._timers = [];
  },
});
```

---

## 体验评分

微信开发者工具内置的「体验评分」（Audits）会检查以下项目：

| 检查项 | 扣分原因 | 优化方法 |
|--------|---------|----------|
| setData 数据量 | 单次超过 256KB | 路径更新 + 分页加载 |
| 图片大小 | 图片文件过大 | CDN + webp + 适当尺寸 |
| WXML 节点数 | 页面节点超过 1000 | 虚拟列表 + 按需渲染 |
| 网络请求 | 请求过多或过慢 | 合并请求 + 缓存 |
| 首屏时间 | 首屏渲染超过 3s | 骨架屏 + 按需注入 + 预加载 |
| 未使用组件 | 注册了但未使用 | 清理 usingComponents |

---

## 检查清单

### 编码阶段
- [ ] `setData` 只传最小变更数据集
- [ ] 长列表使用虚拟列表或分页加载
- [ ] 图片使用 `lazy-load` + CDN
- [ ] `wx:key` 使用唯一标识而非 `index`
- [ ] 不在 `onPageScroll` 中频繁 `setData`

### 构建阶段
- [ ] `app.json` 启用 `lazyCodeLoading`
- [ ] 分包配置合理，主包 < 2MB
- [ ] 静态资源已上传 CDN
- [ ] 删除未使用的页面和组件

### 发布阶段
- [ ] 开发者工具「体验评分」≥ 90 分
- [ ] 真机预览无明显卡顿
- [ ] 首屏加载 < 3 秒
- [ ] 页面切换流畅无白屏
