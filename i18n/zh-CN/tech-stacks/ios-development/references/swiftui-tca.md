# SwiftUI 与 TCA 架构指南

## 目录
1. [TCA 核心概念](#tca-核心概念)
2. [Reducer 模式](#reducer-模式)
3. [模块化与组合](#模块化与组合)
4. [副作用管理](#副作用管理)
5. [导航](#导航)
6. [常见陷阱](#常见陷阱)

---

## TCA 核心概念

The Composable Architecture (TCA) 是 Point-Free 团队开发的架构框架，核心思想是将应用状态管理统一到 **单向数据流** 中：

```
View → Action → Reducer → State → View
                   ↓
                Effect（副作用）
```

### 何时选择 TCA

| 场景 | 推荐方案 |
|------|----------|
| 小型 App / 原型 | MVVM + ObservableObject |
| 中型 App / 团队协作 | MVVM + Protocol DI |
| 大型 App / 复杂状态交互 | TCA |
| 需要时间旅行调试 | TCA |
| 需要高度可测试性 | TCA |

### 核心四要素

```swift
import ComposableArchitecture

@Reducer
struct CounterFeature {
    // 1. State — 描述功能需要的数据
    @ObservableState
    struct State: Equatable {
        var count = 0
        var isTimerRunning = false
    }

    // 2. Action — 描述功能中可能发生的事件
    enum Action {
        case incrementButtonTapped
        case decrementButtonTapped
        case toggleTimerButtonTapped
        case timerTick
    }

    // 辅助：取消 Effect 的标识
    enum CancelID { case timer }

    // 3. Reducer — 处理 Action，更新 State，返回 Effect
    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .incrementButtonTapped:
                state.count += 1
                return .none

            case .decrementButtonTapped:
                state.count -= 1
                return .none

            case .toggleTimerButtonTapped:
                state.isTimerRunning.toggle()
                if state.isTimerRunning {
                    return .run { send in
                        while true {
                            try await Task.sleep(for: .seconds(1))
                            await send(.timerTick)
                        }
                    }
                    .cancellable(id: CancelID.timer)
                } else {
                    return .cancel(id: CancelID.timer)
                }

            case .timerTick:
                state.count += 1
                return .none
            }
        }
    }
}

// 4. View — 使用 Store 绑定
struct CounterView: View {
    let store: StoreOf<CounterFeature>

    var body: some View {
        VStack {
            Text("\(store.count)")
                .font(.largeTitle)

            HStack {
                Button("-") { store.send(.decrementButtonTapped) }
                Button("+") { store.send(.incrementButtonTapped) }
            }

            Button(store.isTimerRunning ? "Stop" : "Start") {
                store.send(.toggleTimerButtonTapped)
            }
        }
    }
}
```

---

## Reducer 模式

### 依赖注入（@Dependency）

TCA 通过 `@Dependency` 宏管理外部依赖，测试时自动替换为 Mock。

```swift
// 定义依赖接口
struct APIClient {
    var fetchUser: @Sendable (Int) async throws -> User
}

extension APIClient: DependencyKey {
    static let liveValue = APIClient(
        fetchUser: { id in
            let (data, _) = try await URLSession.shared.data(
                from: URL(string: "https://api.example.com/users/\(id)")!
            )
            return try JSONDecoder().decode(User.self, from: data)
        }
    )

    static let testValue = APIClient(
        fetchUser: { _ in .mock }
    )
}

extension DependencyValues {
    var apiClient: APIClient {
        get { self[APIClient.self] }
        set { self[APIClient.self] = newValue }
    }
}

// 在 Reducer 中使用
@Reducer
struct UserFeature {
    @ObservableState
    struct State: Equatable {
        var user: User?
        var isLoading = false
    }

    enum Action {
        case loadUser(id: Int)
        case userLoaded(User)
        case loadFailed(String)
    }

    @Dependency(\.apiClient) var apiClient

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case let .loadUser(id):
                state.isLoading = true
                return .run { send in
                    let user = try await apiClient.fetchUser(id)
                    await send(.userLoaded(user))
                } catch: { error, send in
                    await send(.loadFailed(error.localizedDescription))
                }

            case let .userLoaded(user):
                state.isLoading = false
                state.user = user
                return .none

            case let .loadFailed(message):
                state.isLoading = false
                // 处理错误...
                return .none
            }
        }
    }
}
```

---

## 模块化与组合

TCA 的核心优势是 Reducer 可以组合。大功能拆分为多个小 Reducer，各自独立开发和测试。

```swift
@Reducer
struct AppFeature {
    @ObservableState
    struct State: Equatable {
        var tab1 = Tab1Feature.State()
        var tab2 = Tab2Feature.State()
        var selectedTab = Tab.tab1
    }

    enum Action {
        case tab1(Tab1Feature.Action)
        case tab2(Tab2Feature.Action)
        case tabChanged(Tab)
    }

    var body: some ReducerOf<Self> {
        // 组合子 Reducer
        Scope(state: \.tab1, action: \.tab1) {
            Tab1Feature()
        }
        Scope(state: \.tab2, action: \.tab2) {
            Tab2Feature()
        }

        // 父级 Reducer 处理跨模块逻辑
        Reduce { state, action in
            switch action {
            case let .tabChanged(tab):
                state.selectedTab = tab
                return .none
            case .tab1, .tab2:
                return .none
            }
        }
    }
}
```

---

## 副作用管理

```swift
// 发起网络请求
return .run { send in
    let data = try await apiClient.fetchData()
    await send(.dataLoaded(data))
}

// 取消正在进行的 Effect
return .cancel(id: CancelID.search)

// 防抖（搜索场景）
case let .searchQueryChanged(query):
    state.searchQuery = query
    return .run { send in
        try await Task.sleep(for: .milliseconds(300))
        let results = try await apiClient.search(query)
        await send(.searchResultsLoaded(results))
    }
    .cancellable(id: CancelID.search, cancelInFlight: true)

// 合并多个 Effect
return .merge(
    .run { send in await send(.loadUser) },
    .run { send in await send(.loadSettings) }
)
```

---

## 导航

TCA 1.0+ 使用 `@Presents` 管理导航状态。

```swift
@Reducer
struct ParentFeature {
    @ObservableState
    struct State: Equatable {
        @Presents var detail: DetailFeature.State?
    }

    enum Action {
        case detail(PresentationAction<DetailFeature.Action>)
        case showDetailTapped
    }

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .showDetailTapped:
                state.detail = DetailFeature.State(itemId: 42)
                return .none
            case .detail:
                return .none
            }
        }
        .ifLet(\.$detail, action: \.detail) {
            DetailFeature()
        }
    }
}
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 在 View 中直接修改 State | 编译错误（State 只读） | 通过 `store.send(action)` 触发 |
| Effect 中忘记 `await send()` | 状态不更新 | 所有状态变更都通过 Action |
| 不取消不再需要的 Effect | 内存泄漏、过期响应 | 使用 `.cancellable(id:)` + `.cancel(id:)` |
| Reducer 中执行异步操作 | 编译错误 | 异步逻辑放 `.run { }` Effect 中 |
| State 中存储非 Equatable 类型 | 状态比较失败 | 所有 State 属性都实现 Equatable |
