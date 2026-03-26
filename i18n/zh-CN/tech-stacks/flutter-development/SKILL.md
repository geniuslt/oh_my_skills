---
name: oms-flutter-development
description: Flutter 和 Dart 跨平台移动开发专家级指导。涵盖 Widget 组合与布局、状态管理架构（Riverpod/Bloc）、Feature-first 模块化目录结构、Dio 网络层封装、go_router 路由导航、Material 3 主题设计、Widget 测试与集成测试、Platform Channel 原生通信、性能优化（const 构造、RepaintBoundary、列表懒加载）。当用户编写 Flutter Widget、重构状态管理、封装网络请求、配置路由导航、编写测试用例、调用原生平台 API、或优化渲染性能时激活。即使用户未明确提及 Flutter，只要涉及 Riverpod、Bloc、Cubit、go_router、Dio、MethodChannel、EventChannel、Widget 测试、pubspec.yaml、BuildContext、StatelessWidget、StatefulWidget、ConsumerWidget、AsyncNotifier 等关键词也应激活。
globs: ["pubspec.yaml", "lib/**/*.dart", "test/**/*.dart", "android/app/build.gradle", "ios/Podfile", "analysis_options.yaml", "l10n.yaml", "*.arb"]
---

# Skill: flutter-development

指导 AI Assistant 在 Flutter 项目中生成高质量、架构清晰、可测试的 Dart 代码。

## 适用场景

当对话涉及以下任何主题时，自动应用本规范：
- Widget 组合、布局优化与自定义绘制
- 状态管理架构设计（Riverpod / Bloc / Cubit）
- Feature-first 模块化项目结构
- Dio 网络层与拦截器封装
- go_router 路由导航与守卫
- Material 3 主题与响应式 UI
- Widget 测试、单元测试与集成测试
- Platform Channel 原生平台通信
- 性能优化（const、RepaintBoundary、列表懒加载）

---

## 技术栈与约束

- **框架版本**: Flutter 3.24+ / Dart 3+ / Material 3
- **核心原则**:

### 1. 状态与 UI 分离
业务逻辑和状态变更必须放在 Notifier/Bloc 中，Widget 层只负责绑定状态和触发事件。这样做的好处是逻辑可以独立单元测试，且 Widget 层保持简洁。禁止在 `build()` 方法中执行副作用（网络请求、写入存储等）。

### 2. const 构造优先
所有无状态子 Widget 必须使用 `const` 构造函数，减少不必要的重建。Flutter 框架在 Element 树 diff 时会跳过 const Widget，这是最低成本的性能优化。

### 3. 强类型优先
禁止使用 `dynamic` 作为数据传递类型。API 响应必须定义 DTO 类并使用 `json_serializable` 或 `freezed` 生成序列化代码。

### 4. Feature-first 目录结构
按功能模块组织代码（`features/auth/`、`features/home/`），每个模块内再按层级分 `data/`、`domain/`、`presentation/`。共享代码放 `core/` 和 `shared/`。

### 5. 资源释放
`TextEditingController`、`ScrollController`、`AnimationController` 等必须在 `dispose()` 中释放。使用 Riverpod 的 `ref.onDispose()` 管理 Provider 的资源清理。

---

## 进阶主题速查

以下主题的详细指南请参阅 `references/` 目录。在遇到相关需求时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Riverpod 状态管理 | `references/riverpod.md` | 涉及状态管理架构、Provider 设计、AsyncNotifier |
| Bloc 状态管理 | `references/bloc.md` | 涉及 Bloc/Cubit 架构、事件驱动状态管理 |
| Widget 测试 | `references/widget-testing.md` | 涉及测试编写、Mock 注入、Golden 测试 |
| Platform Channel | `references/platform-channel.md` | 涉及原生平台通信、MethodChannel、EventChannel |
| 性能优化 | `references/performance.md` | 涉及渲染优化、内存分析、列表性能 |

---

## 执行步骤

### Step 1: 需求分析与架构选型
- 明确功能在 Feature-first 目录中的位置
- 选择状态管理方案（Riverpod 推荐新项目，Bloc 适合大团队协作）
- 判断是否需要 Platform Channel（调用原生 API 如相机、蓝牙）

### Step 2: 数据层设计
- 定义 DTO 模型类（使用 `freezed` 或 `json_serializable`）
- 封装 Repository 接口（`domain/`）和实现（`data/`）
- 网络请求通过 Dio 拦截器统一处理 Token、错误、日志

### Step 3: 代码生成
- Notifier/Bloc 中编写业务逻辑，暴露不可变状态
- Widget 层使用 `ref.watch()` 或 `BlocBuilder` 绑定状态
- 提取可复用子 Widget 到 `shared/widgets/`
- 所有字符串走国际化（`AppLocalizations`）

### Step 4: 测试验证
- Notifier/Bloc 单元测试覆盖核心业务逻辑
- Widget 测试使用 `ProviderScope.overrides` 或 `MockBloc` 注入依赖
- 运行 `flutter analyze` 确保 0 error、`flutter test --coverage`

---

## Few-Shot 范例

### 正向范例 (Do)
```dart
// 逻辑层：Riverpod AsyncNotifier，纯业务逻辑，可独立测试
@riverpod
class TodoList extends _$TodoList {
  @override
  FutureOr<List<Todo>> build() async {
    return await ref.read(todoRepositoryProvider).fetchAll();
  }

  Future<void> addTodo(String title) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(todoRepositoryProvider).create(title);
      return await ref.read(todoRepositoryProvider).fetchAll();
    });
  }
}

// 表现层：Widget 只负责绑定状态和触发事件
class TodoListScreen extends ConsumerWidget {
  const TodoListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todosAsync = ref.watch(todoListProvider);

    return todosAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('Error: $e')),
      data: (todos) => ListView.builder(
        itemCount: todos.length,
        itemBuilder: (_, index) => TodoTile(todo: todos[index]),
      ),
    );
  }
}
```

### 反向范例 (Don't)
```dart
// 状态、网络请求、UI 全部耦合在一个 StatefulWidget 中
class BadTodoPage extends StatefulWidget {
  @override
  State<BadTodoPage> createState() => _BadTodoPageState();
}

class _BadTodoPageState extends State<BadTodoPage> {
  List<dynamic> todos = []; // dynamic 类型 — 丧失类型安全

  @override
  Widget build(BuildContext context) {
    // build() 中发起网络请求 — 每次重建都会触发
    Dio().get('/api/todos').then((res) {
      setState(() => todos = res.data); // 异步 setState 可能在 dispose 后调用
    });

    // 用 Column 渲染长列表 — 无懒加载，内存暴涨
    return Column(children: todos.map((t) => Text(t['title'])).toList());
  }
  // 缺少 dispose()，未释放任何资源
}
```

---

## 参考资料

- [Flutter 官方文档](https://docs.flutter.dev/)
- [Riverpod 官方文档](https://riverpod.dev/)
- [Bloc 官方文档](https://bloclibrary.dev/)
- [Dart 编码规范](https://dart.dev/effective-dart)
- [Flutter 性能最佳实践](https://docs.flutter.dev/perf/best-practices)
