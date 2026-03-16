# Commit Message 示例库

本文件为 `oms-git-workflow` Skill 的参考资料，按 type 分类提供高质量的 Commit Message 示例。编写提交信息时参照同类型示例。

---

## 1. feat — 新功能

### 简单功能

```
feat(user): 添加用户头像上传功能

- 支持 JPG/PNG 格式，最大 5MB
- 上传后自动裁剪为 200x200 正方形
- 接口: POST /api/v1/user/avatar
```

### 复杂功能

```
feat(payment): 集成支付宝移动端支付

- 新增 AlipayService 封装签名和验签逻辑
- 添加 PaymentCallback 处理异步通知
- 支持退款接口 POST /api/v1/payment/refund
- 新增 payment_records 表记录交易流水

BREAKING CHANGE: PaymentService 接口新增 paymentMethod 参数
关联: T-056
```

### 多模块协作

```
feat(flutter): 添加用户资料编辑页面

- 新增 ProfileEditScreen 及对应 ViewModel
- 支持头像上传和昵称修改
- 接口对接 PUT /api/v1/user/profile

关联: T-023
```

---

## 2. fix — Bug 修复

### 崩溃修复

```
fix(cart): 修复购物车数量为 0 时应用崩溃

根因: CartViewModel.updateQuantity() 未校验负数和零值输入，
导致除零异常传播到 UI 层。

修复: 添加 quantity <= 0 的 Guard Clause，返回错误提示而非崩溃。

关联: #127
```

### 数据问题修复

```
fix(order): 修复并发下单导致库存超卖

根因: 库存扣减未使用数据库行锁，高并发时多个事务同时读取旧值。

修复: 将 UPDATE stock SET amount = amount - ? WHERE amount >= ?
改为 SELECT ... FOR UPDATE 加行锁后再扣减。

关联: T-089
```

### 样式修复

```
fix(ui): 修复 iOS 15 以下底部安全区域遮挡 Tab Bar

- 添加 SafeArea 包裹 BottomNavigationBar
- 仅在 iOS 平台且无物理 Home 键时生效
```

---

## 3. refactor — 重构

```
refactor(auth): 将认证逻辑从 Controller 抽取到 AuthService

动机: LoginController 膨胀到 500+ 行，认证逻辑与 HTTP 处理耦合，
单元测试需要模拟大量 HTTP 上下文。

变更:
- 新增 AuthService 封装 login/logout/refreshToken
- LoginController 仅保留路由绑定和参数校验
- 迁移 8 个相关单元测试到 AuthService.test

无功能变更。
```

---

## 4. perf — 性能优化

```
perf(home): 首页商品列表改为分页懒加载

优化前: 一次性加载全部 500+ 商品，首屏耗时 3.2s
优化后: 每页 20 条 + IntersectionObserver 触底加载，首屏耗时 0.8s

- 新增 PaginationMixin 封装分页逻辑
- 添加骨架屏 Shimmer 组件作为加载占位
```

---

## 5. docs — 文档变更

```
docs(api): 补充订单模块接口文档

- 新增 POST /api/v1/orders 创建订单接口说明
- 补充错误码 4001~4005 的含义和处理建议
- 添加请求/响应 JSON Schema 示例
```

---

## 6. test — 测试

```
test(auth): 补充登录模块边界测试用例

新增 5 个测试用例:
- 邮箱格式校验（空值/非法格式/超长）
- 密码复杂度校验（纯数字/过短/特殊字符）
- 账户锁定后登录返回 403

覆盖率: auth 模块 78% → 92%
```

---

## 7. chore — 构建/工具

```
chore(deps): 升级 Flutter SDK 到 3.24.0

- 修复 3.22 → 3.24 的 Breaking Changes（Material 3 默认启用）
- 更新 pubspec.lock
- CI 镜像同步升级
```

---

## 8. ci — CI/CD

```
ci: 添加 PR 合并前自动化检查流水线

- ESLint + Prettier 格式检查
- 单元测试 + 覆盖率报告（阈值 80%）
- 构建产物大小对比（与 main 分支）
- 失败时自动评论 PR 标注问题行
```

---

## 反面教材汇总

以下是常见的低质量提交信息，**严禁使用**：

| 错误示例 | 问题 |
|----------|------|
| `fix` | 无 scope、无 subject，完全无法追溯 |
| `update` | 不是合法的 type，且无具体内容 |
| `wip` | Work-in-progress 不应该作为正式提交 |
| `修复 bug` | 缺少 type 前缀，且「bug」太笼统 |
| `feat: 新功能` | subject 重复了 type 的语义，等于没说 |
| `fix: fixed the issue` | 没有说明修复了哪个 issue，无法追溯 |
| `各种修改` | 一次提交包含多种不相关改动 |
