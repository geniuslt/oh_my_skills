# oms-discovery-architecture 执行记录

> Skill: `oms-discovery-architecture`
> Date: 2026-03-24
> 项目: Flutter 健康管理 App

---

## Step 1: 加载产品上下文

### 1.1 检查 Architect Profile

检查 `.agents/profiles/architect.md` — 在测试环境中假定已存在。

### 1.2 PRD 核心提取

完整阅读 `docs/1_prd/` 下的产品需求文档，提取如下关键信息：

**核心业务实体与关系：**

| 实体 | 说明 | 关联关系 |
|------|------|----------|
| User | 应用用户 | 1:N → DietRecord, ExerciseRecord, SleepRecord |
| DietRecord | 饮食记录（食物、热量、营养素） | N:1 → User, 1:N → DietItem |
| DietItem | 一条饮食记录中的单个食物条目 | N:1 → DietRecord, N:1 → FoodItem |
| FoodItem | 食物条目（名称、单位热量、营养成分） | 可复用的食物数据库 |
| ExerciseRecord | 运动记录（类型、时长、消耗热量） | N:1 → User |
| SleepRecord | 睡眠记录（入睡/醒来时间、质量评分） | N:1 → User |
| HealthReport | 健康统计报告（日/周/月汇总） | 由以上三类记录聚合计算生成 |

**用户故事中隐含的数据流向：**

1. 用户录入饮食 → 选择食物 + 输入份量 → 本地持久化 → 可选同步到远端 → 汇总至报告
2. 用户录入运动 → 选择运动类型 + 时长 → 本地持久化 → 可选同步到远端 → 汇总至报告
3. 用户录入睡眠 → 设置入睡/醒来时间 → 本地持久化 → 可选同步到远端 → 汇总至报告
4. 查看报告/统计 → 从本地数据库聚合查询 → 生成图表展示

**非功能性需求：**

- 离线优先：用户在无网络时仍可正常记录数据，联网后自动同步
- 数据隐私：健康数据属于敏感信息，需安全存储
- 性能：日报/周报/月报聚合查询需流畅，历史数据量可能较大
- 可扩展：后续可能增加体重追踪、饮水记录等新健康维度

### 1.3 TASK_BOARD 浏览

浏览 `docs/master/TASK_BOARD.md`，PM 已初步划分了以下粗略 WBS：饮食记录功能、运动记录功能、睡眠记录功能、健康报告与统计、用户管理。需在架构设计后细化为技术任务并补充依赖关系。

---

## Step 2: 探测现有代码库与技术选型

### 2.1 技术栈识别

检测到项目根目录存在 `pubspec.yaml`，确认项目类型为 **Flutter 移动端 App**。

已有依赖分析：

| 依赖包 | 用途 |
|--------|------|
| flutter_riverpod | 状态管理 |
| dio | HTTP 网络请求 |
| go_router | 声明式路由导航 |
| drift | 本地关系型数据库 (SQLite) |

### 2.2 现有架构分析

项目处于初始阶段，尚无业务代码。已有的依赖选型表明团队倾向：
- 基于 Riverpod 的响应式状态管理（而非 Bloc 的事件驱动）
- 使用 Drift (原 Moor) 做本地 SQLite 持久化，适合复杂查询场景（而非 Hive 的 KV 存储）
- go_router 声明式路由，天然支持 Deep Link 和路由守卫
- Dio 作为网络层基座，Interceptor 体系成熟

### 2.3 技术栈决策建议

基于探测结果，给出以下选型建议及理由：

| 维度 | 建议方案 | 理由（为什么选 A 而非 B） |
|------|----------|--------------------------|
| **状态管理** | Riverpod 2.x (沿用) | 健康管理 App 需要细粒度状态控制（如多种记录类型的独立加载态），Riverpod 的 Provider 族群天然适配。相比 Bloc，样板代码更少，且 `.family` 修饰符很适合按日期查询记录的场景 |
| **本地数据库** | Drift (沿用) | 健康记录需要按日期范围聚合查询（日报/周报/月报），关系型 SQL 查询远优于 Hive 的 KV 遍历。Drift 提供类型安全 API + Stream 监听，减少运行时错误 |
| **网络层** | Dio (沿用) + Interceptor 体系 | 需要 Token 自动注入、401 刷新、离线检测等统一拦截逻辑，Dio 的 Interceptor 链天然支持。相比 http 包，功能更全面 |
| **导航** | go_router (沿用) | 声明式路由配合 Riverpod 的认证状态可实现优雅的路由守卫，支持 Deep Link。相比 auto_route，配置更直观 |
| **安全存储** | flutter_secure_storage (**建议新增**) | Token 和敏感健康数据加密密钥需要安全存储，不可放在 SharedPreferences。利用 iOS Keychain / Android EncryptedSharedPreferences |
| **JSON 序列化** | freezed + json_serializable (**建议新增**) | 数据实体需要不可变性 (immutable) 和 copyWith，freezed 减少大量样板代码。搭配 build_runner 代码生成 |
| **图表展示** | fl_chart (**建议新增**) | 健康报告需要折线图/柱状图/饼图展示趋势数据，fl_chart 是 Flutter 生态最成熟、最灵活的纯 Dart 图表库 |

---

**CHECKPOINT — 技术底座确认**

> 以上是基于项目现有依赖和业务需求的选型方案。核心四大依赖（Riverpod、Dio、go_router、Drift）沿用已有选型不做更换，补充安全存储（flutter_secure_storage）、序列化（freezed + json_serializable）和图表（fl_chart）三个新依赖。请确认是否需要调整。

**(用户确认无误，继续下一步)**

---

## Step 3: 设计核心模块与数据流转

> 已加载参考指南 `references/mobile-app.md`，按移动端 App 模板输出。

### 3.1 分层架构

```
lib/
├── app/                          # 应用入口与全局配置
│   ├── app.dart                  # MaterialApp + GoRouter 配置
│   ├── theme/                    # 主题定义 (颜色、字体、组件主题)
│   └── di/                       # Riverpod Provider 集中注册
│
├── core/                         # 跨模块基础设施
│   ├── network/                  # Dio 封装 + Interceptors
│   │   ├── api_client.dart       # Dio 实例与基础配置
│   │   ├── auth_interceptor.dart # Token 注入与 401 刷新
│   │   ├── connectivity_interceptor.dart  # 离线检测
│   │   └── error_interceptor.dart # 统一异常转换
│   ├── database/                 # Drift 数据库定义
│   │   ├── app_database.dart     # Database 主类 + 表注册
│   │   ├── app_database.g.dart   # 代码生成文件
│   │   └── daos/                 # 数据访问对象
│   │       ├── diet_dao.dart
│   │       ├── exercise_dao.dart
│   │       ├── sleep_dao.dart
│   │       └── food_dao.dart
│   ├── error/                    # 统一异常类型
│   │   └── app_exception.dart    # sealed class AppException
│   ├── storage/                  # 安全存储与 KV 存储封装
│   │   └── secure_storage_service.dart
│   └── utils/                    # 通用工具
│       ├── date_utils.dart       # 日期格式化、周/月范围计算
│       └── calorie_calculator.dart # 热量计算公式
│
├── features/                     # 功能模块（按业务域划分）
│   ├── auth/                     # 认证模块
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   └── auth_remote_datasource.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   └── user.dart
│   │   │   └── repositories/
│   │   │       └── auth_repository.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── login_page.dart
│   │       │   └── register_page.dart
│   │       └── providers/
│   │           └── auth_provider.dart
│   │
│   ├── diet/                     # 饮食记录模块
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   │   ├── diet_local_datasource.dart
│   │   │   │   └── diet_remote_datasource.dart
│   │   │   └── repositories/
│   │   │       └── diet_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── diet_record.dart
│   │   │   │   └── diet_item.dart
│   │   │   ├── repositories/
│   │   │   │   └── diet_repository.dart
│   │   │   └── usecases/
│   │   │       ├── add_diet_record.dart
│   │   │       └── get_daily_diet_summary.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── diet_list_page.dart
│   │       │   └── diet_form_page.dart
│   │       ├── widgets/
│   │       │   ├── meal_card.dart
│   │       │   └── food_search_dialog.dart
│   │       └── providers/
│   │           └── diet_providers.dart
│   │
│   ├── exercise/                 # 运动记录模块 (同 diet 结构)
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── sleep/                    # 睡眠记录模块 (同 diet 结构)
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   ├── food_library/             # 食物库模块
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   │
│   └── report/                   # 健康报告/统计模块
│       ├── data/
│       │   └── repositories/
│       │       └── report_repository_impl.dart
│       ├── domain/
│       │   ├── entities/
│       │   │   ├── daily_summary.dart
│       │   │   ├── weekly_summary.dart
│       │   │   └── monthly_summary.dart
│       │   └── repositories/
│       │       └── report_repository.dart
│       └── presentation/
│           ├── pages/
│           │   └── report_page.dart
│           └── widgets/
│               ├── calorie_chart.dart
│               ├── sleep_trend_chart.dart
│               └── exercise_stats_card.dart
│
└── shared/                       # 共享组件
    ├── widgets/                  # 通用 UI 组件 (日期选择器、加载指示器等)
    └── constants/                # 全局常量 (API URL、枚举值等)
```

**各层职责边界：**

| 层 | 职责 | 禁忌 |
|---|------|------|
| Presentation | UI 渲染、用户交互响应、通过 Riverpod Provider 绑定状态 | 不直接调用 Dio API 或操作 Drift 数据库 |
| Domain | 业务规则封装（热量计算、睡眠质量评分、报告聚合逻辑） | 不依赖 Flutter/Dio/Drift 任何具体实现 |
| Data/Repository | 数据来源决策（本地优先还是远端优先）、缓存策略执行 | 不包含 UI 逻辑 |
| DataSource | 单一数据源的原子操作（Drift DAO 或 Dio API 调用） | 不做数据来源决策 |

### 3.2 状态管理架构树

#### 全局状态（应用级，跨页面共享）

| 状态名 | 数据内容 | 生命周期 | 持久化 | Provider 类型 |
|--------|----------|----------|--------|--------------|
| AuthState | 用户登录态、Token、用户基础信息 | App 生命周期 | 是 (flutter_secure_storage) | StateNotifierProvider |
| AppConfigState | 主题模式、语言偏好、提醒开关 | App 生命周期 | 是 (SharedPreferences) | StateNotifierProvider |
| TodaySummaryState | 今日饮食/运动/睡眠汇总数据 | App 生命周期，切日重置 | 否（从 DB 实时聚合） | FutureProvider.autoDispose |

#### 页面级状态（随页面创建/销毁）

| 状态名 | 所属页面 | 数据内容 | 来源 | Provider 类型 |
|--------|----------|----------|------|--------------|
| DietListState | 饮食记录列表页 | 当日饮食记录数组、按餐别分组、总热量 | Drift 本地 Stream 查询 | StreamProvider.autoDispose |
| DietFormState | 饮食记录表单页 | 已选食物列表、各食物份量、备注 | 用户输入 + 食物库查询 | StateNotifierProvider.autoDispose |
| ExerciseListState | 运动记录列表页 | 当日运动记录数组、总消耗热量 | Drift 本地 Stream 查询 | StreamProvider.autoDispose |
| ExerciseFormState | 运动记录表单页 | 运动类型、时长、强度、距离 | 用户输入 | StateNotifierProvider.autoDispose |
| SleepRecordState | 睡眠记录页 | 入睡/醒来时间、质量评分 | Drift 本地 Stream 查询 | StreamProvider.autoDispose |
| ReportState | 报告统计页 | 日/周/月聚合数据、图表数据点 | Drift 聚合查询 | FutureProvider.autoDispose.family(DateRange) |
| FoodSearchState | 食物搜索 | 搜索关键词、匹配结果列表 | Drift 模糊查询 | FutureProvider.autoDispose.family(String) |

#### 瞬时状态（UI 级，不持久化）

- 各表单的中间输入值（TextEditingController 管理）
- 日期选择器当前选中日期
- 下拉刷新 / 加载更多的 loading 状态
- 图表缩放与平移状态
- BottomSheet / Dialog 展开收起状态

### 3.3 数据实体与 Drift 表定义

#### 实体: User

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 (UUID) | API |
| nickname | String | 否 | 昵称 | API / 用户输入 |
| email | String | 是 | 邮箱 | API |
| avatarUrl | String | 是 | 头像 URL | API |
| height | double | 是 | 身高 (cm) | 用户输入 |
| weight | double | 是 | 体重 (kg) | 用户输入 |
| birthday | DateTime | 是 | 出生日期 | 用户输入 |
| createdAt | DateTime | 否 | 注册时间 | API |

#### 实体: DietRecord — 一次饮食记录（如"午餐"）

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | 所属用户 FK → User | 自动填充 |
| mealType | Enum(breakfast/lunch/dinner/snack) | 否 | 餐别 | 用户选择 |
| recordedAt | DateTime | 否 | 记录日期时间 | 用户选择/自动 |
| totalCalories | double | 否 | 总热量 (kcal)，由子条目汇总计算 | 本地计算 |
| note | String | 是 | 备注 | 用户输入 |
| syncedAt | DateTime | 是 | 最后同步时间，null 表示待同步 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: DietItem — 饮食条目（一条记录中的单个食物）

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 | 本地生成 |
| dietRecordId | String | 否 | FK → DietRecord | 关联 |
| foodName | String | 否 | 食物名称 | 食物库 / 用户输入 |
| quantity | double | 否 | 数量 | 用户输入 |
| unit | String | 否 | 单位 (g / ml / 份) | 用户选择 |
| caloriesPer100 | double | 否 | 每 100g/ml 热量 (kcal) | 食物库 |
| protein | double | 是 | 蛋白质 (g) | 食物库 |
| fat | double | 是 | 脂肪 (g) | 食物库 |
| carbs | double | 是 | 碳水化合物 (g) | 食物库 |

#### 实体: ExerciseRecord — 运动记录

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | FK → User | 自动填充 |
| exerciseType | String | 否 | 运动类型 (跑步/游泳/骑行/力量训练等) | 用户选择 |
| durationMinutes | int | 否 | 时长 (分钟) | 用户输入 |
| caloriesBurned | double | 否 | 消耗热量 (kcal) | 本地计算 (基于类型+时长+强度) |
| intensity | Enum(low/medium/high) | 否 | 运动强度 | 用户选择 |
| distance | double | 是 | 距离 (km)，仅适用于跑步/骑行等 | 用户输入 |
| recordedAt | DateTime | 否 | 运动时间 | 用户选择 |
| note | String | 是 | 备注 | 用户输入 |
| syncedAt | DateTime | 是 | 最后同步时间 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: SleepRecord — 睡眠记录

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 (UUID) | 本地生成 |
| userId | String | 否 | FK → User | 自动填充 |
| bedtime | DateTime | 否 | 入睡时间 | 用户输入 |
| wakeTime | DateTime | 否 | 醒来时间 | 用户输入 |
| durationMinutes | int | 否 | 睡眠时长 (分钟) | 本地计算 (wakeTime - bedtime) |
| qualityScore | int | 是 | 睡眠质量 (1-5 星) | 用户评分 |
| note | String | 是 | 备注 (如做梦、夜醒次数) | 用户输入 |
| syncedAt | DateTime | 是 | 最后同步时间 | 本地记录 |
| createdAt | DateTime | 否 | 创建时间 | 本地生成 |

#### 实体: FoodItem — 食物库（预置 + 用户自定义）

| 字段 | 类型 | 可空 | 说明 | 来源 |
|------|------|------|------|------|
| id | String | 否 | 唯一标识 | API / 本地生成 |
| name | String | 否 | 食物名称 | 预置 / 用户输入 |
| category | String | 否 | 分类 (谷物/蔬菜/水果/肉类/乳制品/零食等) | 预置 |
| caloriesPer100 | double | 否 | 每 100g 热量 (kcal) | 预置 / 用户输入 |
| protein | double | 是 | 蛋白质 (g / 100g) | 预置 |
| fat | double | 是 | 脂肪 (g / 100g) | 预置 |
| carbs | double | 是 | 碳水化合物 (g / 100g) | 预置 |
| isCustom | bool | 否 | 是否用户自定义（自定义条目不被远端覆盖） | 系统标记 |

#### Drift 索引策略

| 表 | 索引字段 | 用途 |
|----|---------|------|
| diet_records | (user_id, recorded_at) | 按日期查询用户某天的饮食记录 |
| diet_items | (diet_record_id) | 查询某次饮食的所有食物条目 |
| exercise_records | (user_id, recorded_at) | 按日期查询运动记录 |
| sleep_records | (user_id, bedtime) | 按日期查询睡眠记录 |
| food_items | (name) | 食物名称模糊搜索 |
| diet_records | (synced_at) WHERE synced_at IS NULL | 找出待同步的饮食记录 |
| exercise_records | (synced_at) WHERE synced_at IS NULL | 找出待同步的运动记录 |
| sleep_records | (synced_at) WHERE synced_at IS NULL | 找出待同步的睡眠记录 |

### 3.4 缓存策略

| 资源 | 策略 | TTL | 失效条件 | 冲突解决 |
|------|------|-----|----------|----------|
| 健康记录 (饮食/运动/睡眠) | **Local-First** | 永不过期（本地即真相） | 用户主动同步或联网自动上传 | 时间戳合并：后写入者覆盖 |
| 食物库 | **Cache-First** | 7 天 | 版本升级时全量更新预置库 | 服务端优先，但用户自定义条目 (isCustom=true) 永远保留 |
| 用户信息 | **Network-First** | 30 分钟 | 用户登出时清除全部缓存 | 服务端优先 |

---

**CHECKPOINT — 核心架构骨架与数据结构确认**

> 以上输出了 Flutter 移动端的 Clean Architecture 分层、Riverpod 状态管理架构树、6 个 Drift 数据实体定义（含索引策略）和 3 类缓存策略。所有设计均面向**本地存储和客户端状态管理**，不包含后端建表 SQL 或 REST API 路由定义（本项目为移动端 App，后端 API 属于另一个服务的职责范围）。
>
> 请确认模块划分和数据结构是否符合预期。

**(用户确认无误，继续下一步)**

---

## Step 4: 细化接口与内部契约细节

### 4.1 核心 Repository 接口契约

```
[DietRepository] — 饮食记录数据编排，负责协调本地数据库与远端 API

- Public Methods:
  - watchDietRecords(DateTime date): Stream<List<DietRecord>> — 监听指定日期的饮食记录（Drift Stream，数据变更自动推送）
  - getDietRecordWithItems(String id): Future<(DietRecord, List<DietItem>)?> — 获取单条记录详情及其所有食物条目
  - addDietRecord(DietRecord record, List<DietItem> items): Future<void> — 新增饮食记录及其食物条目（事务写入）
  - updateDietRecord(DietRecord record, List<DietItem> items): Future<void> — 更新饮食记录（先删旧条目再写新条目）
  - deleteDietRecord(String id): Future<void> — 删除记录（软删除，标记待同步删除）
  - syncPendingRecords(): Future<SyncResult> — 将 syncedAt=null 的记录批量上传到远端
  - getDailyCalorieSummary(DateTime date): Future<double> — 获取某日总摄入热量

- Dependencies:
  - DietLocalDataSource (Drift DAO)
  - DietRemoteDataSource (Dio API 调用)
```

```
[ExerciseRepository] — 运动记录数据编排

- Public Methods:
  - watchExerciseRecords(DateTime date): Stream<List<ExerciseRecord>> — 监听指定日期的运动记录
  - addExerciseRecord(ExerciseRecord record): Future<void> — 新增运动记录
  - updateExerciseRecord(ExerciseRecord record): Future<void> — 更新运动记录
  - deleteExerciseRecord(String id): Future<void> — 删除记录（软删除）
  - syncPendingRecords(): Future<SyncResult> — 同步未上传记录
  - getDailyCalorieBurned(DateTime date): Future<double> — 获取某日运动总消耗热量

- Dependencies:
  - ExerciseLocalDataSource (Drift DAO)
  - ExerciseRemoteDataSource (Dio API 调用)
```

```
[SleepRepository] — 睡眠记录数据编排

- Public Methods:
  - watchSleepRecord(DateTime date): Stream<SleepRecord?> — 监听指定日期的睡眠记录（每日至多一条）
  - addSleepRecord(SleepRecord record): Future<void> — 新增睡眠记录
  - updateSleepRecord(SleepRecord record): Future<void> — 更新睡眠记录
  - deleteSleepRecord(String id): Future<void> — 删除记录
  - syncPendingRecords(): Future<SyncResult> — 同步
  - getAverageSleepDuration(DateTime start, DateTime end): Future<double> — 获取时间段内日均睡眠时长 (分钟)

- Dependencies:
  - SleepLocalDataSource (Drift DAO)
  - SleepRemoteDataSource (Dio API 调用)
```

```
[ReportRepository] — 健康报告聚合查询（纯本地，不涉及远端）

- Public Methods:
  - getDailySummary(DateTime date): Future<DailySummary> — 日报：当日热量摄入/消耗/睡眠时长/各餐分布
  - getWeeklySummary(DateTime weekStart): Future<WeeklySummary> — 周报：7 天每日汇总数组 + 趋势
  - getMonthlySummary(int year, int month): Future<MonthlySummary> — 月报：月度汇总与趋势分析

- Dependencies:
  - DietLocalDataSource (聚合饮食数据)
  - ExerciseLocalDataSource (聚合运动数据)
  - SleepLocalDataSource (聚合睡眠数据)
```

```
[FoodItemRepository] — 食物库管理

- Public Methods:
  - searchFoods(String query): Future<List<FoodItem>> — 按名称模糊搜索食物（LIKE '%query%'）
  - getFoodsByCategory(String category): Future<List<FoodItem>> — 按分类获取食物列表
  - addCustomFood(FoodItem item): Future<void> — 用户自定义食物（isCustom=true）
  - syncFoodDatabase(): Future<void> — 从远端拉取食物库更新，合并到本地

- Dependencies:
  - FoodLocalDataSource (Drift DAO)
  - FoodRemoteDataSource (Dio API 调用)
```

### 4.2 核心 StateNotifier 契约

```
[AuthNotifier] — 管理登录/登出状态与 Token 生命周期

- Public Methods:
  - login(String email, String password): Future<void> — 邮箱密码登录
  - logout(): Future<void> — 登出并清除本地 Token
  - refreshToken(): Future<bool> — 静默刷新 Token
  - checkAuthStatus(): Future<void> — App 启动时检查本地 Token 有效性

- State: AuthState (freezed union)
  - AuthState.initial()                           — 初始态（正在检查）
  - AuthState.authenticated(User user, String token) — 已登录
  - AuthState.unauthenticated()                   — 未登录
  - AuthState.error(String message)               — 认证错误

- Dependencies:
  - AuthRepository
  - SecureStorageService
```

```
[DietFormNotifier] — 管理饮食记录表单的编辑状态

- Public Methods:
  - addFoodItem(FoodItem food, double quantity, String unit): void — 添加一个食物条目
  - removeFoodItem(int index): void — 移除食物条目
  - updateQuantity(int index, double quantity): void — 修改某条目的份量
  - setMealType(MealType type): void — 设置餐别
  - setNote(String note): void — 设置备注
  - submit(): Future<void> — 提交保存（调用 DietRepository）
  - getTotalCalories(): double — 实时计算当前总热量

- State: DietFormState (freezed)
  - mealType: MealType
  - items: List<(FoodItem, double quantity, String unit)>
  - note: String
  - totalCalories: double (computed)
  - isSubmitting: bool

- Dependencies:
  - DietRepository
```

### 4.3 Riverpod Provider 完整注册表

```dart
// ====== 基础设施 Providers ======

/// Drift 数据库单例
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() => db.close());
  return db;
});

/// Dio HTTP 客户端单例
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: AppConfig.apiBaseUrl,
    connectTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 30),
  ));
  dio.interceptors.addAll([
    AuthInterceptor(ref),
    ConnectivityInterceptor(),
    LogInterceptor(requestBody: true, responseBody: true),
    ErrorInterceptor(),
  ]);
  return dio;
});

/// 安全存储
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});

// ====== 全局状态 Providers ======

/// 认证状态
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authRepositoryProvider),
    ref.watch(secureStorageProvider),
  );
});

/// 应用配置
final appConfigProvider = StateNotifierProvider<AppConfigNotifier, AppConfig>((ref) {
  return AppConfigNotifier();
});

// ====== Repository Providers ======

final dietRepositoryProvider = Provider<DietRepository>((ref) {
  return DietRepositoryImpl(
    localDataSource: DietLocalDataSource(ref.watch(appDatabaseProvider)),
    remoteDataSource: DietRemoteDataSource(ref.watch(dioProvider)),
  );
});

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  return ExerciseRepositoryImpl(
    localDataSource: ExerciseLocalDataSource(ref.watch(appDatabaseProvider)),
    remoteDataSource: ExerciseRemoteDataSource(ref.watch(dioProvider)),
  );
});

final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  return SleepRepositoryImpl(
    localDataSource: SleepLocalDataSource(ref.watch(appDatabaseProvider)),
    remoteDataSource: SleepRemoteDataSource(ref.watch(dioProvider)),
  );
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(
    dietDataSource: DietLocalDataSource(ref.watch(appDatabaseProvider)),
    exerciseDataSource: ExerciseLocalDataSource(ref.watch(appDatabaseProvider)),
    sleepDataSource: SleepLocalDataSource(ref.watch(appDatabaseProvider)),
  );
});

final foodRepositoryProvider = Provider<FoodItemRepository>((ref) {
  return FoodItemRepositoryImpl(
    localDataSource: FoodLocalDataSource(ref.watch(appDatabaseProvider)),
    remoteDataSource: FoodRemoteDataSource(ref.watch(dioProvider)),
  );
});

// ====== 页面级 Providers ======

/// 饮食记录列表（按日期实时监听）
final dietRecordsProvider = StreamProvider.autoDispose
    .family<List<DietRecord>, DateTime>((ref, date) {
  return ref.watch(dietRepositoryProvider).watchDietRecords(date);
});

/// 运动记录列表
final exerciseRecordsProvider = StreamProvider.autoDispose
    .family<List<ExerciseRecord>, DateTime>((ref, date) {
  return ref.watch(exerciseRepositoryProvider).watchExerciseRecords(date);
});

/// 睡眠记录
final sleepRecordProvider = StreamProvider.autoDispose
    .family<SleepRecord?, DateTime>((ref, date) {
  return ref.watch(sleepRepositoryProvider).watchSleepRecord(date);
});

/// 日报汇总
final dailySummaryProvider = FutureProvider.autoDispose
    .family<DailySummary, DateTime>((ref, date) {
  return ref.watch(reportRepositoryProvider).getDailySummary(date);
});

/// 周报汇总
final weeklySummaryProvider = FutureProvider.autoDispose
    .family<WeeklySummary, DateTime>((ref, weekStart) {
  return ref.watch(reportRepositoryProvider).getWeeklySummary(weekStart);
});

/// 月报汇总
final monthlySummaryProvider = FutureProvider.autoDispose
    .family<MonthlySummary, ({int year, int month})>((ref, params) {
  return ref.watch(reportRepositoryProvider).getMonthlySummary(params.year, params.month);
});

/// 食物搜索
final foodSearchProvider = FutureProvider.autoDispose
    .family<List<FoodItem>, String>((ref, query) {
  if (query.length < 2) return [];
  return ref.watch(foodRepositoryProvider).searchFoods(query);
});

/// 饮食表单状态
final dietFormProvider = StateNotifierProvider.autoDispose<DietFormNotifier, DietFormState>((ref) {
  return DietFormNotifier(ref.watch(dietRepositoryProvider));
});
```

### 4.4 网络层架构

#### 基础配置

- **Base URL**: 通过 `--dart-define=API_BASE_URL=xxx` 注入，按环境区分 (dev / staging / prod)
- **超时**: 连接 10s，读取 30s
- **重试**: 网络错误自动重试 3 次，指数退避 (1s → 2s → 4s)

#### Interceptor 链

| 顺序 | 名称 | 职责 |
|------|------|------|
| 1 | AuthInterceptor | 自动注入 `Authorization: Bearer {token}`；遇 401 时尝试用 refresh_token 刷新，刷新失败触发 `authProvider` 状态变为 `unauthenticated` |
| 2 | ConnectivityInterceptor | 请求前检测网络状态，无网络时直接抛出 `NetworkException`，让 Repository 走本地缓存回退 |
| 3 | LogInterceptor | Debug 模式下打印请求/响应详情（kDebugMode 守卫） |
| 4 | ErrorInterceptor | 将 `DioException` 转换为应用层 `AppException` 类型 |

#### 统一异常类型

```dart
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
}

class NetworkException extends AppException {
  const NetworkException([super.message = '网络不可用，请检查网络连接']);
}

class ServerException extends AppException {
  const ServerException(this.statusCode, [super.message = '服务器异常']);
  final int statusCode;
}

class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = '登录已过期，请重新登录']);
}

class BusinessException extends AppException {
  const BusinessException(this.code, super.message);
  final String code; // 如 "FOOD_NOT_FOUND", "RECORD_CONFLICT"
}

class CacheException extends AppException {
  const CacheException([super.message = '本地数据读写失败']);
}
```

#### 错误处理流程

| 异常场景 | 处理方式 |
|----------|----------|
| 网络不可达 | 提示用户检查网络；如有本地缓存则展示缓存数据 + 离线标记 |
| 401 Unauthorized | 尝试 refresh_token 刷新 → 成功则重试原请求 → 失败则跳转登录页 |
| 5xx Server Error | 显示通用错误提示，自动上报异常日志 |
| 业务错误 (4xx) | 解析响应中的 error code，显示对应中文提示 |
| 本地缓存异常 | 记录日志，降级为网络请求（如果有网络） |

### 4.5 导航架构

#### 路由表

| 路由 | 页面 | 参数 | 认证要求 |
|------|------|------|----------|
| `/splash` | SplashScreen | 无 | 否 |
| `/login` | LoginPage | 无 | 否 |
| `/register` | RegisterPage | 无 | 否 |
| `/` | ShellRoute (Tab 容器) | 无 | 是 |
| `/dashboard` | DashboardPage (Tab 0) | 无 | 是 |
| `/diet` | DietListPage (Tab 1) | 无 | 是 |
| `/exercise` | ExerciseListPage (Tab 2) | 无 | 是 |
| `/profile` | ProfilePage (Tab 3) | 无 | 是 |
| `/diet/add` | DietFormPage | mealType?: MealType (query) | 是 |
| `/diet/:id` | DietDetailPage | id: String (path) | 是 |
| `/exercise/add` | ExerciseFormPage | 无 | 是 |
| `/exercise/:id` | ExerciseDetailPage | id: String (path) | 是 |
| `/sleep/record` | SleepRecordPage | date?: DateTime (query) | 是 |
| `/report` | ReportPage | period?: day/week/month (query) | 是 |
| `/food/search` | FoodSearchPage | 无 | 是 |
| `/settings` | SettingsPage | 无 | 是 |

#### 导航守卫

- `GoRouter.redirect`: 监听 `authProvider` 状态，未登录用户访问需认证页面时重定向到 `/login?redirect={originalPath}`
- 登录成功后读取 `redirect` 参数回跳到原始目标路由
- `/splash` 页面调用 `authNotifier.checkAuthStatus()` 后自动跳转 `/dashboard` 或 `/login`

#### Tab 导航结构

```
BottomNavigationBar (ShellRoute)
  ├── Tab 0: 今日总览 (DashboardPage)
  │     └── 今日热量摄入/消耗/睡眠汇总卡片 + 快捷记录入口
  ├── Tab 1: 饮食 (DietListPage)
  │     └── 按餐别分组展示今日饮食记录 + FAB 添加
  ├── Tab 2: 运动 (ExerciseListPage)
  │     └── 今日运动记录列表 + FAB 添加
  └── Tab 3: 我的 (ProfilePage)
        └── 个人信息、睡眠记录入口、健康报告入口、设置入口
```

### 4.6 聚合数据模型（报告用）

```
[DailySummary] — 日报汇总
- date: DateTime — 日期
- totalCaloriesIn: double — 总摄入热量 (kcal)
- totalCaloriesOut: double — 总消耗热量 (kcal)
- netCalories: double — 净热量 (摄入 - 消耗)
- mealBreakdown: Map<MealType, double> — 各餐热量分布
- nutrientBreakdown: {protein: double, fat: double, carbs: double} — 三大营养素分布
- exerciseDurationMinutes: int — 总运动时长
- sleepDurationMinutes: int? — 睡眠时长 (null 表示未记录)
- sleepQuality: int? — 睡眠质量评分

[WeeklySummary] — 周报汇总
- weekStart: DateTime — 周起始日
- dailySummaries: List<DailySummary> — 7 天每日汇总
- avgCaloriesIn: double — 日均摄入
- avgCaloriesOut: double — 日均消耗
- avgSleepDuration: double — 日均睡眠时长
- exerciseDayCount: int — 有运动的天数
- trend: CalorieTrend (enum: up / stable / down) — 热量趋势

[MonthlySummary] — 月报汇总
- year: int — 年
- month: int — 月
- weeklySummaries: List<WeeklySummary> — 4~5 周汇总
- totalExerciseDays: int — 运动天数
- bestSleepDay: DateTime? — 睡眠最佳日
- worstSleepDay: DateTime? — 睡眠最差日
- calorieGoalAchievedDays: int — 热量目标达标天数
- avgDailyCaloriesIn: double — 月日均摄入
```

```
[SyncResult] — 同步结果
- successCount: int — 成功上传的记录数
- failedCount: int — 失败的记录数
- failedIds: List<String> — 失败记录的 ID（供重试）
- syncedAt: DateTime — 同步完成时间
```

---

**CHECKPOINT — 详尽契约确认**

> 以上输出了完整的内部契约：5 个 Repository 接口定义、2 个核心 StateNotifier 契约、完整的 Riverpod Provider 注册表、Dio 网络层拦截器链与异常体系、go_router 路由表与守卫逻辑、以及报告聚合数据模型。
>
> 所有契约均面向 **Flutter 客户端内部结构**，不涉及后端 REST API 路由定义（后端为独立服务）。请最终确认。

**(用户确认无误，继续下一步)**

---

## Step 5: 归档技术文档与拆解技术任务

### 5.1 架构文档 → `docs/2_architecture/architecture.md`

写入内容涵盖：
- 项目技术栈清单（Flutter + Riverpod + Dio + go_router + Drift）
- Clean Architecture 分层架构图与各层职责边界
- 状态管理架构树（全局/页面级/瞬时状态）
- 网络层架构（Dio + 4 层 Interceptor 链）
- 导航架构（go_router 路由表 + 认证守卫 + Tab 结构）
- 缓存策略表（Local-First / Cache-First / Network-First）
- 技术选型决策记录（每项附理由：为什么选 A 而非 B）

### 5.2 数据模型文档 → `docs/2_architecture/data_models.md`

写入内容涵盖：
- 6 个 Drift 表定义（User / DietRecord / DietItem / ExerciseRecord / SleepRecord / FoodItem）
- 索引策略（含条件索引）
- 序列化方案（freezed + json_serializable，通过 build_runner 代码生成）
- 4 个聚合模型定义（DailySummary / WeeklySummary / MonthlySummary / SyncResult）
- 枚举定义（MealType / ExerciseIntensity / CalorieTrend）

### 5.3 内部契约文档 → `docs/specs/system_interfaces.md`

写入内容涵盖：
- 5 个 Repository 公共接口契约（含方法签名、参数、返回值、职责说明）
- 2 个核心 StateNotifier 契约（AuthNotifier / DietFormNotifier）
- Riverpod Provider 完整注册表（含类型和依赖关系）
- AppException sealed class 统一异常体系
- 错误处理流程矩阵

### 5.4 技术任务拆解 → `docs/master/TASK_BOARD.md`

以下技术任务注入 TASK_BOARD：

#### Phase 0: 基建任务（前置，阻塞所有业务开发）

| 任务 ID | 任务名称 | 优先级 | 依赖 | 预估 | 备注 |
|---------|----------|--------|------|------|------|
| T-ARCH-001 | 搭建项目分层目录结构 (lib/core, features, shared) | P0 | 无 | 0.5h | 创建所有目录骨架 |
| T-ARCH-002 | 新增依赖：freezed, json_serializable, flutter_secure_storage, fl_chart, build_runner | P0 | 无 | 0.5h | 更新 pubspec.yaml |
| T-ARCH-003 | 定义 AppException sealed class 统一异常体系 | P0 | T-ARCH-001 | 1h | 含 5 种异常子类 |
| T-ARCH-004 | 封装 Dio 网络客户端 + 4 个 Interceptor | P0 | T-ARCH-001, T-ARCH-003 | 3h | AuthInterceptor 依赖 T-ARCH-006 完成后联调 |
| T-ARCH-005 | 定义所有 freezed 数据实体 + JSON 序列化 | P0 | T-ARCH-001, T-ARCH-002 | 3h | 6 个实体 + 4 个聚合模型 + 枚举，需运行 build_runner |
| T-ARCH-006 | 实现 AuthNotifier + Token 安全存储 (flutter_secure_storage) | P0 | T-ARCH-001, T-ARCH-003, T-ARCH-005 | 3h | 含登录/登出/Token 刷新 |
| T-ARCH-007 | 配置 Drift 数据库主类 + 初始 Migration (v1) | P0 | T-ARCH-001, T-ARCH-005 | 3h | 含所有 6 个表定义 + 索引 |
| T-ARCH-008 | 实现 Drift DAO 层 (4 个 DAO: Diet, Exercise, Sleep, Food) | P0 | T-ARCH-007 | 4h | 含 Stream 查询和聚合查询 |
| T-ARCH-009 | 配置 go_router 路由表 + 认证守卫 + Tab Shell | P0 | T-ARCH-006 | 2h | redirect 逻辑依赖 AuthState |
| T-ARCH-010 | 注册所有 Riverpod Providers (基础设施层 + Repository 层) | P0 | T-ARCH-004, T-ARCH-008 | 2h | 集中管理依赖注入 |

#### Phase 1: 核心业务模块

| 任务 ID | 任务名称 | 优先级 | 依赖 | 预估 | 备注 |
|---------|----------|--------|------|------|------|
| T-FEAT-001 | 饮食记录模块 — Repository 实现 + Providers | P1 | T-ARCH-010 | 3h | Local-First 策略，事务写入 |
| T-FEAT-002 | 饮食记录模块 — UI (列表页 + 表单页 + 食物搜索) | P1 | T-FEAT-001, T-ARCH-009 | 5h | DietFormNotifier 状态管理 |
| T-FEAT-003 | 食物库模块 — Repository + 预置食物 JSON 数据导入 | P1 | T-ARCH-010 | 3h | 首次启动时导入预置数据 |
| T-FEAT-004 | 运动记录模块 — Repository 实现 + Providers | P1 | T-ARCH-010 | 2h | |
| T-FEAT-005 | 运动记录模块 — UI (列表页 + 表单页) | P1 | T-FEAT-004, T-ARCH-009 | 4h | 含运动类型选择器 |
| T-FEAT-006 | 睡眠记录模块 — Repository 实现 + Providers | P1 | T-ARCH-010 | 2h | |
| T-FEAT-007 | 睡眠记录模块 — UI (记录页) | P1 | T-FEAT-006, T-ARCH-009 | 3h | 含时间选择器和质量评分 |

#### Phase 2: 汇总与增强

| 任务 ID | 任务名称 | 优先级 | 依赖 | 预估 | 备注 |
|---------|----------|--------|------|------|------|
| T-FEAT-008 | 今日总览 Dashboard — UI (汇总卡片 + 快捷入口) | P1 | T-FEAT-001, T-FEAT-004, T-FEAT-006 | 4h | 聚合三类数据的 DailySummary |
| T-FEAT-009 | 健康报告模块 — 聚合查询 + 图表 UI (日/周/月报) | P2 | T-FEAT-001, T-FEAT-004, T-FEAT-006 | 6h | fl_chart 折线图/柱状图；**技术风险：大数据量月报聚合查询性能** |
| T-FEAT-010 | 离线同步引擎 — 批量上传待同步记录 + 冲突处理 | P2 | T-FEAT-001, T-FEAT-004, T-FEAT-006 | 5h | **技术风险：冲突解决策略需仔细测试**；建议使用 Connectivity Plus 监听网络恢复自动触发 |
| T-FEAT-011 | 用户个人信息页 + 设置页 UI | P2 | T-ARCH-006, T-ARCH-009 | 3h | 含身高/体重/生日编辑、主题切换 |
| T-FEAT-012 | 登录/注册页 UI | P1 | T-ARCH-006, T-ARCH-009 | 3h | 邮箱密码表单 + 验证 |

#### 依赖流转关系图

```
T-ARCH-001 (目录结构) + T-ARCH-002 (新增依赖)
  │
  ├── T-ARCH-003 (异常体系)
  │     └── T-ARCH-004 (Dio 网络层) ────────────────────────┐
  │                                                          │
  ├── T-ARCH-005 (freezed 实体)                              │
  │     ├── T-ARCH-006 (Auth) ── T-ARCH-009 (Router) ───┐   │
  │     │                                                │   │
  │     └── T-ARCH-007 (Drift DB) ── T-ARCH-008 (DAO) ──┤   │
  │                                                      │   │
  │                              T-ARCH-010 (Providers) ←┘───┘
  │                                    │
  │     ┌──────────────────────────────┤
  │     │              │               │
  │  T-FEAT-001     T-FEAT-004     T-FEAT-006     T-FEAT-003
  │  (饮食 Repo)   (运动 Repo)    (睡眠 Repo)    (食物库)
  │     │              │               │
  │  T-FEAT-002     T-FEAT-005     T-FEAT-007
  │  (饮食 UI)     (运动 UI)      (睡眠 UI)
  │     │              │               │
  │     └──────────────┴───────────────┘
  │                    │
  │              T-FEAT-008 (Dashboard)
  │                    │
  │     ┌──────────────┤
  │     │              │
  │  T-FEAT-009     T-FEAT-010
  │  (报告图表)    (离线同步)
```

#### 技术风险标注

| 任务 | 风险描述 | 缓解策略 |
|------|----------|----------|
| T-FEAT-009 (报告图表) | 月报需聚合 30 天 x 3 类数据，数据量增长后查询可能变慢 | 预计算：每日结束时写入一条 DailySummary 快照到独立表，月报直接查快照表 |
| T-FEAT-010 (离线同步) | 多设备同时编辑同一记录可能导致冲突 | V1 采用"后写入者胜"策略（比较 updatedAt），V2 再考虑合并策略 |
| T-ARCH-007 (Drift DB) | Schema 升级需要 Migration 脚本，测试不足可能丢数据 | 每个 Migration 写单元测试，测试数据从 v(N-1) 到 v(N) 的完整迁移 |

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[环境硬管控/阶段完结锁] 技术设计阶段已彻底结束。上下文缓存已满荷。
为避免在后续真正敲打代码时产生记忆污染或幻觉，强烈禁止 AI 自动越权开始编写业务代码。控制权交回人类主理人。

下一步：请强烈建议用户新开干净的 AI 对话 (Clear Context)，然后在全新的沙盘中直接呼叫 orchestrator：
oms-orch-dispatch {首选角色类别} T-ARCH-001 开始进行绝对安全的契约编程！
```
