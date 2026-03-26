---
name: oms-miniprogram-development
description: 微信小程序及跨端小程序（Taro/UniApp）开发专家级指导。涵盖小程序原生 WXML/WXSS 组件化开发、Taro（React 语法）跨端适配、UniApp（Vue3 语法）多平台编译、自定义组件设计与通信、wx.request 网络封装、分包加载（Subpackage）策略、预加载（Preload）优化、setData 性能优化、虚拟列表与长列表渲染、wx.login 登录鉴权流程、隐私协议合规声明、体验评分优化。当用户编写小程序页面、设计自定义组件、封装网络请求、配置分包加载、优化渲染性能、处理登录授权、适配多端平台、或准备小程序审核时激活。即使用户未明确提及小程序，只要涉及 WXML、WXSS、app.json、project.config.json、wx.request、wx.login、setData、triggerEvent、Taro、UniApp、分包、Subpackage、Component 构造器、Page 构造器、getApp、WXS 等关键词也应激活。
globs: ["project.config.json", "project.private.config.json", "ext.json", "sitemap.json", "app.json", "app.js", "app.ts", "src/**/*.vue", "src/**/*.wxml", "src/**/*.wxss", "src/**/*.wxs", "**/*.wxml", "**/*.wxss", "taro.config.ts", "pages.json"]
---

# Skill: miniprogram-development

指导 AI Assistant 在微信小程序及跨端小程序项目中生成高质量、性能优良、合规的代码。

## 适用场景

当对话涉及以下任何主题时，自动应用本规范：
- 微信小程序原生开发（WXML/WXSS/JS/TS）
- Taro 跨端开发（React 语法编译多平台）
- UniApp 跨端开发（Vue3 语法编译多平台）
- 自定义组件设计与组件通信
- 网络请求封装与登录鉴权
- 分包加载、预加载与包体积优化
- setData 性能优化与长列表渲染
- 隐私协议与审核合规

---

## 技术栈与约束

- **平台**: 微信小程序基础库 2.25+ / Taro 3.6+ / UniApp (Vue3)
- **核心原则**:

### 1. 沙箱环境限制
小程序运行在独立沙箱中，没有 `window`、`document` 等浏览器 API。所有 DOM 操作通过 WXML 模板 + `setData` 实现。跨端框架（Taro/UniApp）在编译时处理差异，但开发者仍需注意平台特有 API。

### 2. 包体积红线
主包不超过 2MB，单个分包不超过 2MB，总体不超过 20MB。图片、字体等静态资源必须上传 CDN，禁止放在项目本地。超过红线的项目必须引入分包策略。

### 3. setData 最小化
`setData` 是小程序性能的核心瓶颈——它会将数据从逻辑层序列化传输到渲染层。每次调用只传变更的最小数据集，禁止整体替换 `data` 对象。单次 `setData` 数据量不超过 256KB。

### 4. 并发请求限制
小程序对同时发起的网络请求有 10 条并发限制。禁止在循环中逐个发起请求，应使用批量接口或 `Promise.all` 控制并发。

### 5. 隐私合规前置
任何涉及用户隐私的 API（手机号、地理位置、相册）调用前，必须确保隐私协议已弹出并获得用户同意。`requiredPrivateInfos` 字段必须在 `app.json` 中正确声明。

---

## 进阶主题速查

以下主题的详细指南请参阅 `references/` 目录。在遇到相关需求时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Taro 跨端适配 | `references/taro.md` | 涉及 Taro React 开发、多端编译、平台差异 |
| UniApp 跨端适配 | `references/uniapp.md` | 涉及 UniApp Vue3 开发、条件编译、平台适配 |
| 性能优化 | `references/performance.md` | 涉及 setData 优化、虚拟列表、渲染性能 |
| 分包加载 | `references/subpackage.md` | 涉及分包策略、预加载、包体积优化 |
| 登录与安全 | `references/auth-security.md` | 涉及 wx.login 流程、Token 管理、隐私合规 |

---

## 执行步骤

### Step 1: 需求分析与技术选型
- 明确目标平台（微信单端 or 多端：支付宝/百度/字节）
- 选择技术方案（原生适合微信单端、Taro 适合 React 团队、UniApp 适合 Vue 团队）
- 评估包体积，超过 2MB 需提前规划分包

### Step 2: 项目结构与组件设计
- 按页面模块组织代码（`pages/` + `components/`）
- 自定义组件通过 `properties` 接收数据、`triggerEvent` 向上通信
- 跨层级状态用 `mobx-miniprogram` 或简单 Store 模式
- 公共逻辑封装到 `utils/`（request、auth、storage）

### Step 3: 代码生成
- 网络请求统一封装，处理 Token、错误、重试
- 分包配置在 `app.json` 的 `subpackages` 字段
- 列表场景评估是否需要虚拟列表（`<recycle-view>` 或 `skyline`）
- 所有 `setData` 调用确认只传最小变更集

### Step 4: 优化与审核
- 开发者工具「体验评分」跑满分
- 隐私协议声明完整、权限用途说明清晰
- 真机预览测试关键流程（尤其支付和授权）

---

## Few-Shot 范例

### 正向范例 (Do)
```javascript
// 封装网络请求：统一 Token 注入、错误处理、类型约束
const request = (options) => {
  return new Promise((resolve, reject) => {
    const token = wx.getStorageSync('token');
    wx.request({
      url: `${getApp().globalData.baseUrl}${options.url}`,
      method: options.method || 'GET',
      data: options.data,
      header: {
        'Content-Type': 'application/json',
        ...(token ? { 'Authorization': `Bearer ${token}` } : {}),
        ...options.header,
      },
      success: (res) => {
        if (res.statusCode >= 200 && res.statusCode < 300) {
          resolve(res.data);
        } else if (res.statusCode === 401) {
          handleTokenExpired();
          reject(new Error('登录过期'));
        } else {
          reject(new Error(res.data?.message || '请求失败'));
        }
      },
      fail: (err) => reject(new Error(err.errMsg || '网络异常')),
    });
  });
};

// setData 精确更新：只传变更的路径
Page({
  data: {
    userInfo: { name: '', avatar: '' },
    todoList: [],
  },
  updateUserName(name) {
    // 正确：路径更新，只传变更字段
    this.setData({ 'userInfo.name': name });
  },
  toggleTodoItem(index) {
    const key = `todoList[${index}].completed`;
    this.setData({ [key]: !this.data.todoList[index].completed });
  },
});
```

### 反向范例 (Don't)
```javascript
// 网络请求无封装、无错误处理、硬编码 URL
Page({
  data: { list: [] },
  onLoad() {
    // 错误 1：硬编码 URL
    // 错误 2：无 Token 注入
    // 错误 3：无错误处理
    wx.request({
      url: 'https://api.example.com/list',
      success: (res) => {
        // 错误 4：setData 整体替换，传输大量不必要数据
        this.setData(res.data);
      },
    });

    // 错误 5：循环中逐个发起请求，超出 10 条并发限制
    for (let i = 0; i < 50; i++) {
      wx.request({ url: `https://api.example.com/item/${i}` });
    }
  },
});
```

---

## 参考资料

- [微信小程序官方文档](https://developers.weixin.qq.com/miniprogram/dev/framework/)
- [Taro 官方文档](https://docs.taro.zone/)
- [UniApp 官方文档](https://uniapp.dcloud.net.cn/)
- [小程序性能优化指南](https://developers.weixin.qq.com/miniprogram/dev/framework/performance/)
- [小程序隐私协议开发指南](https://developers.weixin.qq.com/miniprogram/dev/framework/user-privacy/)
