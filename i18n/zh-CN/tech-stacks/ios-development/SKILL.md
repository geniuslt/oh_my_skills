---
name: oms-ios-development
description: Apple 平台（iOS/macOS/visionOS）Swift 和 SwiftUI 开发专家级指导。涵盖 SwiftUI 声明式 UI、MVVM 架构设计、TCA（The Composable Architecture）模块化架构、Combine 响应式数据流、async/await 结构化并发、URLSession 网络层封装、Swift Package Manager 依赖管理、XCTest 单元测试与 UI 测试、Core Data/SwiftData 持久化、Keychain 安全存储、App Store 审核合规。当用户编写 SwiftUI 视图、设计 ViewModel 架构、使用 TCA 构建模块、处理 Combine 数据流、封装网络请求、编写测试用例、配置 CI/CD、或准备 App Store 提审时激活。即使用户未明确提及 iOS，只要涉及 SwiftUI、@Observable、@StateObject、ObservableObject、TCA、Reducer、Store、Combine、Publisher、async/await、Actor、URLSession、XCTest、SwiftData、Core Data、Keychain、Info.plist、Xcode、SPM 等关键词也应激活。
globs: ["*.xcodeproj/**", "*.xcworkspace/**", "Package.swift", "**/*.swift", "*.xctestplan", "**/*.xcstrings", "*.entitlements", "*.xcconfig"]
---

# Skill: ios-development

指导 AI Assistant 在 Apple 平台项目中生成高质量、架构清晰、类型安全的 Swift 代码。

## 适用场景

当对话涉及以下任何主题时，自动应用本规范：
- SwiftUI 声明式 UI 设计与组合
- MVVM 架构设计与 ViewModel 模式
- TCA（The Composable Architecture）模块化架构
- Combine 响应式数据流与 async/await 并发
- URLSession 网络层与 API Client 封装
- Swift Package Manager 依赖管理
- XCTest 单元测试与 UI 测试
- Core Data / SwiftData 持久化方案
- App Store 审核合规与隐私清单

---

## 技术栈与约束

- **框架版本**: Swift 5.10+ / iOS 16+ / SwiftUI 优先
- **核心原则**:

### 1. View 层轻量化
SwiftUI View 的 `body` 只负责声明 UI 结构和绑定状态。所有业务逻辑、网络请求、数据处理必须抽离到 ViewModel（`@Observable` / `ObservableObject`）。好处：View 保持可预览（Preview），逻辑可独立测试。

### 2. 结构化并发优先
优先使用 `async/await` 而非 Combine 的 Publisher 链（Swift 5.5+）。Combine 保留用于响应式流场景（如搜索框防抖、WebSocket）。UI 更新必须在 `@MainActor` 上执行。

### 3. 协议驱动设计
所有外部依赖（网络、存储、传感器）通过 Protocol 抽象，ViewModel 依赖 Protocol 而非具体实现。这是 Swift 测试的基石——Protocol 让 Mock 注入成为可能。

### 4. 安全第一
敏感信息（Token、密钥）存储在 Keychain，禁止使用 UserDefaults。不在源码或 Info.plist 中硬编码任何凭据。使用 xcconfig 管理不同环境的配置。

### 5. SPM 优先
依赖管理优先使用 Swift Package Manager。避免引入重量级第三方库，Apple 原生 API 能满足的场景不引入外部依赖。

---

## 进阶主题速查

以下主题的详细指南请参阅 `references/` 目录。在遇到相关需求时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| SwiftUI 与 TCA 架构 | `references/swiftui-tca.md` | 涉及 TCA Reducer/Store、模块化架构 |
| Combine 数据流 | `references/combine.md` | 涉及 Publisher、响应式流、防抖搜索 |
| App Store 审核 | `references/appstore-review.md` | 涉及提审准备、隐私清单、合规检查 |
| 网络层与安全 | `references/networking.md` | 涉及 API Client、Token 管理、证书固定 |
| 测试策略 | `references/testing.md` | 涉及 XCTest、Mock 注入、UI 测试 |

---

## 执行步骤

### Step 1: 需求分析与架构选型
- 明确功能在 Feature-first 目录中的位置（`Features/{Name}/`）
- 选择架构（MVVM 适合中小项目，TCA 适合复杂模块化项目）
- 判断最低支持版本（决定可用 API：`@Observable` 需 iOS 17+）

### Step 2: 数据层设计
- 定义 Model（`Codable` struct）
- 封装 Service Protocol 和实现（网络/存储）
- ViewModel 通过初始化注入 Service Protocol

### Step 3: 代码生成
- ViewModel 标记 `@MainActor`，`@Published` 属性用 `private(set)` 限制外部修改
- View 使用 `@StateObject` 创建、`@ObservedObject` 接收注入
- 超过 50 行的 View 拆分子 View
- 列表使用 `List` / `LazyVStack`，不用 `VStack + ForEach` 渲染长列表

### Step 4: 测试与审核
- ViewModel 单元测试覆盖核心流程
- 使用 Protocol Mock 注入依赖
- 提审前检查 App Store 审核清单（见 `references/appstore-review.md`）

---

## Few-Shot 范例

### 正向范例 (Do)
```swift
// 逻辑层：ViewModel 隔离业务逻辑，Protocol 依赖注入，可独立测试
@MainActor
final class UserProfileViewModel: ObservableObject {
    @Published private(set) var user: User?
    @Published private(set) var isLoading = false
    @Published var error: AppError?

    private let userService: UserServiceProtocol

    init(userService: UserServiceProtocol = UserService()) {
        self.userService = userService
    }

    func loadProfile() async {
        isLoading = true
        defer { isLoading = false }

        do {
            user = try await userService.fetchProfile()
        } catch {
            self.error = AppError(error)
        }
    }
}

// 表现层：View 只绑定状态，不含业务逻辑
struct UserProfileView: View {
    @StateObject private var viewModel = UserProfileViewModel()

    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView()
            } else if let user = viewModel.user {
                VStack(alignment: .leading, spacing: 12) {
                    Text(user.name).font(.title)
                    Text(user.email).foregroundStyle(.secondary)
                }
            }
        }
        .task { await viewModel.loadProfile() }
        .alert(item: $viewModel.error) { error in
            Alert(title: Text(error.localizedDescription))
        }
    }
}
```

### 反向范例 (Don't)
```swift
// View 中直接发起网络请求、解析 JSON、管理状态 — 全部耦合
struct BadUserView: View {
    @State var userName: String = ""
    @State var isLoading = false

    var body: some View {
        VStack {
            Text(userName)
        }
        .onAppear {
            isLoading = true
            // 错误 1：View 中直接网络请求
            URLSession.shared.dataTask(with: URL(string: "https://api.example.com/user")!) { data, _, _ in
                // 错误 2：非主线程更新 UI
                if let data = data {
                    let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
                    userName = json["name"] as! String // 错误 3：强制解包
                }
                isLoading = false
            }.resume()
        }
    }
}
```

---

## 参考资料

- [SwiftUI 官方文档](https://developer.apple.com/documentation/swiftui)
- [Swift 编程语言](https://docs.swift.org/swift-book/)
- [TCA 官方仓库](https://github.com/pointfreeco/swift-composable-architecture)
- [App Store 审核指南](https://developer.apple.com/app-store/review/guidelines/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
