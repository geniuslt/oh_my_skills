# App Store 审核清单

## 目录
1. [提审前检查清单](#提审前检查清单)
2. [常见拒审原因与对策](#常见拒审原因与对策)
3. [隐私合规](#隐私合规)
4. [性能与稳定性](#性能与稳定性)
5. [元数据要求](#元数据要求)

---

## 提审前检查清单

### 功能完整性
- [ ] App 功能完整，无明显 Bug 或崩溃
- [ ] 所有按钮和链接可点击且有响应
- [ ] 登录/注册流程完整可用（含第三方登录）
- [ ] 网络异常有合理的错误提示和重试机制
- [ ] 深链接（Universal Links）正常工作

### 隐私与权限
- [ ] Info.plist 中所有权限声明都有清晰的中文/英文用途描述
- [ ] 首次请求权限时有前置说明（告知用户为什么需要此权限）
- [ ] 隐私清单（PrivacyInfo.xcprivacy）已配置
- [ ] 未使用已废弃的隐私 API
- [ ] App Tracking Transparency（ATT）弹窗在合适时机显示

### 设计规范
- [ ] 支持所有目标设备尺寸（iPhone SE ~ iPhone 16 Pro Max）
- [ ] 支持 Dynamic Type（字体大小跟随系统设置）
- [ ] 支持 Dark Mode（或明确声明不支持）
- [ ] 关键操作有 Accessibility Label
- [ ] 遵循 Human Interface Guidelines

### 支付相关
- [ ] 虚拟商品/服务使用 StoreKit（IAP），不使用第三方支付
- [ ] 订阅有明确的价格说明和取消方式
- [ ] 恢复购买功能正常工作
- [ ] 免费试用期说明清晰

### 第三方 SDK
- [ ] 所有第三方 SDK 的隐私说明已纳入隐私清单
- [ ] 未使用私有 API
- [ ] 第三方登录（如微信、Google）有 Apple Sign In 选项

---

## 常见拒审原因与对策

### Guideline 2.1 — App Completeness
**原因：** App 存在明显 Bug、崩溃、或功能不完整（占位内容、lorem ipsum）。

**对策：**
- 提审前在真机上完整测试所有流程
- 清除所有占位文字和测试数据
- 确保演示账号（Demo Account）可用且在审核备注中提供

### Guideline 2.3 — Accurate Metadata
**原因：** App 截图、描述、标题与实际功能不符。

**对策：**
- 截图必须是 App 真实界面
- 描述中声明的功能必须全部可用
- 不夸大功能范围

### Guideline 3.1.1 — In-App Purchase
**原因：** 虚拟商品/服务绕过 IAP 使用第三方支付。

**对策：**
- 所有虚拟内容交易走 StoreKit
- 实体商品/服务（如外卖配送）可用第三方支付
- 阅读器 App（Reader App）有特殊豁免规则

### Guideline 4.0 — Design
**原因：** UI 使用 Web 页面伪装原生、功能过于简单（像网页包装）。

**对策：**
- 核心功能使用原生 UI 组件
- App 有足够的原生功能和交互价值

### Guideline 5.1.1 — Data Collection and Storage
**原因：** 收集用户数据但未说明用途，或未获得用户同意。

**对策：**
- 隐私政策链接有效且内容完整
- 数据收集前有明确的用户授权
- 隐私清单（Privacy Manifest）正确配置

### Guideline 5.1.2 — Data Use and Sharing
**原因：** App Privacy 营养标签与实际数据使用不符。

**对策：**
- 在 App Store Connect 中如实填写 Privacy Nutrition Label
- 所有第三方 SDK 的数据收集情况都要声明

---

## 隐私合规

### Privacy Manifest（iOS 17+）

从 2024 年 5 月起，App 和第三方 SDK 必须声明 Privacy Manifest。

```xml
<!-- PrivacyInfo.xcprivacy -->
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "...">
<plist version="1.0">
<dict>
    <key>NSPrivacyTracking</key>
    <false/>
    <key>NSPrivacyTrackingDomains</key>
    <array/>
    <key>NSPrivacyCollectedDataTypes</key>
    <array>
        <dict>
            <key>NSPrivacyCollectedDataType</key>
            <string>NSPrivacyCollectedDataTypeEmailAddress</string>
            <key>NSPrivacyCollectedDataTypeLinked</key>
            <true/>
            <key>NSPrivacyCollectedDataTypeTracking</key>
            <false/>
            <key>NSPrivacyCollectedDataTypePurposes</key>
            <array>
                <string>NSPrivacyCollectedDataTypePurposeAppFunctionality</string>
            </array>
        </dict>
    </array>
    <key>NSPrivacyAccessedAPITypes</key>
    <array>
        <dict>
            <key>NSPrivacyAccessedAPIType</key>
            <string>NSPrivacyAccessedAPICategoryUserDefaults</string>
            <key>NSPrivacyAccessedAPITypeReasons</key>
            <array>
                <string>CA92.1</string>
            </array>
        </dict>
    </array>
</dict>
</plist>
```

### 必须声明的 API 类型

| API 类别 | 场景 | Reason Code |
|---------|------|-------------|
| File Timestamp | 读取文件修改时间 | DDA9.1 / C617.1 |
| System Boot Time | 计算启动时间 | 35F9.1 |
| Disk Space | 检查可用空间 | E174.1 |
| User Defaults | 存储偏好设置 | CA92.1 |
| Active Keyboards | 检查键盘语言 | 54BD.1 |

---

## 性能与稳定性

### 冷启动优化
- 启动时避免同步阻塞操作（网络请求、大量数据读取）
- 使用 `UILaunchScreen.storyboard` 或 Info.plist 配置启动画面
- 延迟加载非关键模块

### 崩溃监控
- 集成崩溃收集工具（Firebase Crashlytics / Sentry）
- 提审前确保崩溃率 < 1%
- 处理所有 `guard let` / `try?` 失败路径

### 内存管理
- Instruments Leaks 工具检查内存泄漏
- 大图片使用 `UIImage(contentsOfFile:)` 而非 `UIImage(named:)`（后者会缓存）
- 检查 `[weak self]` 在所有闭包中正确使用

---

## 元数据要求

### 截图规格

| 设备 | 尺寸 (px) | 必需 |
|------|-----------|------|
| iPhone 6.9" | 1320 x 2868 | 是 |
| iPhone 6.7" | 1290 x 2796 | 是 |
| iPhone 6.5" | 1284 x 2778 | 是 |
| iPhone 5.5" | 1242 x 2208 | 是 |
| iPad Pro 13" | 2064 x 2752 | 如支持 iPad |
| iPad Pro 12.9" | 2048 x 2732 | 如支持 iPad |

### 审核备注模板

```
Demo Account:
- Email: demo@example.com
- Password: Demo1234

Notes:
- Feature X requires location permission to function.
- In-app purchase can be tested with sandbox account.
- Push notifications require a physical device.
```

### 必填字段
- App 名称（≤ 30 字符）
- 副标题（≤ 30 字符）
- 关键词（≤ 100 字符，逗号分隔）
- 描述（≤ 4000 字符）
- 隐私政策 URL
- 技术支持 URL
- 年龄分级问卷
