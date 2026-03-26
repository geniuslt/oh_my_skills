---
name: oms-ios-development
description: Expert-level guidance for Apple platform (iOS/macOS/visionOS) Swift and SwiftUI development. Covers SwiftUI declarative UI, MVVM architecture design, TCA (The Composable Architecture) modular architecture, Combine reactive data flow, async/await structured concurrency, URLSession network layer abstraction, Swift Package Manager dependency management, XCTest unit testing and UI testing, Core Data/SwiftData persistence, Keychain secure storage, App Store review compliance. Activates when users write SwiftUI views, design ViewModel architecture, build modules with TCA, handle Combine data flows, wrap network requests, write test cases, configure CI/CD, or prepare for App Store submission. Even if the user does not explicitly mention iOS, activate when keywords such as SwiftUI, @Observable, @StateObject, ObservableObject, TCA, Reducer, Store, Combine, Publisher, async/await, Actor, URLSession, XCTest, SwiftData, Core Data, Keychain, Info.plist, Xcode, SPM are involved.
globs: ["*.xcodeproj/**", "*.xcworkspace/**", "Package.swift", "**/*.swift", "*.xctestplan", "**/*.xcstrings", "*.entitlements", "*.xcconfig"]
---

# Skill: ios-development

Guide the AI Assistant to generate high-quality, well-architected, type-safe Swift code for Apple platform projects.

## Applicable Scenarios

Automatically apply this specification when the conversation involves any of the following topics:
- SwiftUI declarative UI design and composition
- MVVM architecture design and ViewModel patterns
- TCA (The Composable Architecture) modular architecture
- Combine reactive data flow and async/await concurrency
- URLSession network layer and API Client abstraction
- Swift Package Manager dependency management
- XCTest unit testing and UI testing
- Core Data / SwiftData persistence solutions
- App Store review compliance and privacy manifests

---

## Tech Stack & Constraints

- **Framework Version**: Swift 5.10+ / iOS 16+ / SwiftUI first
- **Core Principles**:

### 1. Lightweight View Layer
The SwiftUI View's `body` is only responsible for declaring UI structure and binding state. All business logic, network requests, and data processing must be extracted to a ViewModel (`@Observable` / `ObservableObject`). Benefit: Views remain previewable (Preview), and logic can be tested independently.

### 2. Structured Concurrency First
Prefer `async/await` over Combine's Publisher chains (Swift 5.5+). Reserve Combine for reactive stream scenarios (e.g., search debounce, WebSocket). UI updates must execute on `@MainActor`.

### 3. Protocol-Driven Design
All external dependencies (networking, storage, sensors) are abstracted through Protocols; ViewModels depend on Protocols rather than concrete implementations. This is the cornerstone of Swift testing — Protocols make Mock injection possible.

### 4. Security First
Sensitive information (Tokens, keys) must be stored in Keychain; using UserDefaults is prohibited. Never hardcode any credentials in source code or Info.plist. Use xcconfig to manage environment-specific configurations.

### 5. SPM First
Prefer Swift Package Manager for dependency management. Avoid introducing heavyweight third-party libraries; do not introduce external dependencies when Apple native APIs can fulfill the requirement.

---

## Advanced Topics Quick Reference

For detailed guides on the following topics, refer to the `references/` directory. When encountering related requirements, read the corresponding file for the complete specification.

| Topic | Reference File | When to Read |
|-------|---------------|--------------|
| SwiftUI & TCA Architecture | `references/swiftui-tca.md` | Involving TCA Reducer/Store, modular architecture |
| Combine Data Flow | `references/combine.md` | Involving Publisher, reactive streams, debounce search |
| App Store Review | `references/appstore-review.md` | Involving submission preparation, privacy manifests, compliance checks |
| Networking & Security | `references/networking.md` | Involving API Client, Token management, certificate pinning |
| Testing Strategy | `references/testing.md` | Involving XCTest, Mock injection, UI testing |

---

## Execution Steps

### Step 1: Requirements Analysis & Architecture Selection
- Clarify the feature's location in the Feature-first directory (`Features/{Name}/`)
- Choose architecture (MVVM suited for small-to-medium projects, TCA suited for complex modular projects)
- Determine minimum supported version (determines available APIs: `@Observable` requires iOS 17+)

### Step 2: Data Layer Design
- Define Models (`Codable` struct)
- Abstract Service Protocol and implementations (networking/storage)
- ViewModel receives Service Protocol via initializer injection

### Step 3: Code Generation
- Mark ViewModel with `@MainActor`; use `private(set)` on `@Published` properties to restrict external mutation
- Use `@StateObject` to create Views, `@ObservedObject` to receive injected ones
- Split Views exceeding 50 lines into sub-Views
- Use `List` / `LazyVStack` for lists; do not use `VStack + ForEach` for rendering long lists

### Step 4: Testing & Review
- Unit test ViewModel covering core flows
- Use Protocol Mock for dependency injection
- Check App Store review checklist before submission (see `references/appstore-review.md`)

---

## Few-Shot Examples

### Positive Example (Do)
```swift
// Logic layer: ViewModel isolates business logic, Protocol dependency injection, independently testable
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

// Presentation layer: View only binds state, contains no business logic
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

### Negative Example (Don't)
```swift
// Network requests, JSON parsing, and state management all directly in the View — fully coupled
struct BadUserView: View {
    @State var userName: String = ""
    @State var isLoading = false

    var body: some View {
        VStack {
            Text(userName)
        }
        .onAppear {
            isLoading = true
            // Error 1: Network request directly in View
            URLSession.shared.dataTask(with: URL(string: "https://api.example.com/user")!) { data, _, _ in
                // Error 2: UI update off the main thread
                if let data = data {
                    let json = try! JSONSerialization.jsonObject(with: data) as! [String: Any]
                    userName = json["name"] as! String // Error 3: Force unwrap
                }
                isLoading = false
            }.resume()
        }
    }
}
```

---

## References

- [SwiftUI Official Documentation](https://developer.apple.com/documentation/swiftui)
- [The Swift Programming Language](https://docs.swift.org/swift-book/)
- [TCA Official Repository](https://github.com/pointfreeco/swift-composable-architecture)
- [App Store Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
