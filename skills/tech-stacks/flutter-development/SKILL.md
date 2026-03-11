---
name: "oms:flutter-development"
description: 在涉及 Flutter/Dart 跨端开发、UI 还原、状态管理重构或插件调用业务场景时激活。
globs: ["pubspec.yaml", "lib/**/*.dart", "android/app/build.gradle", "ios/Podfile"]
---

# Skill: Flutter Development

Flutter 跨平台开发的最佳实践和编码规范。

---

## 使用方式

```
写 Flutter 遇到布局问题，或者需要写新页面时：
“/skill flutter-development 用 Riverpod 帮我重构一下这个 Widget 的状态管理”
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：Flutter 开发底线规范。

- **框架/库版本**: Flutter 3.24+, Dart 3+, 推荐状态管理 Riverpod。
- **强制要求**:
  1. 必须使用 `const` 构造函数进行 UI 构建优化。
  2. 强类型优先，禁止到处使用 `dynamic`。

---

## 核心关注点项目结构

推荐 Feature-first 模块化结构：

```
lib/
├── app/                          # 应用入口和全局配置
│   ├── app.dart                  # MaterialApp / ProviderScope
│   ├── router.dart               # go_router 路由配置
│   └── theme.dart                # Material 3 主题
│
├── core/                         # 跨功能通用层
│   ├── constants/                # 常量
│   ├── extensions/               # Dart 扩展方法
│   ├── network/                  # Dio 配置、拦截器
│   ├── storage/                  # 本地存储（SharedPreferences/Hive）
│   └── utils/                    # 工具函数
│
├── features/                     # 功能模块
│   ├── auth/
│   │   ├── data/                 # Repository 实现、DTO
│   │   ├── domain/               # Entity、Repository 接口
│   │   └── presentation/         # Screen、Widget、Provider
│   └── home/
│       ├── data/
│       ├── domain/
│       └── presentation/
│
└── shared/                       # 共享 UI 组件
    ├── widgets/
    └── styles/
```

---

## 状态管理：Riverpod 2.x

### 注意事项

- Flutter 的组件树很容易形成“回调地狱”（Callback Hell）和深深的缩进，请善用函数拆分和自定义小组件。
- 请注意跨端兼容性警告（尤其使用了特定的原生平台调用如 `MethodChannel` 时）。

### 核心规范

- 使用 `@riverpod` 代码生成（`riverpod_generator`），不手写 Provider
- 异步操作使用 `AsyncNotifier` / `AsyncNotifierProvider`
- 禁止在 `build()` 方法中执行副作用
- 使用 `ref.watch()` 监听，`ref.read()` 仅在事件回调中使用

### 模式示例

```dart
@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  FutureOr<User?> build() async {
    return await ref.read(authRepositoryProvider).getCurrentUser();
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() =>
      ref.read(authRepositoryProvider).signIn(email, password),
    );
  }
}
```

---

## 网络层：Dio

### 配置规范

```dart
final dio = Dio(BaseOptions(
  baseUrl: Environment.apiBaseUrl,  // 不硬编码
  connectTimeout: const Duration(seconds: 10),
  receiveTimeout: const Duration(seconds: 15),
  headers: {'Content-Type': 'application/json'},
));
```

- 使用拦截器统一处理 Token 刷新、错误日志
- 通过 `Environment` 类管理不同环境的配置
- 错误处理使用 `DioException` 分类处理

---

## 导航：go_router

- 路由定义集中在 `app/router.dart`
- 使用类型安全的路由（`TypedGoRoute`）
- 嵌套路由使用 `ShellRoute` / `StatefulShellRoute`
- 守卫使用 `redirect` 回调

---

## UI 规范

- 使用 **Material 3**（`useMaterial3: true`）
- 主题通过 `ColorScheme.fromSeed()` 生成
- 间距使用 `const EdgeInsets.all(16)` 等常量，不用 magic number
- 列表使用 `ListView.builder` / `SliverList`，不用 `Column + children[]` 渲染长列表
- 图片加载使用 `cached_network_image`

---

## 测试规范

- Widget 测试使用 `ProviderScope.overrides` 注入 mock
- 单元测试：Repository、Notifier 层必须覆盖
- 命名：`test/features/{feature}/{layer}/{class}_test.dart`
- 运行：`flutter test --coverage`

---

## 构建与检查

```bash
# 静态分析（必须 0 error）
flutter analyze

# 测试
flutter test

# iOS 构建检查
flutter build ios --no-codesign

# Android 构建检查
flutter build apk --debug
```

---

## 常见陷阱

- ❌ 不要在 `StatelessWidget` 中使用 `setState`
- ❌ 不要在 `build()` 中创建 Controller（应在 `initState` 或 Provider 中）
- ❌ 不要忘记 `dispose()` TextEditingController / ScrollController
- ❌ 不要用 `print()` 调试，使用 `debugPrint()` 或 `logger`
- ❌ 不要硬编码字符串（国际化用 `AppLocalizations`）

