# Architecture Design Transcript — Flutter Health Management App

**Skill**: oms-discovery-architecture-mobile
**Date**: 2026-03-24
**Role**: Architect
**Project**: Flutter 健康管理 App（饮食、运动、睡眠记录）

---

## Step 1: 加载产品上下文

### 1.1 PRD 分析（模拟）

从 `docs/1_prd/` 读取 PRD，提取以下关键信息：

**核心业务实体与数据流向：**

| 实体 | 说明 | 数据流向 |
|------|------|----------|
| User | 用户资料（昵称、身高、体重、年龄、性别） | 注册/登录时创建，个人中心编辑 |
| DietRecord | 饮食记录（食物名称、热量、营养素、餐次、时间） | 用户输入 → 本地暂存 → 同步到服务端 |
| ExerciseRecord | 运动记录（运动类型、时长、消耗卡路里、时间） | 用户输入 → 本地暂存 → 同步到服务端 |
| SleepRecord | 睡眠记录（入睡时间、醒来时间、睡眠质量评分） | 用户输入 → 本地暂存 → 同步到服务端 |
| HealthReport | 健康报告（日/周/月维度汇总统计） | 服务端计算 → 客户端展示 + 本地缓存 |
| FoodLibrary | 食物库（名称、热量、营养成分） | 服务端提供，客户端搜索 + 本地缓存 |

**离线/在线场景分析：**

| 功能 | 离线可用 | 说明 |
|------|----------|------|
| 记录饮食/运动/睡眠 | 是 | 核心记录功能必须离线可用，网络恢复后自动同步 |
| 查看历史记录 | 是 | 本地缓存最近 30 天数据 |
| 查看健康报告 | 部分 | 展示上次同步的缓存数据，标注"数据截至 X 时间" |
| 搜索食物库 | 部分 | 常用食物本地缓存，完整搜索需在线 |
| 用户资料编辑 | 否 | 需在线提交 |

**非功能性需求：**

- 启动速度：冷启动 < 2s
- 弱网容忍度：核心记录功能在无网络下完全可用
- 目标平台：iOS + Android
- 数据安全：用户健康数据属于敏感数据，需加密存储

### 1.2 TASK_BOARD 浏览（模拟）

从 `docs/master/TASK_BOARD.md` 读取 PM 的粗略 WBS：

```
Phase 1: 基础框架搭建
  - 项目初始化与架构搭建
  - 用户认证模块

Phase 2: 核心记录功能
  - 饮食记录（含食物库搜索）
  - 运动记录
  - 睡眠记录

Phase 3: 数据展示与分析
  - 健康报告（日/周/月）
  - 数据可视化图表

Phase 4: 用户体验优化
  - 离线同步机制
  - 个人中心与设置
  - 推送通知提醒
```

---

## Step 2: 探测技术栈与选型确认

### 2.1 信号文件探测

检测到 `pubspec.yaml`，确认技术栈为 **Flutter / Dart**。

已有依赖：
- **Flutter 3.24 + Dart 3.5**
- **flutter_riverpod** — 状态管理已选定
- **dio** — 网络层已选定
- **go_router** — 路由已选定

### 2.2 选型建议

#### 状态管理：Riverpod 2.x（已选定，确认）

推荐继续使用 **Riverpod 2.x + AsyncNotifier**。

- **理由**：AsyncNotifier 原生支持异步数据流（API 调用、数据库查询），比 StateNotifier 更简洁。Riverpod 的 Provider 依赖注入天然支持 Repository 模式，适合中大型项目。
- **而非 Bloc**：Bloc 的事件驱动模式在简单 CRUD 场景下产生大量样板代码（Event 类 + State 类），对于健康记录这类以数据输入为主的 App 过度设计。

#### 本地存储：Drift (SQLite) + flutter_secure_storage

- **Drift（原 Moor）** 用于结构化数据存储
  - **理由**：饮食/运动/睡眠记录需要按日期范围查询、聚合统计（日/周/月报告），这些场景需要 SQL 查询能力。Drift 提供类型安全的 Dart API，编译期检查 SQL 正确性。
  - **而非 Hive**：Hive 是 Key-Value 存储，无法高效执行"查询本周所有运动记录并按类型分组统计总时长"这类聚合查询。
  - **而非 Isar**：Isar 虽支持查询，但社区活跃度下降，Drift 更成熟稳定。

- **flutter_secure_storage** 用于敏感数据
  - **理由**：Token、用户密码等敏感数据必须加密存储。flutter_secure_storage 在 iOS 使用 Keychain，Android 使用 EncryptedSharedPreferences，符合平台安全最佳实践。
  - **而非 SharedPreferences**：明文存储，健康数据属于个人隐私，不可接受。

- **shared_preferences** 用于非敏感配置
  - 主题偏好、语言设置、功能开关等简单配置项。

#### 网络层：Dio（已选定，确认）

- 配合 Interceptor 机制实现 Token 注入、日志、错误处理、缓存。
- 项目已引入 Dio，无需变更。

#### 导航：go_router（已选定，确认）

- 声明式路由 + 导航守卫（redirect）适合认证流程。
- 支持 Deep Link，后续可扩展。

#### 额外建议引入的依赖

| 包 | 用途 | 理由 |
|----|------|------|
| `freezed` + `json_serializable` | 数据类生成 + JSON 序列化 | 减少样板代码，保证 immutability |
| `drift` + `sqlite3_flutter_libs` | 本地 SQLite 数据库 | 结构化查询、聚合统计 |
| `flutter_secure_storage` | 安全存储 | Token/敏感数据加密 |
| `connectivity_plus` | 网络状态监听 | 离线/在线切换检测 |
| `fl_chart` | 图表可视化 | 健康报告数据展示 |

---

### CHECKPOINT 1 — 技术底座探测结果与选型建议

> **等待用户确认以下选型：**
> 1. 状态管理：Riverpod 2.x + AsyncNotifier
> 2. 本地存储：Drift（结构化数据）+ flutter_secure_storage（敏感数据）+ SharedPreferences（配置）
> 3. 网络层：Dio + Interceptor 体系
> 4. 导航：go_router + 认证守卫
> 5. 额外依赖：freezed, json_serializable, connectivity_plus, fl_chart

**[模拟用户确认]**: 选型方案确认，继续。

---

## Step 3: 状态管理架构与分层设计

### 3.1 状态管理架构树

#### 全局状态（应用级，跨页面共享）

| 状态名 | Provider 类型 | 数据内容 | 生命周期 | 持久化 |
|--------|--------------|----------|----------|--------|
| AuthState | AsyncNotifierProvider | 用户登录态、Access Token、Refresh Token、用户基本信息 | App 生命周期 | 是 (flutter_secure_storage) |
| AppConfigState | NotifierProvider | 主题模式、语言、单位制(公制/英制)、通知开关 | App 生命周期 | 是 (SharedPreferences) |
| ConnectivityState | StreamProvider | 网络连接状态 (online/offline) | App 生命周期 | 否 |
| SyncState | AsyncNotifierProvider | 待同步队列状态、最后同步时间 | App 生命周期 | 是 (Drift) |

#### 页面级状态（随页面创建/销毁）

| 状态名 | 所属页面 | Provider 类型 | 数据内容 | 来源 |
|--------|----------|--------------|----------|------|
| DietLogListState | 饮食记录页 | AsyncNotifierProvider | 饮食记录列表 + 日期筛选 + 分页 | Drift 本地 + API 同步 |
| DietFormState | 饮食记录表单 | NotifierProvider | 当前编辑的饮食记录草稿 | 用户输入 |
| FoodSearchState | 食物搜索页 | AsyncNotifierProvider | 搜索结果 + 搜索关键词 | API + 本地缓存 |
| ExerciseLogListState | 运动记录页 | AsyncNotifierProvider | 运动记录列表 + 日期筛选 | Drift 本地 + API 同步 |
| ExerciseFormState | 运动记录表单 | NotifierProvider | 当前编辑的运动记录草稿 | 用户输入 |
| SleepLogListState | 睡眠记录页 | AsyncNotifierProvider | 睡眠记录列表 + 日期筛选 | Drift 本地 + API 同步 |
| SleepFormState | 睡眠记录表单 | NotifierProvider | 当前编辑的睡眠记录草稿 | 用户输入 |
| HealthReportState | 健康报告页 | AsyncNotifierProvider | 日/周/月统计数据 + 图表数据 | API + 本地缓存 |
| UserProfileState | 个人中心 | AsyncNotifierProvider | 用户详细资料 | API |

#### 瞬时状态（UI 级，不持久化）

- 表单输入中间值（食物名称输入、运动时长滑块值）
- 日期选择器当前选中日期
- 下拉刷新 / 加载更多的 loading 状态
- BottomSheet / Dialog 的展开/收起状态
- 图表切换动画进度

### 3.2 分层架构设计

```
lib/
├── app/                          # 应用入口与配置
│   ├── app.dart                  # MaterialApp + ProviderScope
│   ├── router.dart               # go_router 路由配置
│   └── theme/                    # 主题定义
│
├── core/                         # 核心基础设施（跨功能共享）
│   ├── network/                  # 网络层
│   │   ├── dio_client.dart       # Dio 实例配置
│   │   ├── api_result.dart       # 统一返回类型 (Success/Failure)
│   │   └── interceptors/        # Interceptor 集合
│   ├── storage/                  # 存储抽象
│   │   ├── secure_storage.dart   # flutter_secure_storage 封装
│   │   └── database/            # Drift 数据库
│   ├── sync/                     # 离线同步引擎
│   │   ├── sync_engine.dart      # 同步调度器
│   │   └── sync_queue.dart       # 待同步操作队列
│   └── utils/                    # 工具类
│
├── features/                     # 按业务功能模块组织
│   ├── auth/                     # 认证模块
│   │   ├── data/
│   │   │   ├── auth_repository.dart
│   │   │   └── auth_remote_source.dart
│   │   ├── domain/
│   │   │   └── auth_state.dart
│   │   └── presentation/
│   │       ├── login_screen.dart
│   │       └── register_screen.dart
│   │
│   ├── diet/                     # 饮食记录模块
│   │   ├── data/
│   │   │   ├── diet_repository.dart
│   │   │   ├── diet_remote_source.dart
│   │   │   └── diet_local_source.dart
│   │   ├── domain/
│   │   │   ├── diet_record.dart
│   │   │   └── food_item.dart
│   │   └── presentation/
│   │       ├── diet_log_screen.dart
│   │       ├── diet_form_screen.dart
│   │       ├── food_search_screen.dart
│   │       └── providers/
│   │           ├── diet_log_provider.dart
│   │           └── food_search_provider.dart
│   │
│   ├── exercise/                 # 运动记录模块
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── sleep/                    # 睡眠记录模块
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── report/                   # 健康报告模块
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── profile/                  # 个人中心模块
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── shared/                       # 共享 UI 组件
    ├── widgets/                  # 通用 Widget
    └── extensions/               # Dart 扩展方法
```

**分层职责与禁忌：**

| 层 | 职责 | 禁忌 |
|---|------|------|
| Presentation | UI 渲染、用户交互响应、通过 Riverpod Provider 绑定状态 | 不直接调用 Dio 或操作 Drift 数据库 |
| Domain | 业务实体定义（freezed 数据类）、业务规则（如热量计算、BMI 计算） | 不依赖 Flutter/Dio/Drift 等框架 API |
| Data/Repository | 数据来源决策（缓存优先 or 网络优先）、离线队列入队 | 不包含 UI 逻辑、不直接引用 Widget |
| DataSource | 单一数据源的原子操作（API 调用 / DB 查询） | 不做数据来源决策、不处理缓存策略 |

**设计原则：**

- Repository 模式抽象数据来源：UI 层通过 Provider 调用 Repository，不感知数据来自 API 还是本地 Drift 数据库
- Token 和敏感数据使用 flutter_secure_storage，禁止存入 SharedPreferences
- 缓存策略按业务场景区分（详见 Step 4）

---

### CHECKPOINT 2 — 状态管理架构与分层设计

> **等待用户确认：**
> 1. 三层状态划分（全局/页面级/瞬时）是否合理
> 2. 目录结构（features 按业务模块组织）是否符合团队习惯
> 3. 分层职责划分是否清晰

**[模拟用户确认]**: 架构分层和状态管理方案确认，继续。

---

## Step 4: 数据实体与网络层设计

### 4.1 数据实体定义

所有实体使用 `freezed` + `json_serializable` 生成，保证 immutability 和 JSON 序列化。

#### 实体: User — 用户信息

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 用户唯一标识 | API |
| email | String | 否 | 登录邮箱 | 用户输入 |
| nickname | String | 否 | 昵称 | 用户输入 |
| avatarUrl | String? | 是 | 头像 URL | API |
| height | double? | 是 | 身高 (cm) | 用户输入 |
| weight | double? | 是 | 体重 (kg) | 用户输入 |
| birthDate | DateTime? | 是 | 出生日期 | 用户输入 |
| gender | Gender? | 是 | 性别枚举 (male/female/other) | 用户输入 |
| createdAt | DateTime | 否 | 注册时间 | API |

#### 实体: DietRecord — 饮食记录

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 记录唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | 所属用户 | AuthState |
| mealType | MealType | 否 | 餐次枚举 (breakfast/lunch/dinner/snack) | 用户选择 |
| foodItems | List\<FoodEntry\> | 否 | 食物条目列表 | 用户输入 |
| totalCalories | double | 否 | 总热量 (kcal) | 本地计算 |
| note | String? | 是 | 备注 | 用户输入 |
| recordedAt | DateTime | 否 | 记录时间 | 用户选择 |
| syncStatus | SyncStatus | 否 | 同步状态 (synced/pending/failed) | 本地管理 |
| syncedAt | DateTime? | 是 | 最后同步时间 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: FoodEntry — 食物条目（嵌套于 DietRecord）

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| foodId | String? | 是 | 食物库 ID（自定义食物为空） | 食物库 |
| name | String | 否 | 食物名称 | 用户输入/食物库 |
| calories | double | 否 | 热量 (kcal/100g) | 食物库/用户输入 |
| amount | double | 否 | 摄入量 (g) | 用户输入 |
| protein | double? | 是 | 蛋白质 (g) | 食物库 |
| carbs | double? | 是 | 碳水化合物 (g) | 食物库 |
| fat | double? | 是 | 脂肪 (g) | 食物库 |

#### 实体: ExerciseRecord — 运动记录

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 记录唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | 所属用户 | AuthState |
| exerciseType | ExerciseType | 否 | 运动类型枚举 (running/walking/cycling/swimming/yoga/strength/other) | 用户选择 |
| durationMinutes | int | 否 | 运动时长 (分钟) | 用户输入 |
| caloriesBurned | double | 否 | 消耗热量 (kcal) | 本地计算/用户输入 |
| distance | double? | 是 | 运动距离 (km) | 用户输入 |
| heartRateAvg | int? | 是 | 平均心率 | 用户输入 |
| note | String? | 是 | 备注 | 用户输入 |
| recordedAt | DateTime | 否 | 运动时间 | 用户选择 |
| syncStatus | SyncStatus | 否 | 同步状态 | 本地管理 |
| syncedAt | DateTime? | 是 | 最后同步时间 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: SleepRecord — 睡眠记录

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 记录唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | 所属用户 | AuthState |
| bedTime | DateTime | 否 | 入睡时间 | 用户输入 |
| wakeTime | DateTime | 否 | 醒来时间 | 用户输入 |
| durationMinutes | int | 否 | 睡眠时长 (分钟) | 本地计算 |
| qualityRating | int | 否 | 睡眠质量 (1-5) | 用户评分 |
| note | String? | 是 | 备注（如梦境、中途醒来） | 用户输入 |
| recordedAt | DateTime | 否 | 记录日期 | 用户选择 |
| syncStatus | SyncStatus | 否 | 同步状态 | 本地管理 |
| syncedAt | DateTime? | 是 | 最后同步时间 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: HealthReport — 健康报告

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 报告标识 | API |
| userId | String | 否 | 所属用户 | API |
| periodType | PeriodType | 否 | 周期枚举 (daily/weekly/monthly) | 用户选择 |
| startDate | DateTime | 否 | 统计起始日期 | API |
| endDate | DateTime | 否 | 统计截止日期 | API |
| totalCaloriesIn | double | 否 | 总摄入热量 | API 计算 |
| totalCaloriesOut | double | 否 | 总消耗热量 | API 计算 |
| avgSleepMinutes | double | 否 | 平均睡眠时长 | API 计算 |
| avgSleepQuality | double | 否 | 平均睡眠质量 | API 计算 |
| exerciseDays | int | 否 | 运动天数 | API 计算 |
| dailyDetails | List\<DailySummary\> | 否 | 每日明细（用于图表） | API |

#### 枚举定义

```dart
enum MealType { breakfast, lunch, dinner, snack }
enum ExerciseType { running, walking, cycling, swimming, yoga, strength, other }
enum SyncStatus { synced, pending, failed }
enum PeriodType { daily, weekly, monthly }
enum Gender { male, female, other }
```

#### 序列化方案

- **JSON 序列化**: `freezed` + `json_serializable`，通过 build_runner 代码生成
- **DateTime 格式**: ISO 8601（`2026-03-24T08:30:00Z`），API 交互统一 UTC
- **枚举映射**: `@JsonEnum(valueField: 'name')` 使用小写字符串
- **Drift 表映射**: 实体与 Drift Table 之间通过 extension 方法互转，保持 Domain 层不依赖 Drift

### 4.2 网络层架构

#### 基础配置

```
- Base URL: 通过 --dart-define 注入环境变量
  - DEV:  https://dev-api.healthapp.example.com/v1
  - PROD: https://api.healthapp.example.com/v1
- 超时: 连接 10s，读取 30s，上传 60s
- 重试: 网络错误自动重试 3 次，指数退避 (1s, 2s, 4s)，仅限 GET 和幂等请求
```

#### Interceptor 清单

| 顺序 | 名称 | 职责 |
|------|------|------|
| 1 | AuthInterceptor | 自动注入 Bearer Token；捕获 401 → 尝试 Refresh Token 刷新 → 重放原请求；刷新失败 → 清除登录态，跳转登录页 |
| 2 | ConnectivityInterceptor | 请求前检查网络状态，无网络时直接抛出 NetworkOfflineException，避免无意义的超时等待 |
| 3 | LogInterceptor | 请求/响应日志（仅 Debug 模式），生产环境关闭 |
| 4 | ErrorInterceptor | 统一异常转换：DioException → AppException 层级（NetworkException / ServerException / BusinessException） |

#### 统一返回类型

```dart
sealed class ApiResult<T> {
  const factory ApiResult.success(T data) = ApiSuccess<T>;
  const factory ApiResult.failure(AppException error) = ApiFailure<T>;
}
```

#### 错误处理策略

| 场景 | 处理方式 |
|------|----------|
| 网络不可达 | ConnectivityInterceptor 拦截 → 提示用户"当前离线，数据已保存至本地" → 展示本地缓存数据 |
| 401 Unauthorized | AuthInterceptor → 尝试 Refresh Token → 成功则重放原请求 → 失败则清除登录态并跳转 /login |
| 403 Forbidden | 提示"无权限访问" |
| 404 Not Found | 提示"资源不存在" |
| 422 Validation Error | 解析字段级错误，在表单对应字段显示 |
| 5xx Server Error | 显示通用错误页"服务暂时不可用"，可选上报到 Sentry/Crashlytics |
| 业务错误 (200 + error code) | 解析业务 error code，显示对应中文提示 |

### 4.3 缓存策略定义

| 资源 | 策略 | TTL | 失效条件 | 冲突解决 |
|------|------|-----|----------|----------|
| 饮食/运动/睡眠记录 | Cache-First (离线优先) | 永不过期（用户数据） | 用户登出时清除 | 服务端时间戳优先，本地未同步数据保留 |
| 食物库搜索结果 | Stale-While-Revalidate | 24 小时 | 版本升级时清除 | 服务端覆盖 |
| 健康报告 | Network-First | 30 分钟 | 手动下拉刷新 / 新记录提交后 | 服务端覆盖 |
| 用户资料 | Network-First | 1 小时 | 编辑后立即刷新 | 服务端覆盖 |
| 应用配置/功能开关 | Stale-While-Revalidate | 6 小时 | App 启动时后台刷新 | 服务端覆盖 |

#### 离线同步机制

```
同步引擎 (SyncEngine):
1. 用户创建/编辑记录 → 写入 Drift 本地数据库，syncStatus = pending
2. ConnectivityState 变为 online → SyncEngine 触发同步
3. 按 createdAt 顺序逐条同步 pending 记录
4. 同步成功 → syncStatus = synced, 更新 syncedAt
5. 同步失败 → syncStatus = failed, 记录失败原因, 下次重试
6. 冲突检测: 比较本地 updatedAt vs 服务端 updatedAt
   - 服务端更新 → 服务端数据覆盖本地（但保留本地未同步的修改为新版本）
   - 本地更新 → 推送本地数据到服务端
```

### 4.4 导航架构

#### 路由表

| 路由 | 页面 | 参数 | 认证要求 |
|------|------|------|----------|
| `/splash` | SplashScreen | 无 | 否 |
| `/login` | LoginScreen | 无 | 否 |
| `/register` | RegisterScreen | 无 | 否 |
| `/` | MainShell (BottomNav) | 无 | 是 |
| `/home` | HomeScreen (今日概览) | 无 | 是 |
| `/diet` | DietLogScreen (饮食记录列表) | 无 | 是 |
| `/diet/add` | DietFormScreen (新增饮食) | 无 | 是 |
| `/diet/:id` | DietDetailScreen (饮食详情) | id: String | 是 |
| `/diet/:id/edit` | DietFormScreen (编辑饮食) | id: String | 是 |
| `/diet/food-search` | FoodSearchScreen | query?: String | 是 |
| `/exercise` | ExerciseLogScreen (运动记录列表) | 无 | 是 |
| `/exercise/add` | ExerciseFormScreen (新增运动) | 无 | 是 |
| `/exercise/:id` | ExerciseDetailScreen | id: String | 是 |
| `/exercise/:id/edit` | ExerciseFormScreen (编辑运动) | id: String | 是 |
| `/sleep` | SleepLogScreen (睡眠记录列表) | 无 | 是 |
| `/sleep/add` | SleepFormScreen (新增睡眠) | 无 | 是 |
| `/sleep/:id` | SleepDetailScreen | id: String | 是 |
| `/report` | HealthReportScreen (健康报告) | period?: PeriodType | 是 |
| `/profile` | ProfileScreen (个人中心) | 无 | 是 |
| `/profile/edit` | ProfileEditScreen (编辑资料) | 无 | 是 |
| `/settings` | SettingsScreen (设置) | 无 | 是 |

#### 导航守卫 (Route Guards)

```dart
// go_router redirect 配置
redirect: (context, state) {
  final isLoggedIn = ref.read(authStateProvider).isAuthenticated;
  final isAuthRoute = state.matchedLocation.startsWith('/login')
                   || state.matchedLocation.startsWith('/register');

  // 未登录访问需认证页面 → 重定向到 /login，保存原始路径
  if (!isLoggedIn && !isAuthRoute && state.matchedLocation != '/splash') {
    return '/login?redirect=${state.matchedLocation}';
  }

  // 已登录访问登录页 → 重定向到首页
  if (isLoggedIn && isAuthRoute) {
    return '/';
  }

  return null; // 不拦截
}
```

#### BottomNavigationBar 结构

```
MainShell (StatefulShellRoute)
├── Tab 0: 首页 (HomeScreen) — 今日摄入/运动/睡眠概览
├── Tab 1: 记录 (RecordScreen) — 饮食/运动/睡眠入口
├── Tab 2: 报告 (HealthReportScreen) — 数据分析图表
└── Tab 3: 我的 (ProfileScreen) — 个人中心与设置
```

---

### CHECKPOINT 3 — 数据实体、网络层与导航架构

> **等待用户确认：**
> 1. 数据实体字段定义是否覆盖业务需求
> 2. 网络层 Interceptor 链和错误处理策略是否合理
> 3. 缓存策略（离线优先 vs 网络优先）的业务场景划分是否准确
> 4. 路由表和导航守卫是否完整
> 5. 离线同步机制的冲突解决策略是否可接受

**[模拟用户确认]**: 数据实体和网络层设计确认，继续。

---

## Step 5: 归档与任务拆解

### 5.1 架构文档保存路径

- `docs/2_architecture/architecture.md` — 分层架构、状态管理、网络层、导航、离线同步
- `docs/2_architecture/data_models.md` — 数据实体定义、序列化方案、Drift 表结构

### 5.2 TASK_BOARD 细化 — 技术基建任务

以下任务补充到 `docs/master/TASK_BOARD.md`，插入 Phase 1 之前作为 Phase 0（技术基建）：

```markdown
## Phase 0: 技术基建 (Architecture Foundation)

### T-001: 项目骨架与依赖配置
- 优先级: P0 (阻塞所有后续任务)
- 描述: 添加 freezed, json_serializable, drift, flutter_secure_storage,
        connectivity_plus, fl_chart 到 pubspec.yaml；配置 build_runner
- 产出: pubspec.yaml 更新, build.yaml 配置
- 预估: 0.5d

### T-002: Core 层 — 网络层封装
- 优先级: P0
- 依赖: T-001
- 描述: 实现 DioClient、AuthInterceptor、ConnectivityInterceptor、
        ErrorInterceptor、LogInterceptor；定义 ApiResult sealed class
        和 AppException 层级
- 产出: lib/core/network/ 完整实现
- 预估: 1.5d

### T-003: Core 层 — 本地存储搭建
- 优先级: P0
- 依赖: T-001
- 描述: 配置 Drift 数据库（定义表结构、DAO）；封装 SecureStorageService；
        封装 SharedPreferences 配置服务
- 产出: lib/core/storage/ 完整实现
- 预估: 1.5d

### T-004: Core 层 — 离线同步引擎
- 优先级: P0
- 依赖: T-002, T-003
- 描述: 实现 SyncEngine（队列管理、冲突检测、自动重试）；
        实现 ConnectivityState 监听
- 产出: lib/core/sync/ 完整实现
- 预估: 2d
- 技术风险: 冲突解决策略需与后端 API 协商确认

### T-005: 导航与路由配置
- 优先级: P0
- 依赖: T-001
- 描述: 配置 go_router 路由表、StatefulShellRoute（BottomNav）、
        认证 redirect 守卫
- 产出: lib/app/router.dart
- 预估: 0.5d

### T-006: 全局状态 Provider 定义
- 优先级: P0
- 依赖: T-002, T-003
- 描述: 实现 AuthState、AppConfigState、ConnectivityState、SyncState
        的 Provider 定义
- 产出: lib/features/auth/domain/, lib/app/ 相关 Provider
- 预估: 1d

### T-007: 数据实体 & Freezed 模型生成
- 优先级: P0
- 依赖: T-001
- 描述: 定义所有 freezed 数据类（User, DietRecord, ExerciseRecord,
        SleepRecord, HealthReport, FoodEntry）及 JSON 序列化
- 产出: 各 features/*/domain/ 下的实体文件
- 预估: 1d

### T-008: 主题与设计 Token
- 优先级: P1
- 依赖: T-001
- 描述: 定义 ColorScheme、TextTheme、组件主题；支持 Light/Dark 模式切换
- 产出: lib/app/theme/
- 预估: 0.5d
```

**依赖关系图：**

```
T-001 (项目骨架)
  ├── T-002 (网络层) ──┐
  ├── T-003 (本地存储) ─┼── T-004 (同步引擎)
  ├── T-005 (路由)      │
  ├── T-007 (数据实体)  │
  └── T-008 (主题)      │
                        └── T-006 (全局状态)
                              │
                          Phase 1 (认证模块) 开始
```

**技术风险标注：**

| 风险项 | 影响 | 缓解措施 |
|--------|------|----------|
| 离线同步冲突 | 数据一致性 | 与后端协商 updatedAt 时间戳比较策略；MVP 阶段采用"服务端优先" |
| Drift 数据库迁移 | 字段变更时需迁移脚本 | 预留 schemaVersion 管理，每次变更编写 migration step |
| Dio Interceptor 顺序 | 错误的顺序会导致 Token 刷新或日志缺失 | 单元测试覆盖 Interceptor 链的各种场景 |
| 大量历史数据本地查询性能 | 列表页卡顿 | Drift 查询添加 LIMIT/OFFSET 分页，日期索引优化 |

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## 附录：架构决策记录 (ADR) 摘要

| # | 决策 | 选择 | 理由 | 备选 |
|---|------|------|------|------|
| 1 | 状态管理 | Riverpod 2.x + AsyncNotifier | 原生异步支持，DI 友好，项目已引入 | Bloc（样板代码多） |
| 2 | 本地存储 | Drift (SQLite) | 需要复杂查询和聚合统计 | Hive（无 SQL 能力） |
| 3 | 敏感数据存储 | flutter_secure_storage | iOS Keychain + Android EncryptedSharedPreferences | SharedPreferences（不安全） |
| 4 | 序列化 | freezed + json_serializable | 类型安全、immutable、代码生成 | 手写（维护成本高） |
| 5 | 离线策略 | 本地优先写入 + 后台同步 | 核心记录功能需离线可用 | 纯在线模式（不满足需求） |
| 6 | 导航 | go_router + StatefulShellRoute | 声明式路由、Deep Link 支持、项目已引入 | auto_route（学习成本） |
| 7 | 缓存策略 | 按场景区分 Cache-First / Network-First | 不同数据有不同时效性要求 | 统一策略（不灵活） |
