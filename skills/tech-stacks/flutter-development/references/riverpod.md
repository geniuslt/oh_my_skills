# Riverpod 状态管理指南

## 目录
1. [核心概念](#核心概念)
2. [Provider 类型选择](#provider-类型选择)
3. [代码生成模式](#代码生成模式)
4. [常用模式](#常用模式)
5. [测试策略](#测试策略)
6. [常见陷阱](#常见陷阱)

---

## 核心概念

Riverpod 是 Flutter 推荐的状态管理方案之一，相比 Provider 包，它解决了以下问题：
- 编译期安全 — 不存在运行时 `ProviderNotFoundException`
- 不依赖 BuildContext — 在任何地方都能读取状态
- 支持覆写 — 测试时轻松注入 Mock
- 自动释放 — 无监听者时自动回收资源

### 何时选择 Riverpod

| 场景 | 推荐方案 |
|------|----------|
| 新项目、小团队 | Riverpod（灵活、学习曲线平缓） |
| 大团队、严格规范 | Bloc（强制事件/状态分离） |
| 简单局部状态 | StatefulWidget 或 ValueNotifier |
| 全局配置/主题 | Riverpod Provider |

---

## Provider 类型选择

使用 `riverpod_generator` 代码生成时，系统会根据返回类型自动推断 Provider 类型：

```dart
// 同步只读值 → 自动生成 Provider
@riverpod
String greeting(GreetingRef ref) => 'Hello';

// 异步只读值 → 自动生成 FutureProvider
@riverpod
Future<User> currentUser(CurrentUserRef ref) async {
  return await ref.read(authRepositoryProvider).getCurrentUser();
}

// 可变状态 → 自动生成 NotifierProvider
@riverpod
class Counter extends _$Counter {
  @override
  int build() => 0;

  void increment() => state++;
}

// 异步可变状态 → 自动生成 AsyncNotifierProvider
@riverpod
class TodoList extends _$TodoList {
  @override
  FutureOr<List<Todo>> build() async {
    return await ref.read(todoRepositoryProvider).fetchAll();
  }

  Future<void> add(String title) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(todoRepositoryProvider).create(title);
      return await ref.read(todoRepositoryProvider).fetchAll();
    });
  }
}
```

### 黄金法则

```
ref.watch() → 在 build() 中监听状态变化，自动重建
ref.read()  → 在事件回调中一次性读取，不监听
ref.listen() → 在 build() 中监听并执行副作用（如弹 SnackBar）
```

---

## 代码生成模式

### 项目配置

```yaml
# pubspec.yaml
dependencies:
  flutter_riverpod: ^2.5.0
  riverpod_annotation: ^2.3.0

dev_dependencies:
  riverpod_generator: ^2.4.0
  build_runner: ^2.4.0
```

```bash
# 运行代码生成
dart run build_runner build --delete-conflicting-outputs

# 监听文件变化自动生成
dart run build_runner watch --delete-conflicting-outputs
```

### Family Provider（参数化）

```dart
@riverpod
Future<Todo> todoById(TodoByIdRef ref, int id) async {
  return await ref.read(todoRepositoryProvider).getById(id);
}

// 使用时传参
final todo = ref.watch(todoByIdProvider(42));
```

---

## 常用模式

### Repository 注入

```dart
// 定义 Repository Provider
@riverpod
TodoRepository todoRepository(TodoRepositoryRef ref) {
  final dio = ref.read(dioProvider);
  return TodoRepositoryImpl(dio);
}

// Notifier 中通过 ref 获取依赖
@riverpod
class TodoList extends _$TodoList {
  @override
  FutureOr<List<Todo>> build() async {
    return await ref.read(todoRepositoryProvider).fetchAll();
  }
}
```

### 状态组合

```dart
@riverpod
Future<DashboardData> dashboard(DashboardRef ref) async {
  // 组合多个 Provider 的数据
  final user = await ref.watch(currentUserProvider.future);
  final todos = await ref.watch(todoListProvider.future);
  final stats = await ref.watch(statsProvider.future);

  return DashboardData(user: user, todos: todos, stats: stats);
}
```

### ref.onDispose 资源清理

```dart
@riverpod
Stream<int> countdown(CountdownRef ref) {
  final controller = StreamController<int>();

  final timer = Timer.periodic(const Duration(seconds: 1), (t) {
    controller.add(10 - t.tick);
    if (t.tick >= 10) {
      t.cancel();
      controller.close();
    }
  });

  // Provider 被回收时清理资源
  ref.onDispose(() {
    timer.cancel();
    controller.close();
  });

  return controller.stream;
}
```

---

## 测试策略

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// 单元测试 Notifier
void main() {
  test('TodoList add should update state', () async {
    final container = ProviderContainer(
      overrides: [
        // Mock Repository
        todoRepositoryProvider.overrideWithValue(MockTodoRepository()),
      ],
    );
    addTearDown(container.dispose);

    // 等待初始加载
    await container.read(todoListProvider.future);

    // 执行操作
    await container.read(todoListProvider.notifier).add('New Todo');

    // 验证状态
    final todos = await container.read(todoListProvider.future);
    expect(todos, isNotEmpty);
    expect(todos.last.title, 'New Todo');
  });
}

// Widget 测试中覆写 Provider
testWidgets('TodoListScreen shows todos', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todoListProvider.overrideWith(() => MockTodoListNotifier()),
      ],
      child: const MaterialApp(home: TodoListScreen()),
    ),
  );

  expect(find.text('Buy milk'), findsOneWidget);
});
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 在 `build()` 中用 `ref.read()` | 状态变化时 Widget 不更新 | 用 `ref.watch()` 监听 |
| 在事件回调中用 `ref.watch()` | 不必要的重建和潜在内存泄漏 | 用 `ref.read()` 一次性读取 |
| 忘记 `ref.onDispose()` | Stream、Timer 等资源泄漏 | 创建资源时同步注册清理 |
| Notifier 中直接修改 state 的属性 | 状态变化不触发重建 | 替换整个 state 对象 |
| 手写 Provider 而非代码生成 | 类型不安全、样板代码多 | 使用 `@riverpod` 注解 + `build_runner` |
