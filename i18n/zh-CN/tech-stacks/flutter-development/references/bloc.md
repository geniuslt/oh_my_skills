# Bloc 状态管理指南

## 目录
1. [核心概念](#核心概念)
2. [Bloc vs Cubit 选择](#bloc-vs-cubit-选择)
3. [标准模式](#标准模式)
4. [测试策略](#测试策略)
5. [常见陷阱](#常见陷阱)

---

## 核心概念

Bloc（Business Logic Component）是一种事件驱动的状态管理模式，强制将 UI 事件、业务逻辑、状态输出三者分离。适合大团队协作，因为事件/状态的定义让代码行为可预测、可追溯。

### 核心优势
- 每个状态变更都有明确的事件触发，易于调试和日志追踪
- 状态不可变（`Equatable`），变更可预测
- 内置 `bloc_test` 包，测试体验优秀
- `BlocObserver` 全局监控所有 Bloc 的状态转换

---

## Bloc vs Cubit 选择

| 维度 | Cubit | Bloc |
|------|-------|------|
| 复杂度 | 简单（直接方法调用） | 较高（事件 → 处理器） |
| 可追溯性 | 低（只知道方法被调用） | 高（事件对象完整记录触发源） |
| 适用场景 | 简单状态切换（开关、计数） | 复杂业务流（表单提交、多步骤流程） |
| 测试 | 直接调用方法验证状态 | 验证事件 → 状态的映射关系 |

---

## 标准模式

### 状态定义（使用 freezed）

```dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;
  const factory AuthState.loading() = _Loading;
  const factory AuthState.authenticated(User user) = _Authenticated;
  const factory AuthState.error(String message) = _Error;
}
```

### 事件定义

```dart
@freezed
class AuthEvent with _$AuthEvent {
  const factory AuthEvent.signInRequested({
    required String email,
    required String password,
  }) = _SignInRequested;
  const factory AuthEvent.signOutRequested() = _SignOutRequested;
  const factory AuthEvent.checkAuthStatus() = _CheckAuthStatus;
}
```

### Bloc 实现

```dart
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepository;

  AuthBloc({required AuthRepository authRepository})
      : _authRepository = authRepository,
        super(const AuthState.initial()) {
    on<_SignInRequested>(_onSignIn);
    on<_SignOutRequested>(_onSignOut);
    on<_CheckAuthStatus>(_onCheckStatus);
  }

  Future<void> _onSignIn(
    _SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthState.loading());
    try {
      final user = await _authRepository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(AuthState.authenticated(user));
    } catch (e) {
      emit(AuthState.error(e.toString()));
    }
  }

  Future<void> _onSignOut(
    _SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authRepository.signOut();
    emit(const AuthState.initial());
  }

  Future<void> _onCheckStatus(
    _CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) async {
    final user = await _authRepository.getCurrentUser();
    if (user != null) {
      emit(AuthState.authenticated(user));
    } else {
      emit(const AuthState.initial());
    }
  }
}
```

### Cubit 实现（简单场景）

```dart
class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  void setLight() => emit(ThemeMode.light);
  void setDark() => emit(ThemeMode.dark);
  void setSystem() => emit(ThemeMode.system);
}
```

### Widget 中使用

```dart
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      // listener：执行副作用（导航、弹窗）
      listener: (context, state) {
        state.whenOrNull(
          authenticated: (_) => context.go('/home'),
          error: (msg) => ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(msg))),
        );
      },
      // builder：构建 UI
      builder: (context, state) {
        final isLoading = state is _Loading;
        return ElevatedButton(
          onPressed: isLoading
              ? null
              : () => context.read<AuthBloc>().add(
                    AuthEvent.signInRequested(
                      email: _emailCtrl.text,
                      password: _passCtrl.text,
                    ),
                  ),
          child: isLoading
              ? const CircularProgressIndicator()
              : const Text('Sign In'),
        );
      },
    );
  }
}
```

---

## 测试策略

```dart
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepo;

  setUp(() {
    mockRepo = MockAuthRepository();
  });

  blocTest<AuthBloc, AuthState>(
    'emits [loading, authenticated] when signIn succeeds',
    build: () {
      when(() => mockRepo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenAnswer((_) async => testUser);
      return AuthBloc(authRepository: mockRepo);
    },
    act: (bloc) => bloc.add(const AuthEvent.signInRequested(
      email: 'test@test.com',
      password: 'password',
    )),
    expect: () => [
      const AuthState.loading(),
      AuthState.authenticated(testUser),
    ],
  );

  blocTest<AuthBloc, AuthState>(
    'emits [loading, error] when signIn fails',
    build: () {
      when(() => mockRepo.signIn(
            email: any(named: 'email'),
            password: any(named: 'password'),
          )).thenThrow(Exception('Invalid credentials'));
      return AuthBloc(authRepository: mockRepo);
    },
    act: (bloc) => bloc.add(const AuthEvent.signInRequested(
      email: 'test@test.com',
      password: 'wrong',
    )),
    expect: () => [
      const AuthState.loading(),
      isA<AuthState>(),
    ],
  );
}
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 在 `on<Event>` 中多次 emit 相同状态 | 状态不触发重建（Equatable 判定相等） | 确保每次 emit 的状态对象不同 |
| Bloc 中直接操作 UI（Navigator、SnackBar） | 违反分层原则 | 用 `BlocListener` 在 Widget 层处理副作用 |
| 忘记关闭 Bloc（`close()`） | Stream 泄漏 | 使用 `BlocProvider`（自动管理生命周期） |
| Event 中携带 BuildContext | Bloc 依赖 Widget 层 | Event 只携带纯数据 |
| 用 `BlocBuilder` 处理导航等副作用 | 每次重建都执行 | 用 `BlocListener` 或 `BlocConsumer` |
