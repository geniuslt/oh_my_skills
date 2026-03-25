# Flutter 健康管理 App - 架构设计

## 1. 架构概览

采用 **Clean Architecture + Feature-first** 的分层架构，结合 Riverpod 进行状态管理，Dio 处理网络请求。整体分为四层：

```
┌─────────────────────────────────────────────┐
│              Presentation Layer             │
│         (Pages, Widgets, Controllers)       │
├─────────────────────────────────────────────┤
│              Application Layer              │
│            (Use Cases / Services)           │
├─────────────────────────────────────────────┤
│               Domain Layer                  │
│       (Entities, Repository Interfaces)     │
├─────────────────────────────────────────────┤
│            Infrastructure Layer             │
│  (Repository Impl, Data Sources, Models)    │
└─────────────────────────────────────────────┘
```

## 2. 目录结构

```
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/
│   │   ├── api_endpoints.dart
│   │   └── app_constants.dart
│   ├── errors/
│   │   ├── failures.dart
│   │   └── exceptions.dart
│   ├── network/
│   │   ├── dio_client.dart
│   │   ├── api_interceptor.dart
│   │   └── network_info.dart
│   ├── router/
│   │   └── app_router.dart
│   ├── theme/
│   │   ├── app_theme.dart
│   │   └── app_colors.dart
│   └── utils/
│       ├── date_utils.dart
│       └── validators.dart
│
├── features/
│   ├── auth/
│   │   ├── domain/
│   │   ├── data/
│   │   ├── application/
│   │   └── presentation/
│   │
│   ├── diet/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── food_item.dart
│   │   │   │   ├── meal.dart
│   │   │   │   └── daily_diet_summary.dart
│   │   │   └── repositories/
│   │   │       └── diet_repository.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   │   ├── food_item_model.dart
│   │   │   │   ├── meal_model.dart
│   │   │   │   └── daily_diet_summary_model.dart
│   │   │   ├── datasources/
│   │   │   │   ├── diet_remote_datasource.dart
│   │   │   │   └── diet_local_datasource.dart
│   │   │   └── repositories/
│   │   │       └── diet_repository_impl.dart
│   │   ├── application/
│   │   │   ├── diet_notifier.dart
│   │   │   └── diet_providers.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── diet_home_page.dart
│   │       │   ├── add_meal_page.dart
│   │       │   └── food_search_page.dart
│   │       └── widgets/
│   │           ├── meal_card.dart
│   │           ├── nutrition_summary.dart
│   │           └── food_item_tile.dart
│   │
│   ├── exercise/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── exercise.dart
│   │   │   │   ├── exercise_session.dart
│   │   │   │   └── daily_exercise_summary.dart
│   │   │   └── repositories/
│   │   │       └── exercise_repository.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── datasources/
│   │   │   └── repositories/
│   │   ├── application/
│   │   │   ├── exercise_notifier.dart
│   │   │   └── exercise_providers.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── exercise_home_page.dart
│   │       │   ├── add_exercise_page.dart
│   │       │   └── exercise_detail_page.dart
│   │       └── widgets/
│   │
│   ├── sleep/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── sleep_record.dart
│   │   │   │   └── sleep_quality.dart
│   │   │   └── repositories/
│   │   │       └── sleep_repository.dart
│   │   ├── data/
│   │   │   ├── models/
│   │   │   ├── datasources/
│   │   │   └── repositories/
│   │   ├── application/
│   │   │   ├── sleep_notifier.dart
│   │   │   └── sleep_providers.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── sleep_home_page.dart
│   │       │   └── add_sleep_page.dart
│   │       └── widgets/
│   │
│   ├── reports/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   │   ├── health_report.dart
│   │   │   │   └── report_period.dart
│   │   │   └── repositories/
│   │   │       └── report_repository.dart
│   │   ├── data/
│   │   ├── application/
│   │   │   ├── report_notifier.dart
│   │   │   └── report_providers.dart
│   │   └── presentation/
│   │       ├── pages/
│   │       │   ├── report_dashboard_page.dart
│   │       │   └── report_detail_page.dart
│   │       └── widgets/
│   │           ├── trend_chart.dart
│   │           └── stat_card.dart
│   │
│   └── home/
│       └── presentation/
│           ├── pages/
│           │   └── home_page.dart
│           └── widgets/
│               ├── today_summary_card.dart
│               └── quick_action_bar.dart
│
└── shared/
    ├── widgets/
    │   ├── loading_indicator.dart
    │   ├── error_view.dart
    │   └── date_picker_field.dart
    └── providers/
        └── shared_providers.dart
```

## 3. 数据实体设计 (Domain Entities)

### 3.1 饮食模块

```dart
// food_item.dart
class FoodItem {
  final String id;
  final String name;
  final double calories;       // kcal
  final double protein;        // g
  final double carbohydrates;  // g
  final double fat;            // g
  final double fiber;          // g
  final double servingSize;    // g
  final String? imageUrl;

  const FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    required this.fiber,
    required this.servingSize,
    this.imageUrl,
  });
}

// meal.dart
enum MealType { breakfast, lunch, dinner, snack }

class Meal {
  final String id;
  final MealType type;
  final DateTime recordedAt;
  final List<MealEntry> entries;

  const Meal({
    required this.id,
    required this.type,
    required this.recordedAt,
    required this.entries,
  });

  double get totalCalories =>
      entries.fold(0, (sum, e) => sum + e.calories);
}

class MealEntry {
  final FoodItem foodItem;
  final double quantity;     // 份数
  final double calories;     // 计算后的实际卡路里

  const MealEntry({
    required this.foodItem,
    required this.quantity,
    required this.calories,
  });
}

// daily_diet_summary.dart
class DailyDietSummary {
  final DateTime date;
  final List<Meal> meals;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double calorieGoal;

  const DailyDietSummary({
    required this.date,
    required this.meals,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    required this.calorieGoal,
  });

  double get calorieProgress => totalCalories / calorieGoal;
}
```

### 3.2 运动模块

```dart
// exercise.dart
enum ExerciseCategory { cardio, strength, flexibility, sports, other }

class Exercise {
  final String id;
  final String name;
  final ExerciseCategory category;
  final double caloriesPerMinute; // 每分钟消耗卡路里(估算)
  final String? iconName;

  const Exercise({
    required this.id,
    required this.name,
    required this.category,
    required this.caloriesPerMinute,
    this.iconName,
  });
}

// exercise_session.dart
class ExerciseSession {
  final String id;
  final Exercise exercise;
  final DateTime startTime;
  final int durationMinutes;
  final double caloriesBurned;
  final int? heartRateAvg;
  final String? notes;

  const ExerciseSession({
    required this.id,
    required this.exercise,
    required this.startTime,
    required this.durationMinutes,
    required this.caloriesBurned,
    this.heartRateAvg,
    this.notes,
  });
}

// daily_exercise_summary.dart
class DailyExerciseSummary {
  final DateTime date;
  final List<ExerciseSession> sessions;
  final double totalCaloriesBurned;
  final int totalDurationMinutes;
  final int exerciseGoalMinutes;

  const DailyExerciseSummary({
    required this.date,
    required this.sessions,
    required this.totalCaloriesBurned,
    required this.totalDurationMinutes,
    required this.exerciseGoalMinutes,
  });

  double get goalProgress =>
      totalDurationMinutes / exerciseGoalMinutes;
}
```

### 3.3 睡眠模块

```dart
// sleep_quality.dart
enum SleepQuality { poor, fair, good, excellent }

// sleep_record.dart
class SleepRecord {
  final String id;
  final DateTime bedTime;
  final DateTime wakeTime;
  final SleepQuality quality;
  final int? deepSleepMinutes;
  final int? lightSleepMinutes;
  final int? remSleepMinutes;
  final int? awakeMinutes;
  final String? notes;

  const SleepRecord({
    required this.id,
    required this.bedTime,
    required this.wakeTime,
    required this.quality,
    this.deepSleepMinutes,
    this.lightSleepMinutes,
    this.remSleepMinutes,
    this.awakeMinutes,
    this.notes,
  });

  Duration get totalDuration => wakeTime.difference(bedTime);
  double get totalHours => totalDuration.inMinutes / 60.0;
}
```

### 3.4 健康报告模块

```dart
// report_period.dart
enum ReportPeriod { daily, weekly, monthly }

// health_report.dart
class HealthReport {
  final ReportPeriod period;
  final DateTime startDate;
  final DateTime endDate;
  final DietReportData dietData;
  final ExerciseReportData exerciseData;
  final SleepReportData sleepData;

  const HealthReport({
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.dietData,
    required this.exerciseData,
    required this.sleepData,
  });
}

class DietReportData {
  final double avgDailyCalories;
  final double avgProtein;
  final double avgCarbs;
  final double avgFat;
  final List<double> dailyCaloriesTrend; // 趋势数据

  const DietReportData({
    required this.avgDailyCalories,
    required this.avgProtein,
    required this.avgCarbs,
    required this.avgFat,
    required this.dailyCaloriesTrend,
  });
}

class ExerciseReportData {
  final int totalSessions;
  final int totalMinutes;
  final double totalCaloriesBurned;
  final Map<ExerciseCategory, int> categoryBreakdown;
  final List<int> dailyMinutesTrend;

  const ExerciseReportData({
    required this.totalSessions,
    required this.totalMinutes,
    required this.totalCaloriesBurned,
    required this.categoryBreakdown,
    required this.dailyMinutesTrend,
  });
}

class SleepReportData {
  final double avgSleepHours;
  final double avgQualityScore;
  final List<double> dailySleepHoursTrend;

  const SleepReportData({
    required this.avgSleepHours,
    required this.avgQualityScore,
    required this.dailySleepHoursTrend,
  });
}
```

## 4. 状态管理设计 (Riverpod)

### 4.1 核心 Provider 结构

```dart
// core/network/dio_provider.dart
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(
    baseUrl: ApiEndpoints.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
  dio.interceptors.add(ApiInterceptor(ref));
  return dio;
});
```

### 4.2 饮食模块 Providers

```dart
// features/diet/application/diet_providers.dart

// DataSource
final dietRemoteDataSourceProvider = Provider<DietRemoteDataSource>((ref) {
  return DietRemoteDataSourceImpl(ref.watch(dioProvider));
});

final dietLocalDataSourceProvider = Provider<DietLocalDataSource>((ref) {
  return DietLocalDataSourceImpl();
});

// Repository
final dietRepositoryProvider = Provider<DietRepository>((ref) {
  return DietRepositoryImpl(
    remote: ref.watch(dietRemoteDataSourceProvider),
    local: ref.watch(dietLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

// State Notifier - 当日饮食
final dailyDietProvider = AsyncNotifierProvider<DailyDietNotifier, DailyDietSummary>(
  DailyDietNotifier.new,
);

// 食物搜索
final foodSearchProvider = FutureProvider.family<List<FoodItem>, String>(
  (ref, query) async {
    final repo = ref.watch(dietRepositoryProvider);
    return repo.searchFood(query);
  },
);

// 选定日期
final selectedDietDateProvider = StateProvider<DateTime>(
  (ref) => DateTime.now(),
);
```

### 4.3 Diet Notifier 实现

```dart
// features/diet/application/diet_notifier.dart
class DailyDietNotifier extends AsyncNotifier<DailyDietSummary> {
  @override
  Future<DailyDietSummary> build() async {
    final date = ref.watch(selectedDietDateProvider);
    final repo = ref.watch(dietRepositoryProvider);
    return repo.getDailySummary(date);
  }

  Future<void> addMeal(Meal meal) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(dietRepositoryProvider);
      await repo.addMeal(meal);
      return repo.getDailySummary(
        ref.read(selectedDietDateProvider),
      );
    });
  }

  Future<void> deleteMeal(String mealId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final repo = ref.read(dietRepositoryProvider);
      await repo.deleteMeal(mealId);
      return repo.getDailySummary(
        ref.read(selectedDietDateProvider),
      );
    });
  }
}
```

### 4.4 运动与睡眠模块 (同构模式)

```dart
// features/exercise/application/exercise_providers.dart
final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  return ExerciseRepositoryImpl(
    remote: ref.watch(exerciseRemoteDataSourceProvider),
    local: ref.watch(exerciseLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final dailyExerciseProvider =
    AsyncNotifierProvider<DailyExerciseNotifier, DailyExerciseSummary>(
  DailyExerciseNotifier.new,
);

// features/sleep/application/sleep_providers.dart
final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  return SleepRepositoryImpl(
    remote: ref.watch(sleepRemoteDataSourceProvider),
    local: ref.watch(sleepLocalDataSourceProvider),
    networkInfo: ref.watch(networkInfoProvider),
  );
});

final sleepRecordsProvider =
    AsyncNotifierProvider<SleepNotifier, List<SleepRecord>>(
  SleepNotifier.new,
);
```

### 4.5 报告模块 Provider

```dart
// features/reports/application/report_providers.dart
final selectedReportPeriodProvider = StateProvider<ReportPeriod>(
  (ref) => ReportPeriod.weekly,
);

final healthReportProvider = FutureProvider<HealthReport>((ref) async {
  final period = ref.watch(selectedReportPeriodProvider);
  final repo = ref.watch(reportRepositoryProvider);
  return repo.getReport(period);
});
```

## 5. Repository 接口设计

```dart
// features/diet/domain/repositories/diet_repository.dart
abstract class DietRepository {
  Future<DailyDietSummary> getDailySummary(DateTime date);
  Future<List<FoodItem>> searchFood(String query);
  Future<void> addMeal(Meal meal);
  Future<void> updateMeal(Meal meal);
  Future<void> deleteMeal(String mealId);
}

// features/exercise/domain/repositories/exercise_repository.dart
abstract class ExerciseRepository {
  Future<DailyExerciseSummary> getDailySummary(DateTime date);
  Future<List<Exercise>> getExerciseLibrary();
  Future<void> addSession(ExerciseSession session);
  Future<void> deleteSession(String sessionId);
}

// features/sleep/domain/repositories/sleep_repository.dart
abstract class SleepRepository {
  Future<List<SleepRecord>> getRecords(DateTime startDate, DateTime endDate);
  Future<void> addRecord(SleepRecord record);
  Future<void> updateRecord(SleepRecord record);
  Future<void> deleteRecord(String recordId);
}

// features/reports/domain/repositories/report_repository.dart
abstract class ReportRepository {
  Future<HealthReport> getReport(ReportPeriod period);
}
```

## 6. 网络层设计 (Dio)

### 6.1 Dio Client 封装

```dart
// core/network/dio_client.dart
class DioClient {
  final Dio _dio;

  DioClient(this._dio);

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      return await _dio.get<T>(path, queryParameters: queryParameters);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
  }) async {
    try {
      return await _dio.post<T>(path, data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // put, delete 类似...

  AppException _handleError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
        return NetworkException('Connection timeout');
      case DioExceptionType.badResponse:
        return ServerException(
          e.response?.statusCode ?? 500,
          e.response?.data?['message'] ?? 'Server error',
        );
      default:
        return NetworkException('Network error');
    }
  }
}
```

### 6.2 API Interceptor

```dart
// core/network/api_interceptor.dart
class ApiInterceptor extends Interceptor {
  final Ref _ref;

  ApiInterceptor(this._ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // 添加 auth token
    final token = _ref.read(authTokenProvider);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // Token 过期处理 - 刷新或跳转登录
      _ref.read(authNotifierProvider.notifier).onTokenExpired();
    }
    handler.next(err);
  }
}
```

## 7. 数据流向图

```
┌──────────┐    User Action     ┌───────────────┐
│   Page   │ ─────────────────> │  Notifier /    │
│ (Widget) │                    │  Provider      │
│          │ <───────────────── │  (Riverpod)    │
│          │    AsyncValue      │                │
└──────────┘                    └───────┬────────┘
                                        │
                                        │ calls
                                        v
                                ┌───────────────┐
                                │  Repository   │
                                │  (Interface)  │
                                └───────┬────────┘
                                        │
                                        │ implements
                                        v
                                ┌───────────────┐
                         ┌──────│  Repository   │──────┐
                         │      │  (Impl)       │      │
                         │      └───────────────┘      │
                         │                              │
                         v                              v
                 ┌──────────────┐              ┌──────────────┐
                 │   Remote     │              │   Local      │
                 │  DataSource  │              │  DataSource  │
                 │  (Dio/API)   │              │ (SQLite/Hive)│
                 └──────────────┘              └──────────────┘
```

## 8. 离线策略

Repository 实现层采用 **Cache-First with Network Sync** 策略：

1. 读取操作：优先返回本地缓存数据，同时发起网络请求更新缓存
2. 写入操作：先写入本地，标记为"待同步"，有网络时后台同步到服务端
3. 冲突解决：以服务端时间戳为准，采用 last-write-wins 策略

```dart
// data/repositories/diet_repository_impl.dart
class DietRepositoryImpl implements DietRepository {
  final DietRemoteDataSource remote;
  final DietLocalDataSource local;
  final NetworkInfo networkInfo;

  DietRepositoryImpl({
    required this.remote,
    required this.local,
    required this.networkInfo,
  });

  @override
  Future<DailyDietSummary> getDailySummary(DateTime date) async {
    // 先返回本地数据
    final localData = await local.getDailySummary(date);

    if (await networkInfo.isConnected) {
      try {
        final remoteData = await remote.getDailySummary(date);
        await local.cacheDailySummary(remoteData);
        return remoteData.toEntity();
      } catch (_) {
        // 网络失败时降级使用本地数据
      }
    }

    if (localData != null) {
      return localData.toEntity();
    }

    throw CacheException('No cached data available');
  }
}
```

## 9. 路由设计

```dart
// core/router/app_router.dart (使用 go_router)
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, child) => MainShell(child: child),
        branches: [
          // Tab 1: 首页概览
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const HomePage()),
          ]),
          // Tab 2: 饮食
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/diet',
              builder: (_, __) => const DietHomePage(),
              routes: [
                GoRoute(path: 'add', builder: (_, __) => const AddMealPage()),
                GoRoute(path: 'search', builder: (_, __) => const FoodSearchPage()),
              ],
            ),
          ]),
          // Tab 3: 运动
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/exercise',
              builder: (_, __) => const ExerciseHomePage(),
              routes: [
                GoRoute(path: 'add', builder: (_, __) => const AddExercisePage()),
              ],
            ),
          ]),
          // Tab 4: 睡眠
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/sleep',
              builder: (_, __) => const SleepHomePage(),
              routes: [
                GoRoute(path: 'add', builder: (_, __) => const AddSleepPage()),
              ],
            ),
          ]),
          // Tab 5: 报告
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/reports',
              builder: (_, __) => const ReportDashboardPage(),
              routes: [
                GoRoute(path: 'detail', builder: (_, __) => const ReportDetailPage()),
              ],
            ),
          ]),
        ],
      ),
    ],
  );
});
```

## 10. 错误处理体系

```dart
// core/errors/failures.dart
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  final int statusCode;
  const ServerFailure(this.statusCode, super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class ValidationFailure extends Failure {
  final Map<String, String> fieldErrors;
  const ValidationFailure(super.message, {this.fieldErrors = const {}});
}
```

## 11. 推荐依赖总结

| 用途 | 依赖包 |
|---|---|
| 状态管理 | flutter_riverpod + riverpod_annotation |
| 网络请求 | dio |
| 路由 | go_router |
| 本地存储 | hive_flutter 或 sqflite |
| 不可变模型 | freezed + json_serializable |
| 图表 | fl_chart |
| 日期处理 | intl |
| 网络检测 | connectivity_plus |

## 12. 关键设计决策说明

1. **Feature-first 而非 Layer-first**：每个功能模块自包含四层，便于团队按功能并行开发，也便于后续功能裁剪。

2. **AsyncNotifier 而非 StateNotifier**：采用 Riverpod 2.x 推荐的 AsyncNotifier，原生支持 loading/error/data 三态，简化 UI 层的状态处理。

3. **Repository 模式双数据源**：接口在 domain 层定义、实现在 data 层，本地和远程数据源解耦，支持离线场景和测试 mock。

4. **推荐使用 freezed**：为所有 Entity 和 Model 生成不可变类、copyWith、JSON 序列化，减少样板代码和潜在 bug。

5. **统一错误处理**：Dio 层捕获网络异常并转化为 typed failure，UI 层通过 AsyncValue 统一处理 loading/error 状态。
