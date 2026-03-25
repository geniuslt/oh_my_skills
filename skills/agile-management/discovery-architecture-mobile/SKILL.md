---
name: oms-discovery-architecture-mobile
description: 承接 PRD 进行移动端 App 项目的架构设计，产出状态管理架构、数据实体定义、本地存储策略、网络层设计与技术任务拆解。适用于 Flutter/Dart、SwiftUI/Swift、Kotlin/Android、React Native 等移动端技术栈。当用户提到移动端架构设计、状态管理、本地存储、App 分层架构、离线优先、网络层封装，或项目中存在 pubspec.yaml/Podfile/build.gradle.kts/android/ 等移动端信号文件时，应当使用此 Skill。即使用户只说"帮我设计架构"，只要项目是移动端 App 项目，也应激活。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/2_architecture/*", "pubspec.yaml", "Podfile", "build.gradle.kts", "android/**", "ios/**", "Package.swift"]
---

# Skill: oms-discovery-architecture-mobile（移动端 App 架构设计）

在 PM 完成 PRD 后，由 Architect 主导移动端 App 项目的技术架构设计。产出状态管理架构、数据实体定义、本地存储策略、网络层设计与技术任务拆解。

所有设计决策必须附带理由（为什么选 A 而非 B），便于团队回溯。不向纯移动端项目强加 Web 后端架构（如 SQL 建表、REST 路由定义）。

---

## 执行模式

> 本 Skill 是交互式流程。标注 `CHECKPOINT` 的地方必须暂停等待用户确认。
> 架构规范输出完毕后必须立刻停止，绝对禁止自动开始编写业务代码。

---

## 执行步骤

### Step 1: 加载产品上下文

**角色上下文（可选）**: 如果 `.agents/profiles/architect.md` 存在则读取，不存在则直接以 Architect 视角开始。

1. 完整阅读 `docs/1_prd/` 下的最新 PRD，提取：
   - 核心业务实体与数据流向
   - 离线/在线场景分析（哪些功能需要离线可用）
   - 非功能性需求（启动速度、网络弱环境容忍度、目标平台）
2. 浏览 `docs/master/TASK_BOARD.md`，了解 PM 的粗略 WBS

### Step 2: 探测技术栈与选型确认

扫描项目信号文件，识别技术底座：

| 信号文件 | 技术栈 | 进一步确认 |
|----------|--------|-----------|
| `pubspec.yaml` | Flutter/Dart | 检查已有依赖（Riverpod/Bloc/Dio 等） |
| `Package.swift` + `*.xcodeproj` | iOS/SwiftUI | 检查 TCA / Combine 使用 |
| `build.gradle.kts` + `android/` | Android/Kotlin | 检查 Jetpack Compose / Hilt |
| `package.json` + `react-native` | React Native | 检查 Zustand/Redux |

基于探测结果，提出**有依据的选型建议**（而非开放式提问）：

- **状态管理**: 推荐方案并附比较理由（如"Riverpod 2.x 的依赖注入优于 Bloc 的纯事件驱动，适合中大型项目"）
- **本地存储**: Key-Value / 文档存储 / 关系型 DB，附数据复杂度分析
- **网络层**: Dio / URLSession / Retrofit 封装方案
- **安全存储**: Token 和敏感数据的安全存储方案（如 flutter_secure_storage / Keychain / EncryptedSharedPreferences）

**`CHECKPOINT` — 展示技术底座探测结果和选型建议，等待用户确认。**

### Step 3: 状态管理架构与分层设计

#### 3.1 状态管理架构树

区分三层状态，明确生命周期和持久化策略：

```
## 状态架构树

### 全局状态 (应用级，跨页面共享)
| 状态名 | 数据内容 | 生命周期 | 持久化 |
|--------|----------|----------|--------|
| AuthState | 用户登录态、Token、角色 | App 生命周期 | 是 (Secure Storage) |
| AppConfigState | 主题、语言、功能开关 | App 生命周期 | 是 (本地存储) |

### 页面级状态 (随页面创建/销毁)
| 状态名 | 所属页面 | 数据内容 | 来源 |
|--------|----------|----------|------|
| {StateName} | {页面} | {描述} | {API + 本地缓存} |

### 瞬时状态 (UI 级，不持久化)
- 表单输入中间值
- 动画进度
- 下拉刷新/加载更多的 loading 状态
```

**状态管理选型参考：**

| 框架 | 推荐方案 | 适用场景 | 备选 |
|------|----------|----------|------|
| Flutter | Riverpod 2.x | 中大型项目，需要依赖注入 | Bloc（团队偏好事件驱动） |
| SwiftUI | TCA (The Composable Architecture) | 注重可测试性与模块化 | MVVM + Combine |
| Kotlin/Android | MVI + Kotlin Flow | 单向数据流 | MVVM + LiveData |
| React Native | Zustand / Jotai | 轻量灵活 | Redux Toolkit（大型项目） |

#### 3.2 分层架构设计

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

| 层 | 职责 | 禁忌 |
|---|------|------|
| Presentation | UI 渲染、用户交互响应、状态绑定 | 不直接调用 API 或操作数据库 |
| Domain | 业务规则封装（如价格计算、权限判断） | 不依赖任何框架 API |
| Data/Repository | 数据来源决策（缓存优先还是网络优先） | 不包含 UI 逻辑 |
| DataSource | 单一数据源的原子操作 | 不做数据来源决策 |

**分层设计原则：**
- 使用 Repository 模式抽象数据来源，UI 层不感知数据来自 API 还是本地缓存
- Token 和敏感数据必须使用安全存储（Keychain / EncryptedSharedPreferences / flutter_secure_storage），禁止存入 SharedPreferences 或 UserDefaults
- 定义明确的缓存策略：Cache-First（优先本地）/ Network-First（优先网络）/ Stale-While-Revalidate（先返回缓存再后台刷新），按业务场景区分

**`CHECKPOINT` — 展示状态管理架构和分层设计，等待用户确认。**

### Step 4: 数据实体与网络层设计

#### 4.1 数据实体定义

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

**本地存储方案对比：**

| 方案 | 适用场景 | 查询能力 | Flutter | iOS | Android |
|------|----------|----------|---------|-----|---------|
| Key-Value | 设置、Token、简单标记 | 无 | SharedPreferences | UserDefaults | SharedPreferences |
| 文档存储 | 中等复杂度缓存 | 按 Key | Hive | 文件系统 | DataStore |
| 关系型 DB | 复杂查询、离线优先 | SQL 全功能 | Drift (Moor) | Core Data / GRDB | Room |
| 安全存储 | Token、密码、密钥 | 无 | flutter_secure_storage | Keychain | EncryptedSharedPreferences |

#### 4.2 网络层架构

```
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

#### 4.3 缓存策略定义

```
## 缓存策略: {资源名}

- 策略: {Cache-First / Network-First / Stale-While-Revalidate}
- TTL: {过期时间，如 30 分钟 / 永不过期由用户手动刷新}
- 失效条件: {用户登出时清除 / 版本升级时迁移 / 手动下拉刷新}
- 冲突解决: {服务端优先 / 本地优先 / 合并策略}
```

#### 4.4 导航架构

```
### 路由表
| 路由 | 页面 | 参数 | 认证要求 |
|------|------|------|----------|
| / | SplashScreen | 无 | 否 |
| /login | LoginScreen | 无 | 否 |
| /home | HomeScreen | 无 | 是 |
| /detail/:id | DetailScreen | id: String | 是 |

### 导航守卫 (Route Guards)
- 未登录用户访问需认证页面 → 重定向到 /login，登录后回跳
- 深链接 (Deep Link) → 解析 URL Scheme，路由到对应页面
```

**`CHECKPOINT` — 展示数据实体、网络层和导航架构，等待用户确认。**

### Step 5: 归档与任务拆解

1. **保存架构文档** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **细化 TASK_BOARD** → 补充基建任务（项目初始化、状态管理骨架、网络层封装）、精细化依赖关系、标注技术风险

增量规则：已有文件以追加/合并方式修改，禁止全盘覆盖。

### Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## Few-Shot 范例

### Do

```
Step 2: 选型建议
- 状态管理: Riverpod 2.x（AsyncNotifier 比 StateNotifier 更适合异步数据流），而非 Bloc（事件驱动模式在简单场景过度设计）
- 本地存储: Drift（复杂查询 + 离线优先需求），而非 Hive（无 SQL 查询能力，数据关联困难）
- 安全存储: flutter_secure_storage（Token 加密存储于 Keychain/Keystore），而非 SharedPreferences（明文存储，不安全）

Step 3: 状态管理片段
全局状态:
  AuthState: Token + 用户角色 → 持久化到 Secure Storage
  ThemeState: 主题偏好 → 持久化到 SharedPreferences
页面级状态:
  DietLogState: 饮食记录列表 + 分页 → Cache-First + 30min TTL
```

### Don't

```
错误: 给纯移动端 App 设计了 PostgreSQL 建表 SQL 和 Express 路由
原因: 移动端项目应聚焦状态管理 + 本地存储 + 网络层 + 导航

错误: Token 存储方案只说"存本地"但未指定安全存储
原因: Token 等敏感数据必须使用 Keychain / EncryptedSharedPreferences 等安全存储，明文存储是安全隐患
```
