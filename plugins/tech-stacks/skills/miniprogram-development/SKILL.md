---
name: oms-miniprogram-development
description: Expert-level guidance for WeChat Mini Program and cross-platform mini program (Taro/UniApp) development. Covers native WXML/WXSS component-based development, Taro (React syntax) cross-platform adaptation, UniApp (Vue3 syntax) multi-platform compilation, custom component design and communication, wx.request network abstraction, subpackage loading strategies, preloading optimization, setData performance optimization, virtual lists and long list rendering, wx.login authentication flow, privacy policy compliance declarations, and experience score optimization. Activates when users write mini program pages, design custom components, wrap network requests, configure subpackage loading, optimize rendering performance, handle login authorization, adapt to multiple platforms, or prepare for mini program review. Even if the user does not explicitly mention mini programs, activate when keywords such as WXML, WXSS, app.json, project.config.json, wx.request, wx.login, setData, triggerEvent, Taro, UniApp, subpackage, Subpackage, Component constructor, Page constructor, getApp, WXS are involved.
globs: ["project.config.json", "project.private.config.json", "ext.json", "sitemap.json", "app.json", "app.js", "app.ts", "src/**/*.vue", "src/**/*.wxml", "src/**/*.wxss", "src/**/*.wxs", "**/*.wxml", "**/*.wxss", "taro.config.ts", "pages.json"]
---

# Skill: miniprogram-development

Guide the AI Assistant to generate high-quality, performant, and compliant code for WeChat Mini Program and cross-platform mini program projects.

## Applicable Scenarios

Automatically apply this specification when the conversation involves any of the following topics:
- WeChat Mini Program native development (WXML/WXSS/JS/TS)
- Taro cross-platform development (React syntax compiling to multiple platforms)
- UniApp cross-platform development (Vue3 syntax compiling to multiple platforms)
- Custom component design and component communication
- Network request abstraction and login authentication
- Subpackage loading, preloading, and package size optimization
- setData performance optimization and long list rendering
- Privacy policy and review compliance

---

## Tech Stack & Constraints

- **Platform**: WeChat Mini Program Base Library 2.25+ / Taro 3.6+ / UniApp (Vue3)
- **Core Principles**:

### 1. Sandbox Environment Restrictions
Mini programs run in an isolated sandbox without browser APIs like `window` or `document`. All DOM manipulation is achieved through WXML templates + `setData`. Cross-platform frameworks (Taro/UniApp) handle differences at compile time, but developers must still be aware of platform-specific APIs.

### 2. Package Size Limits
The main package must not exceed 2MB, individual subpackages must not exceed 2MB, and the total must not exceed 20MB. Static resources like images and fonts must be uploaded to a CDN; storing them locally in the project is prohibited. Projects exceeding the limit must adopt a subpackage strategy.

### 3. Minimize setData
`setData` is the core performance bottleneck of mini programs — it serializes data from the logic layer and transmits it to the rendering layer. Each call should only transmit the minimal changed data set; wholesale replacement of the `data` object is prohibited. A single `setData` call should not exceed 256KB of data.

### 4. Concurrent Request Limits
Mini programs have a 10-concurrent-request limit for simultaneous network requests. Issuing requests one by one in a loop is prohibited; use batch APIs or `Promise.all` to control concurrency.

### 5. Privacy Compliance First
Before calling any API involving user privacy (phone number, geolocation, photo album), you must ensure the privacy policy has been presented and user consent obtained. The `requiredPrivateInfos` field must be correctly declared in `app.json`.

---

## Advanced Topics Quick Reference

For detailed guides on the following topics, refer to the `references/` directory. When encountering related requirements, read the corresponding file for the complete specification.

| Topic | Reference File | When to Read |
|-------|---------------|--------------|
| Taro Cross-Platform Adaptation | `references/taro.md` | Involving Taro React development, multi-platform compilation, platform differences |
| UniApp Cross-Platform Adaptation | `references/uniapp.md` | Involving UniApp Vue3 development, conditional compilation, platform adaptation |
| Performance Optimization | `references/performance.md` | Involving setData optimization, virtual lists, rendering performance |
| Subpackage Loading | `references/subpackage.md` | Involving subpackage strategies, preloading, package size optimization |
| Login & Security | `references/auth-security.md` | Involving wx.login flow, Token management, privacy compliance |

---

## Execution Steps

### Step 1: Requirements Analysis & Technology Selection
- Clarify target platforms (WeChat only or multi-platform: Alipay/Baidu/ByteDance)
- Choose technology solution (native for WeChat-only, Taro for React teams, UniApp for Vue teams)
- Evaluate package size; plan subpackages in advance if exceeding 2MB

### Step 2: Project Structure & Component Design
- Organize code by page modules (`pages/` + `components/`)
- Custom components receive data via `properties` and communicate upward via `triggerEvent`
- Use `mobx-miniprogram` or a simple Store pattern for cross-level state
- Extract shared logic into `utils/` (request, auth, storage)

### Step 3: Code Generation
- Unify network request abstraction with Token handling, error handling, and retry logic
- Configure subpackages in the `subpackages` field of `app.json`
- Evaluate whether virtual lists are needed for list scenarios (`<recycle-view>` or `skyline`)
- Confirm all `setData` calls transmit only the minimal change set

### Step 4: Optimization & Review
- Achieve full score on the Developer Tools "Experience Score"
- Ensure complete privacy policy declarations with clear permission usage descriptions
- Test critical flows on real devices via preview (especially payment and authorization)

---

## Few-Shot Examples

### Positive Example (Do)
```javascript
// Network request abstraction: unified Token injection, error handling, type constraints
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
          reject(new Error('Login expired'));
        } else {
          reject(new Error(res.data?.message || 'Request failed'));
        }
      },
      fail: (err) => reject(new Error(err.errMsg || 'Network error')),
    });
  });
};

// Precise setData updates: only transmit changed paths
Page({
  data: {
    userInfo: { name: '', avatar: '' },
    todoList: [],
  },
  updateUserName(name) {
    // Correct: path-based update, only transmit changed fields
    this.setData({ 'userInfo.name': name });
  },
  toggleTodoItem(index) {
    const key = `todoList[${index}].completed`;
    this.setData({ [key]: !this.data.todoList[index].completed });
  },
});
```

### Negative Example (Don't)
```javascript
// No request abstraction, no error handling, hardcoded URL
Page({
  data: { list: [] },
  onLoad() {
    // Error 1: Hardcoded URL
    // Error 2: No Token injection
    // Error 3: No error handling
    wx.request({
      url: 'https://api.example.com/list',
      success: (res) => {
        // Error 4: setData wholesale replacement, transmitting large amounts of unnecessary data
        this.setData(res.data);
      },
    });

    // Error 5: Issuing requests one by one in a loop, exceeding the 10-concurrent-request limit
    for (let i = 0; i < 50; i++) {
      wx.request({ url: `https://api.example.com/item/${i}` });
    }
  },
});
```

---

## References

- [WeChat Mini Program Official Documentation](https://developers.weixin.qq.com/miniprogram/dev/framework/)
- [Taro Official Documentation](https://docs.taro.zone/)
- [UniApp Official Documentation](https://uniapp.dcloud.net.cn/)
- [Mini Program Performance Optimization Guide](https://developers.weixin.qq.com/miniprogram/dev/framework/performance/)
- [Mini Program Privacy Policy Development Guide](https://developers.weixin.qq.com/miniprogram/dev/framework/user-privacy/)
