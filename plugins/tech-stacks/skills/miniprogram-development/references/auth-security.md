# 小程序登录与安全指南

## 目录
1. [登录流程](#登录流程)
2. [Token 管理](#token-管理)
3. [隐私合规](#隐私合规)
4. [数据安全](#数据安全)
5. [审核合规检查清单](#审核合规检查清单)

---

## 登录流程

### 微信登录标准流程

```
用户点击登录
    ↓
wx.login() → 获取 code（临时凭证，5 分钟有效）
    ↓
将 code 发送到后端服务器
    ↓
后端调用 auth.code2Session → 获取 openid + session_key
    ↓
后端生成自有 Token 返回给小程序
    ↓
小程序存储 Token，后续请求携带
```

### 实现代码

```javascript
// utils/auth.js
const { request } = require('./request');

/**
 * 静默登录：获取 openid，不获取用户信息
 */
const silentLogin = () => {
  return new Promise((resolve, reject) => {
    wx.login({
      success: async (loginRes) => {
        if (!loginRes.code) {
          reject(new Error('wx.login failed'));
          return;
        }

        try {
          const result = await request({
            url: '/auth/wx-login',
            method: 'POST',
            data: { code: loginRes.code },
          });

          // 存储 Token
          wx.setStorageSync('token', result.token);
          wx.setStorageSync('tokenExpiry', result.expiresAt);
          resolve(result);
        } catch (error) {
          reject(error);
        }
      },
      fail: reject,
    });
  });
};

/**
 * 获取手机号（需要用户主动点击 button）
 * <button open-type="getPhoneNumber" bindgetphonenumber="onGetPhone">
 */
const getPhoneNumber = async (e) => {
  if (e.detail.errMsg !== 'getPhoneNumber:ok') {
    throw new Error('用户拒绝授权手机号');
  }

  // 新版 API：使用 code 换取手机号（推荐）
  const result = await request({
    url: '/auth/phone',
    method: 'POST',
    data: { code: e.detail.code },
  });

  return result.phoneNumber;
};

/**
 * 检查登录态是否有效
 */
const checkLogin = () => {
  const token = wx.getStorageSync('token');
  const expiry = wx.getStorageSync('tokenExpiry');

  if (!token || !expiry) return false;

  // 预留 5 分钟缓冲
  return Date.now() < new Date(expiry).getTime() - 5 * 60 * 1000;
};

module.exports = { silentLogin, getPhoneNumber, checkLogin };
```

### App 初始化中的登录

```javascript
// app.js
App({
  globalData: {
    isLoggedIn: false,
  },

  onLaunch() {
    // 静默登录（不阻塞启动）
    this.autoLogin();
  },

  async autoLogin() {
    const { checkLogin, silentLogin } = require('./utils/auth');

    if (checkLogin()) {
      this.globalData.isLoggedIn = true;
      return;
    }

    try {
      await silentLogin();
      this.globalData.isLoggedIn = true;
    } catch (error) {
      console.warn('Auto login failed:', error);
      // 不阻塞，用户需要登录时再引导
    }
  },
});
```

---

## Token 管理

### Token 刷新机制

```javascript
// utils/request.js 中的 Token 刷新逻辑
let isRefreshing = false;
let refreshSubscribers = [];

const onTokenRefreshed = (newToken) => {
  refreshSubscribers.forEach((callback) => callback(newToken));
  refreshSubscribers = [];
};

const addRefreshSubscriber = (callback) => {
  refreshSubscribers.push(callback);
};

const handleTokenExpired = async () => {
  if (isRefreshing) {
    // 正在刷新中，排队等待
    return new Promise((resolve) => {
      addRefreshSubscriber((newToken) => resolve(newToken));
    });
  }

  isRefreshing = true;

  try {
    const { silentLogin } = require('./auth');
    const result = await silentLogin();
    const newToken = result.token;

    onTokenRefreshed(newToken);
    return newToken;
  } catch (error) {
    // 刷新失败，引导用户重新登录
    wx.removeStorageSync('token');
    wx.removeStorageSync('tokenExpiry');
    wx.redirectTo({ url: '/pages/login/login' });
    throw error;
  } finally {
    isRefreshing = false;
  }
};
```

### 安全存储

```javascript
// Token 存储在 Storage（加密存储）
// 微信小程序的 Storage 是沙箱隔离的，但仍需注意：

// 1. 不存储 session_key（只在服务端使用）
// 2. 不存储用户密码
// 3. Token 设置合理的过期时间

// 正确
wx.setStorageSync('token', result.token);

// 错误：不要存储 session_key
// wx.setStorageSync('sessionKey', result.sessionKey);
```

---

## 隐私合规

### 隐私协议声明（2023 年 9 月后必需）

```json
// app.json
{
  "requiredPrivateInfos": [
    "getLocation",
    "chooseAddress",
    "chooseLocation"
  ],
  "__usePrivacyCheck__": true
}
```

### 隐私协议弹窗

```javascript
// 在调用隐私 API 前检查
const checkPrivacy = () => {
  return new Promise((resolve, reject) => {
    if (wx.getPrivacySetting) {
      wx.getPrivacySetting({
        success: (res) => {
          if (res.needAuthorization) {
            // 需要弹窗让用户同意
            resolve(false);
          } else {
            resolve(true);
          }
        },
        fail: () => resolve(true), // 低版本兼容
      });
    } else {
      resolve(true); // 低版本不需要
    }
  });
};
```

```xml
<!-- 隐私协议弹窗组件 -->
<view wx:if="{{showPrivacy}}" class="privacy-popup">
  <view class="privacy-content">
    <text>在使用该功能前，请阅读并同意</text>
    <text class="link" bindtap="openPrivacyContract">
      《用户隐私保护指引》
    </text>
  </view>
  <view class="privacy-actions">
    <button bindtap="rejectPrivacy">拒绝</button>
    <button
      id="agree-btn"
      open-type="agreePrivacyAuthorization"
      bindagreeprivacyauthorization="onAgreePrivacy"
    >
      同意
    </button>
  </view>
</view>
```

### 权限声明说明

```json
// app.json — 权限用途描述（审核必查）
{
  "permission": {
    "scope.userLocation": {
      "desc": "你的位置信息将用于为你推荐附近的门店"
    }
  },
  "requiredPrivateInfos": [
    "getLocation",
    "chooseLocation"
  ]
}
```

---

## 数据安全

### 请求安全

```javascript
// 1. 所有请求必须走 HTTPS
// 2. 域名必须在小程序后台配置白名单
// 3. 不在前端存储或拼接敏感数据

// 错误：前端拼接签名
const sign = md5(appSecret + timestamp); // 泄露密钥！

// 正确：签名在服务端完成
const result = await request({
  url: '/payment/create',
  method: 'POST',
  data: { orderId, amount },
  // 服务端校验 Token 并生成签名
});
```

### 敏感数据加密

```javascript
// 手机号、地址等敏感数据的加密传输
// 微信提供的加密数据解密流程：
// 1. 前端获取 encryptedData + iv
// 2. 将 encryptedData + iv + session_key 发送到后端
// 3. 后端使用 session_key 解密

// 注意：session_key 绝不能传到前端
```

---

## 审核合规检查清单

### 隐私合规
- [ ] `app.json` 中 `requiredPrivateInfos` 完整声明
- [ ] 隐私协议弹窗在调用隐私 API 前展示
- [ ] 隐私协议文档链接有效且内容完整
- [ ] 用户拒绝隐私授权后功能降级处理正常
- [ ] 不强制用户同意隐私协议才能使用基本功能

### 内容合规
- [ ] 不含违规内容（UGC 需有内容审核机制）
- [ ] 不诱导分享（如强制分享才能使用功能）
- [ ] 不引导关注公众号才能使用功能
- [ ] 虚拟支付走微信支付（不引导到外部支付）

### 功能完整性
- [ ] 所有页面功能可用，无空白页面
- [ ] 测试账号可用（如有登录功能）
- [ ] 网络异常有兜底提示
- [ ] 所有按钮可点击且有响应

### 体验要求
- [ ] 启动不超过 5 秒
- [ ] 页面无明显卡顿
- [ ] 不强制索取非必要权限
- [ ] 页面有返回按钮或可手势返回
