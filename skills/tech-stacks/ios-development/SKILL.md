---
name: ios-development
description: iOS 原生开发最佳实践 — 涵盖 Swift 5.x+、SwiftUI、UIKit、MVVM 架构、Combine/async-await、Swift Package Manager 等。适用于 iOS/iPadOS 原生应用的开发、代码审查和架构设计。
---

# Skill: iOS Development

iOS 原生开发的最佳实践和编码规范。

---

## 项目结构

推荐结合 MVVM + Clean Architecture：

```
MyApp/
├── App/
│   ├── MyAppApp.swift            # @main 入口
│   ├── AppDelegate.swift         # 如需 UIKit 生命周期
│   └── ContentView.swift         # 根视图
│
├── Core/                         # 跨功能基础层
│   ├── Network/                  # URLSession 封装 / API Client
│   ├── Storage/                  # UserDefaults / Keychain / CoreData
│   ├── Extensions/               # Swift 扩展
│   └── Utils/                    # 工具函数
│
├── Features/                     # 功能模块
│   ├── Auth/
│   │   ├── Models/               # 数据模型（Codable）
│   │   ├── Services/             # 网络/数据服务
│   │   ├── ViewModels/           # ObservableObject
│   │   └── Views/                # SwiftUI Views
│   └── Home/
│       ├── Models/
│       ├── Services/
│       ├── ViewModels/
│       └── Views/
│
├── Shared/                       # 共享 UI 组件
│   ├── Components/               # 可复用 View
│   └── Styles/                   # ViewModifier、Color+
│
├── Resources/
│   ├── Assets.xcassets
│   └── Localizable.xcstrings
│
└── Tests/
    ├── UnitTests/
    └── UITests/
```

---

## SwiftUI 规范

### View 设计原则

- 每个 View 保持**小而聚焦**，超过 50 行考虑拆分子 View
- 使用 `@StateObject` 创建 ViewModel，`@ObservedObject` 接收注入
- 用 `@Environment` 和 `@EnvironmentObject` 传递全局依赖
- 列表使用 `List` 或 `LazyVStack`，不用 `VStack + ForEach` 渲染长列表

### ViewModel 模式

```swift
@MainActor
final class AuthViewModel: ObservableObject {
    @Published private(set) var user: User?
    @Published private(set) var isLoading = false
    @Published var error: AppError?

    private let authService: AuthServiceProtocol

    init(authService: AuthServiceProtocol = AuthService()) {
        self.authService = authService
    }

    func signIn(email: String, password: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            user = try await authService.signIn(email: email, password: password)
        } catch {
            self.error = AppError(error)
        }
    }
}
```

---

## 异步编程

- **优先使用 `async/await`**，而非 Combine 的 Publisher（Swift 5.5+）
- 网络请求使用 `URLSession` 的 async API
- 需要响应式流时使用 `AsyncSequence` 或 Combine
- UI 更新确保在 `@MainActor` 上执行

---

## 网络层

```swift
protocol APIClient {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

struct URLSessionAPIClient: APIClient {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let (data, response) = try await session.data(for: endpoint.urlRequest)
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw APIError.invalidResponse
        }
        return try decoder.decode(T.self, from: data)
    }
}
```

- 使用 `Endpoint` 枚举集中管理 API 路径
- 敏感信息存储在 Keychain，不用 UserDefaults
- Base URL 通过 xcconfig / Environment 配置

---

## 依赖管理

- **优先使用 Swift Package Manager (SPM)**
- 常用依赖：
  - 网络：`Alamofire`（复杂场景）或原生 `URLSession`
  - 图片：`Kingfisher` / `SDWebImage`
  - 键值存储：`KeychainAccess`
  - Lint：`SwiftLint`

---

## 测试规范

- 使用 Protocol 实现依赖注入，便于 Mock
- ViewModel 必须有单元测试
- 使用 `XCTest` + `async` 测试异步方法
- 命名：`test_方法名_场景_预期结果`

```swift
func test_signIn_withValidCredentials_returnsUser() async throws {
    let mockService = MockAuthService()
    let viewModel = AuthViewModel(authService: mockService)
    
    await viewModel.signIn(email: "test@test.com", password: "pass")
    
    XCTAssertNotNil(viewModel.user)
    XCTAssertFalse(viewModel.isLoading)
}
```

---

## 构建与检查

```bash
# SwiftLint（必须 0 error）
swiftlint lint

# 构建
xcodebuild build -scheme MyApp -destination 'platform=iOS Simulator,name=iPhone 16'

# 测试
xcodebuild test -scheme MyApp -destination 'platform=iOS Simulator,name=iPhone 16'
```

---

## 常见陷阱

- ❌ 不要在 SwiftUI View body 中执行副作用（用 `.task {}` 或 `.onAppear {}`）
- ❌ 不要强制解包 `!`，使用 `guard let` / `if let`
- ❌ 不要把敏感信息放在 Info.plist 或硬编码在源码中
- ❌ 不要忽略内存管理（`[weak self]` in closures）
- ❌ 不要忽略 Accessibility（添加 `.accessibilityLabel`）
