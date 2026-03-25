# Widget 测试指南

## 目录
1. [测试金字塔](#测试金字塔)
2. [单元测试](#单元测试)
3. [Widget 测试](#widget-测试)
4. [Mock 依赖注入](#mock-依赖注入)
5. [Golden 测试](#golden-测试)
6. [最佳实践](#最佳实践)

---

## 测试金字塔

| 层级 | 类型 | 速度 | 覆盖目标 |
|------|------|------|----------|
| 底层 | 单元测试 | 极快 | Notifier/Bloc、Repository、工具函数 |
| 中层 | Widget 测试 | 快 | 单个 Widget 的交互行为 |
| 顶层 | 集成测试 | 慢 | 完整用户流程（`integration_test`） |

Flutter 的 Widget 测试运行在模拟环境中（不需要设备），速度接近单元测试，是性价比最高的测试类型。

---

## 单元测试

### Notifier 测试（Riverpod）

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  late ProviderContainer container;
  late MockTodoRepository mockRepo;

  setUp(() {
    mockRepo = MockTodoRepository();
    container = ProviderContainer(
      overrides: [
        todoRepositoryProvider.overrideWithValue(mockRepo),
      ],
    );
  });

  tearDown(() => container.dispose());

  test('addTodo updates the list', () async {
    // Arrange
    when(() => mockRepo.fetchAll()).thenAnswer((_) async => []);
    when(() => mockRepo.create(any())).thenAnswer((_) async {});

    // Act
    await container.read(todoListProvider.future); // 初始加载
    await container.read(todoListProvider.notifier).add('Buy milk');

    // Assert
    final todos = await container.read(todoListProvider.future);
    expect(todos.length, 1);
  });
}
```

### Repository 测试

```dart
test('fetchAll returns parsed todos', () async {
  // Arrange: Mock Dio 响应
  final mockDio = MockDio();
  when(() => mockDio.get('/todos')).thenAnswer(
    (_) async => Response(
      data: [{'id': 1, 'title': 'Test'}],
      statusCode: 200,
      requestOptions: RequestOptions(path: '/todos'),
    ),
  );

  final repo = TodoRepositoryImpl(mockDio);

  // Act
  final todos = await repo.fetchAll();

  // Assert
  expect(todos, hasLength(1));
  expect(todos.first.title, 'Test');
});
```

---

## Widget 测试

### 基础 Widget 测试

```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('TodoTile displays title and toggles completion', (tester) async {
    bool completed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TodoTile(
            todo: Todo(title: 'Buy milk', completed: false),
            onToggle: (value) => completed = value,
          ),
        ),
      ),
    );

    // 验证标题显示
    expect(find.text('Buy milk'), findsOneWidget);

    // 点击复选框
    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    // 验证回调被调用
    expect(completed, isTrue);
  });
}
```

### 异步 Widget 测试

```dart
testWidgets('TodoListScreen shows loading then data', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todoListProvider.overrideWith(() => FakeTodoListNotifier()),
      ],
      child: const MaterialApp(home: TodoListScreen()),
    ),
  );

  // 初始状态：加载中
  expect(find.byType(CircularProgressIndicator), findsOneWidget);

  // 等待异步完成
  await tester.pumpAndSettle();

  // 数据已加载
  expect(find.byType(CircularProgressIndicator), findsNothing);
  expect(find.byType(TodoTile), findsNWidgets(3));
});
```

---

## Mock 依赖注入

### Riverpod 方式

```dart
// 创建 Mock Notifier
class MockTodoListNotifier extends TodoList {
  @override
  FutureOr<List<Todo>> build() {
    return [
      Todo(id: 1, title: 'Mock Todo 1', completed: false),
      Todo(id: 2, title: 'Mock Todo 2', completed: true),
    ];
  }
}

// 在测试中覆写
ProviderScope(
  overrides: [
    todoListProvider.overrideWith(() => MockTodoListNotifier()),
  ],
  child: const MyApp(),
);
```

### Bloc 方式（使用 mocktail）

```dart
class MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

testWidgets('shows login button when unauthenticated', (tester) async {
  final mockBloc = MockAuthBloc();
  when(() => mockBloc.state).thenReturn(const AuthState.initial());

  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider<AuthBloc>.value(
        value: mockBloc,
        child: const LoginScreen(),
      ),
    ),
  );

  expect(find.text('Sign In'), findsOneWidget);
});
```

---

## Golden 测试

Golden 测试对 Widget 进行截图对比，适合验证 UI 不会意外变化。

```dart
testWidgets('TodoTile matches golden', (tester) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: TodoTile(
          todo: Todo(title: 'Golden Test', completed: false),
          onToggle: (_) {},
        ),
      ),
    ),
  );

  // 首次运行生成基准图：flutter test --update-goldens
  await expectLater(
    find.byType(TodoTile),
    matchesGoldenFile('goldens/todo_tile.png'),
  );
});
```

```bash
# 生成/更新基准图
flutter test --update-goldens

# 正常运行对比
flutter test
```

---

## 最佳实践

1. **测试文件命名** — `test/features/{feature}/{layer}/{class}_test.dart`，镜像 `lib/` 目录结构
2. **一个 test 一个断言** — 每个 `testWidgets` 只验证一个行为，失败时易定位
3. **使用 `find.byKey`** — 当 Widget 树复杂时，用 `Key` 精确定位比 `find.byType` 更可靠
4. **`pump` vs `pumpAndSettle`** — `pump()` 只前进一帧，`pumpAndSettle()` 等待所有动画完成。异步加载用 `pumpAndSettle()`
5. **避免测试实现细节** — 测试行为（用户看到什么、点击后发生什么），不要测试内部状态变量
6. **CI 集成** — `flutter test --coverage && genhtml coverage/lcov.info`
