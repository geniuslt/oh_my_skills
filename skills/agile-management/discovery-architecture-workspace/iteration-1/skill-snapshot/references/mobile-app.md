# 移动端 App 架构设计参考指南

本文件为 `oms-discovery-architecture` Skill 的参考资料，当识别到项目为移动端 App 技术栈（Flutter / SwiftUI / Kotlin / React Native 等）时加载。

---

## 状态管理架构设计

移动端架构的核心是**状态管理** — 决定数据如何流动、在哪里持有、如何响应变化。

### 状态分层模板

```
## 状态架构树

### 全局状态 (应用级，跨页面共享)
| 状态名 | 数据内容 | 生命周期 | 持久化 |
|--------|----------|----------|--------|
| AuthState | 用户登录态、Token、角色 | App 生命周期 | 是 (Secure Storage) |
| AppConfigState | 主题、语言、功能开关 | App 生命周期 | 是 (本地存储) |
| {StateName} | {描述} | {生命周期} | {是/否} |

### 页面级状态 (随页面创建/销毁)
| 状态名 | 所属页面 | 数据内容 | 来源 |
|--------|----------|----------|------|
| ProductListState | 商品列表页 | 商品数组、分页信息、筛选条件 | API + 本地缓存 |
| {StateName} | {页面} | {描述} | {来源} |

### 瞬时状态 (UI 级，不持久化)
- 表单输入中间值
- 动画进度
- 下拉刷新/加载更多的 loading 状态
```

### 各框架的状态管理选型参考

| 框架 | 推荐方案 | 适用场景 | 备选 |
|------|----------|----------|------|
| Flutter | Riverpod 2.x | 中大型项目，需要依赖注入 | Bloc（团队偏好事件驱动） |
| SwiftUI | TCA (The Composable Architecture) | 注重可测试性与模块化 | MVVM + Combine |
| Kotlin/Android | MVI + Kotlin Flow | 单向数据流 | MVVM + LiveData |
| React Native | Zustand / Jotai | 轻量灵活 | Redux Toolkit（大型项目） |

---

## 数据实体与本地缓存设计

### 数据实体定义模板

```
## 实体: {EntityName} — {用途}

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 | API |
| {field} | {type} | {是/否} | {说明} | {API/本地计算/用户输入} |
| syncedAt | DateTime | 是 | 最后同步时间 | 本地记录 |

### 序列化
- JSON 序列化方案: {json_serializable / Codable / Moshi / 手写}
- 特殊处理: {如 DateTime 格式、枚举映射}
```

### 本地存储方案对比

| 方案 | 适用场景 | 查询能力 | Flutter | iOS | Android |
|------|----------|----------|---------|-----|---------|
| Key-Value | 设置、Token、简单标记 | 无 | SharedPreferences | UserDefaults | SharedPreferences |
| 文档存储 | 中等复杂度缓存 | 按 Key | Hive | 文件系统 | DataStore |
| 关系型 DB | 复杂查询、离线优先 | SQL 全功能 | Drift (Moor) | Core Data / GRDB | Room |
| 安全存储 | Token、密码、密钥 | 无 | flutter_secure_storage | Keychain | EncryptedSharedPreferences |

### 缓存策略模板

```
## 缓存策略: {资源名}

- 策略: {Cache-First / Network-First / Stale-While-Revalidate}
- TTL: {过期时间，如 30 分钟 / 永不过期由用户手动刷新}
- 失效条件: {用户登出时清除 / 版本升级时迁移 / 手动下拉刷新}
- 冲突解决: {服务端优先 / 本地优先 / 合并策略}
```

---

## 分层架构参考

### Clean Architecture 分层

```
Presentation (UI 层)
  ├── Pages / Screens — 页面组件
  ├── Widgets / Views — 可复用 UI 组件
  └── ViewModels / Blocs — 页面逻辑与状态管理
      ↓ 调用
Domain (领域层, 可选)
  ├── UseCases — 业务用例
  └── Entities — 领域模型
      ↓ 调用
Data (数据层)
  ├── Repositories — 数据编排 (远程 + 本地)
  ├── Remote DataSources — API 调用
  └── Local DataSources — 本地存储
```

### 各层职责边界

| 层 | 职责 | 禁忌 |
|---|------|------|
| Presentation | UI 渲染、用户交互响应、状态绑定 | 不直接调用 API 或操作数据库 |
| Domain | 业务规则封装（如价格计算、权限判断） | 不依赖任何框架 API |
| Data/Repository | 数据来源决策（缓存优先还是网络优先） | 不包含 UI 逻辑 |
| DataSource | 单一数据源的原子操作 | 不做数据来源决策 |

---

## 网络层设计

### 网络层封装模板

```
## 网络层架构

### 基础配置
- Base URL: {配置管理方式，如环境变量 / Flavor}
- 超时: 连接 {10s}，读取 {30s}
- 重试: {自动重试策略，如 3 次指数退避}

### Interceptor / Middleware 清单
| 顺序 | 名称 | 职责 |
|------|------|------|
| 1 | AuthInterceptor | 自动注入 Token，处理 401 刷新 |
| 2 | LogInterceptor | 请求/响应日志（仅 Debug） |
| 3 | ErrorInterceptor | 统一异常转换为应用层错误类型 |
| 4 | CacheInterceptor | 条件缓存（如 ETag / Last-Modified） |

### 错误处理
- 网络不可达 → 提示用户检查网络，显示缓存数据（如有）
- 401 Unauthorized → 尝试 Token 刷新，失败则跳转登录
- 5xx Server Error → 显示通用错误页，自动上报
- 业务错误 → 解析错误 code，显示对应提示
```

---

## 导航方案设计

### 导航结构模板

```
## 导航架构

### 路由表
| 路由 | 页面 | 参数 | 认证要求 |
|------|------|------|----------|
| / | SplashScreen | 无 | 否 |
| /login | LoginScreen | 无 | 否 |
| /home | HomeScreen | 无 | 是 |
| /product/:id | ProductDetailScreen | id: String | 是 |

### 导航守卫 (Route Guards)
- 未登录用户访问需认证页面 → 重定向到 /login，登录后回跳
- 深链接 (Deep Link) → 解析 URL Scheme，路由到对应页面

### Tab 导航结构 (如有)
BottomNavigation
  ├── Tab 0: 首页 (HomeScreen)
  ├── Tab 1: 分类 (CategoryScreen)
  ├── Tab 2: 购物车 (CartScreen)
  └── Tab 3: 我的 (ProfileScreen)
```
