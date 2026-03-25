# Combine 数据流指南

## 目录
1. [核心概念](#核心概念)
2. [常用 Publisher](#常用-publisher)
3. [常用 Operator](#常用-operator)
4. [实战模式](#实战模式)
5. [async/await 互操作](#asyncawait-互操作)
6. [常见陷阱](#常见陷阱)

---

## 核心概念

Combine 是 Apple 的响应式编程框架。核心三要素：

| 概念 | 角色 | 类比 |
|------|------|------|
| Publisher | 数据生产者 | 水龙头 |
| Operator | 数据变换 | 水管滤网 |
| Subscriber | 数据消费者 | 水杯 |

### 何时用 Combine vs async/await

| 场景 | 推荐方案 |
|------|----------|
| 一次性异步操作（网络请求） | `async/await` |
| 持续数据流（WebSocket、传感器） | Combine |
| UI 事件防抖（搜索框） | Combine |
| 多个数据源组合 | Combine `combineLatest` / `merge` |
| 简单的顺序异步调用 | `async/await` |

---

## 常用 Publisher

```swift
import Combine

// 1. Just — 发出单个值然后完成
let just = Just(42)

// 2. Future — 封装异步操作为单次 Publisher
let future = Future<User, Error> { promise in
    Task {
        do {
            let user = try await fetchUser()
            promise(.success(user))
        } catch {
            promise(.failure(error))
        }
    }
}

// 3. PassthroughSubject — 手动发送值（事件总线）
let eventBus = PassthroughSubject<AppEvent, Never>()
eventBus.send(.userLoggedIn)

// 4. CurrentValueSubject — 带初始值的 Subject
let counter = CurrentValueSubject<Int, Never>(0)
counter.value // 0
counter.send(1)
counter.value // 1

// 5. @Published — ObservableObject 属性自动生成 Publisher
class ViewModel: ObservableObject {
    @Published var searchText = ""
    // $searchText 是一个 Published<String>.Publisher
}

// 6. Timer Publisher
let timer = Timer.publish(every: 1.0, on: .main, in: .common)
    .autoconnect()
```

---

## 常用 Operator

```swift
// map — 值变换
$searchText
    .map { $0.trimmingCharacters(in: .whitespaces) }

// filter — 过滤
$searchText
    .filter { $0.count >= 2 }

// debounce — 防抖（等待用户停止输入）
$searchText
    .debounce(for: .milliseconds(300), scheduler: RunLoop.main)

// removeDuplicates — 去重（相邻相同值只发一次）
$searchText
    .removeDuplicates()

// flatMap — 将值映射为新 Publisher 并展平
$searchText
    .flatMap { query in
        searchAPI(query: query)
    }

// combineLatest — 组合多个 Publisher 的最新值
Publishers.CombineLatest($username, $password)
    .map { username, password in
        !username.isEmpty && password.count >= 8
    }

// merge — 合并多个同类 Publisher
Publishers.Merge(localResults, remoteResults)

// switchToLatest — 切换到最新的内部 Publisher（取消旧的）
$searchText
    .map { query in searchAPI(query: query) }
    .switchToLatest()

// catch — 错误处理
publisher
    .catch { error in Just(fallbackValue) }

// retry — 重试
publisher
    .retry(3)
```

---

## 实战模式

### 搜索防抖

```swift
@MainActor
final class SearchViewModel: ObservableObject {
    @Published var query = ""
    @Published private(set) var results: [SearchResult] = []
    @Published private(set) var isSearching = false

    private var cancellables = Set<AnyCancellable>()
    private let searchService: SearchServiceProtocol

    init(searchService: SearchServiceProtocol = SearchService()) {
        self.searchService = searchService
        setupSearch()
    }

    private func setupSearch() {
        $query
            .debounce(for: .milliseconds(300), scheduler: RunLoop.main)
            .removeDuplicates()
            .filter { $0.count >= 2 }
            .handleEvents(receiveOutput: { [weak self] _ in
                self?.isSearching = true
            })
            .flatMap { [searchService] query in
                Future<[SearchResult], Never> { promise in
                    Task {
                        let results = (try? await searchService.search(query)) ?? []
                        promise(.success(results))
                    }
                }
            }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] results in
                self?.results = results
                self?.isSearching = false
            }
            .store(in: &cancellables)
    }
}
```

### 表单验证

```swift
@MainActor
final class SignUpViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published private(set) var isFormValid = false
    @Published private(set) var emailError: String?
    @Published private(set) var passwordError: String?

    private var cancellables = Set<AnyCancellable>()

    init() {
        // Email 验证
        $email
            .debounce(for: .milliseconds(500), scheduler: RunLoop.main)
            .map { email -> String? in
                let regex = /^[\w.+-]+@[\w-]+\.[\w.]+$/
                return email.isEmpty ? nil : (email.wholeMatch(of: regex) != nil ? nil : "Invalid email")
            }
            .assign(to: &$emailError)

        // 密码匹配验证
        Publishers.CombineLatest($password, $confirmPassword)
            .map { password, confirm -> String? in
                guard !password.isEmpty else { return nil }
                return password == confirm ? nil : "Passwords don't match"
            }
            .assign(to: &$passwordError)

        // 表单整体有效性
        Publishers.CombineLatest3($email, $password, $confirmPassword)
            .map { email, password, confirm in
                !email.isEmpty && password.count >= 8 && password == confirm
            }
            .assign(to: &$isFormValid)
    }
}
```

---

## async/await 互操作

```swift
// Combine → async/await
let value = try await publisher.values.first(where: { _ in true })

// async/await → Combine
func fetchUserPublisher() -> AnyPublisher<User, Error> {
    Future { promise in
        Task {
            do {
                let user = try await fetchUser()
                promise(.success(user))
            } catch {
                promise(.failure(error))
            }
        }
    }
    .eraseToAnyPublisher()
}

// AsyncSequence → Combine（iOS 15+）
let stream = AsyncStream<Int> { continuation in
    continuation.yield(1)
    continuation.yield(2)
    continuation.finish()
}
```

---

## 常见陷阱

| 陷阱 | 后果 | 正确做法 |
|------|------|----------|
| 忘记 `.store(in: &cancellables)` | 订阅立即释放，回调不执行 | 所有 `sink` 都存入 `cancellables` |
| 闭包中 `self` 强引用 | 内存泄漏 | 使用 `[weak self]` |
| 非主线程更新 UI | 运行时警告或崩溃 | 链末尾加 `.receive(on: DispatchQueue.main)` |
| `flatMap` 不取消旧请求 | 响应顺序错乱 | 用 `map + switchToLatest` 替代 |
| 在 `sink` 的 `receiveValue` 中 throw | 编译错误（闭包不支持 throw） | 在上游用 `tryMap` / `catch` 处理 |
| 过度使用 Combine | 简单操作变复杂 | 一次性请求用 `async/await` |
