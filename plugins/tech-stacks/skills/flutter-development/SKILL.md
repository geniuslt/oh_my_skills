---
name: oms-flutter-development
description: Expert-level guidance for Flutter and Dart cross-platform mobile development. Covers Widget composition and layout, state management architecture (Riverpod/Bloc), Feature-first modular directory structure, Dio network layer abstraction, go_router routing and navigation, Material 3 theming, Widget testing and integration testing, Platform Channel native communication, performance optimization (const constructors, RepaintBoundary, lazy-loaded lists). Activates when users write Flutter Widgets, refactor state management, wrap network requests, configure routing and navigation, write test cases, call native platform APIs, or optimize rendering performance. Even if the user does not explicitly mention Flutter, activate when keywords such as Riverpod, Bloc, Cubit, go_router, Dio, MethodChannel, EventChannel, Widget testing, pubspec.yaml, BuildContext, StatelessWidget, StatefulWidget, ConsumerWidget, AsyncNotifier are involved.
globs: ["pubspec.yaml", "lib/**/*.dart", "test/**/*.dart", "android/app/build.gradle", "ios/Podfile", "analysis_options.yaml", "l10n.yaml", "*.arb"]
---

# Skill: flutter-development

Guide the AI Assistant to generate high-quality, well-architected, testable Dart code in Flutter projects.

## Applicable Scenarios

Automatically apply this specification when the conversation involves any of the following topics:
- Widget composition, layout optimization, and custom painting
- State management architecture design (Riverpod / Bloc / Cubit)
- Feature-first modular project structure
- Dio network layer and interceptor abstraction
- go_router routing, navigation, and guards
- Material 3 theming and responsive UI
- Widget testing, unit testing, and integration testing
- Platform Channel native platform communication
- Performance optimization (const, RepaintBoundary, lazy-loaded lists)

---

## Tech Stack & Constraints

- **Framework Version**: Flutter 3.24+ / Dart 3+ / Material 3
- **Core Principles**:

### 1. Separate State from UI
Business logic and state mutations must reside in Notifier/Bloc; the Widget layer is only responsible for binding state and dispatching events. The benefit is that logic can be unit tested independently, and the Widget layer stays clean. Performing side effects (network requests, writing to storage, etc.) in the `build()` method is prohibited.

### 2. Prefer const Constructors
All stateless child Widgets must use `const` constructors to reduce unnecessary rebuilds. The Flutter framework skips const Widgets during Element tree diffing — this is the lowest-cost performance optimization.

### 3. Strong Typing First
Using `dynamic` as a data transfer type is prohibited. API responses must define DTO classes and use `json_serializable` or `freezed` for serialization code generation.

### 4. Feature-first Directory Structure
Organize code by feature modules (`features/auth/`, `features/home/`), with each module further divided by layers: `data/`, `domain/`, `presentation/`. Shared code goes in `core/` and `shared/`.

### 5. Resource Disposal
`TextEditingController`, `ScrollController`, `AnimationController`, etc. must be disposed in `dispose()`. Use Riverpod's `ref.onDispose()` to manage Provider resource cleanup.

---

## Advanced Topics Quick Reference

For detailed guides on the following topics, refer to the `references/` directory. When encountering related requirements, read the corresponding file for the complete specification.

| Topic | Reference File | When to Read |
|-------|---------------|--------------|
| Riverpod State Management | `references/riverpod.md` | Involving state management architecture, Provider design, AsyncNotifier |
| Bloc State Management | `references/bloc.md` | Involving Bloc/Cubit architecture, event-driven state management |
| Widget Testing | `references/widget-testing.md` | Involving test writing, Mock injection, Golden testing |
| Platform Channel | `references/platform-channel.md` | Involving native platform communication, MethodChannel, EventChannel |
| Performance Optimization | `references/performance.md` | Involving rendering optimization, memory profiling, list performance |

---

## Execution Steps

### Step 1: Requirements Analysis & Architecture Selection
- Clarify the feature's location in the Feature-first directory
- Choose a state management solution (Riverpod recommended for new projects, Bloc suited for large team collaboration)
- Determine whether Platform Channel is needed (calling native APIs like camera, Bluetooth)

### Step 2: Data Layer Design
- Define DTO model classes (using `freezed` or `json_serializable`)
- Abstract Repository interfaces (`domain/`) and implementations (`data/`)
- Handle Token, errors, and logging uniformly through Dio interceptors

### Step 3: Code Generation
- Write business logic in Notifier/Bloc, exposing immutable state
- Bind state in the Widget layer using `ref.watch()` or `BlocBuilder`
- Extract reusable child Widgets to `shared/widgets/`
- Route all strings through internationalization (`AppLocalizations`)

### Step 4: Testing & Verification
- Unit test Notifier/Bloc covering core business logic
- Widget tests use `ProviderScope.overrides` or `MockBloc` for dependency injection
- Run `flutter analyze` ensuring 0 errors, `flutter test --coverage`

---

## Few-Shot Examples

### Positive Example (Do)
```dart
// Logic layer: Riverpod AsyncNotifier, pure business logic, independently testable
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

// Presentation layer: Widget only binds state and dispatches events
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

### Negative Example (Don't)
```dart
// State, network requests, and UI all coupled in a single StatefulWidget
class BadTodoPage extends StatefulWidget {
  @override
  State<BadTodoPage> createState() => _BadTodoPageState();
}

class _BadTodoPageState extends State<BadTodoPage> {
  List<dynamic> todos = []; // dynamic type — loses type safety

  @override
  Widget build(BuildContext context) {
    // Network request in build() — triggers on every rebuild
    Dio().get('/api/todos').then((res) {
      setState(() => todos = res.data); // async setState may be called after dispose
    });

    // Rendering a long list with Column — no lazy loading, memory blowup
    return Column(children: todos.map((t) => Text(t['title'])).toList());
  }
  // Missing dispose(), no resources released
}
```

---

## References

- [Flutter Official Documentation](https://docs.flutter.dev/)
- [Riverpod Official Documentation](https://riverpod.dev/)
- [Bloc Official Documentation](https://bloclibrary.dev/)
- [Dart Coding Conventions](https://dart.dev/effective-dart)
- [Flutter Performance Best Practices](https://docs.flutter.dev/perf/best-practices)
