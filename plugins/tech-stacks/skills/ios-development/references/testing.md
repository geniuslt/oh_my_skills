# iOS 测试策略指南

## 目录
1. [测试金字塔](#测试金字塔)
2. [单元测试](#单元测试)
3. [TCA 测试](#tca-测试)
4. [UI 测试](#ui-测试)
5. [Mock 与依赖注入](#mock-与依赖注入)
6. [最佳实践](#最佳实践)

---

## 测试金字塔

| 层级 | 类型 | 速度 | 覆盖目标 |
|------|------|------|----------|
| 底层 | 单元测试 | 极快 | ViewModel、Service、Model |
| 中层 | 集成测试 | 快 | ViewModel + Service 联动 |
| 顶层 | UI 测试 | 慢 | 完整用户流程 |

---

## 单元测试

### ViewModel 测试

```swift
import XCTest
@testable import MyApp

final class UserViewModelTests: XCTestCase {
    private var sut: UserProfileViewModel!
    private var mockService: MockUserService!

    override func setUp() {
        super.setUp()
        mockService = MockUserService()
        sut = UserProfileViewModel(userService: mockService)
    }

    override func tearDown() {
        sut = nil
        mockService = nil
        super.tearDown()
    }

    func test_loadProfile_withSuccess_updatesUser() async {
        // Arrange
        let expectedUser = User(id: 1, name: "Alice", email: "alice@test.com")
        mockService.fetchProfileResult = .success(expectedUser)

        // Act
        await sut.loadProfile()

        // Assert
        XCTAssertEqual(sut.user, expectedUser)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNil(sut.error)
    }

    func test_loadProfile_withFailure_setsError() async {
        // Arrange
        mockService.fetchProfileResult = .failure(APIError.serverError(statusCode: 500))

        // Act
        await sut.loadProfile()

        // Assert
        XCTAssertNil(sut.user)
        XCTAssertFalse(sut.isLoading)
        XCTAssertNotNil(sut.error)
    }

    func test_loadProfile_setsLoadingDuringRequest() async {
        // Arrange
        mockService.delay = 0.1
        mockService.fetchProfileResult = .success(.mock)

        // Act
        let loadTask = Task { await sut.loadProfile() }

        // Assert：加载中
        try? await Task.sleep(for: .milliseconds(50))
        XCTAssertTrue(sut.isLoading)

        await loadTask.value

        // Assert：加载完成
        XCTAssertFalse(sut.isLoading)
    }
}
```

### Model 测试

```swift
func test_user_decodesFromJSON() throws {
    let json = """
    {
        "id": 1,
        "name": "Alice",
        "email": "alice@test.com",
        "created_at": "2024-01-15T10:30:00Z"
    }
    """

    let decoder = JSONDecoder()
    decoder.dateDecodingStrategy = .iso8601
    decoder.keyDecodingStrategy = .convertFromSnakeCase

    let user = try decoder.decode(User.self, from: Data(json.utf8))

    XCTAssertEqual(user.id, 1)
    XCTAssertEqual(user.name, "Alice")
    XCTAssertEqual(user.email, "alice@test.com")
}
```

---

## TCA 测试

TCA 提供 `TestStore` 用于测试 Reducer，可以精确验证每个 Action 产生的状态变化和 Effect。

```swift
import ComposableArchitecture
import XCTest

final class CounterFeatureTests: XCTestCase {
    @MainActor
    func test_incrementDecrement() async {
        let store = TestStore(initialState: CounterFeature.State()) {
            CounterFeature()
        }

        await store.send(.incrementButtonTapped) {
            $0.count = 1
        }

        await store.send(.incrementButtonTapped) {
            $0.count = 2
        }

        await store.send(.decrementButtonTapped) {
            $0.count = 1
        }
    }

    @MainActor
    func test_timer() async {
        let clock = TestClock()

        let store = TestStore(initialState: CounterFeature.State()) {
            CounterFeature()
        } withDependencies: {
            $0.continuousClock = clock
        }

        await store.send(.toggleTimerButtonTapped) {
            $0.isTimerRunning = true
        }

        await clock.advance(by: .seconds(1))
        await store.receive(\.timerTick) {
            $0.count = 1
        }

        await store.send(.toggleTimerButtonTapped) {
            $0.isTimerRunning = false
        }
    }

    @MainActor
    func test_loadUser_success() async {
        let expectedUser = User.mock

        let store = TestStore(initialState: UserFeature.State()) {
            UserFeature()
        } withDependencies: {
            $0.apiClient.fetchUser = { _ in expectedUser }
        }

        await store.send(.loadUser(id: 1)) {
            $0.isLoading = true
        }

        await store.receive(\.userLoaded) {
            $0.isLoading = false
            $0.user = expectedUser
        }
    }
}
```

---

## UI 测试

```swift
import XCTest

final class LoginUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    func test_loginFlow_withValidCredentials() {
        let emailField = app.textFields["email-field"]
        let passwordField = app.secureTextFields["password-field"]
        let loginButton = app.buttons["login-button"]

        // 输入凭据
        emailField.tap()
        emailField.typeText("test@test.com")

        passwordField.tap()
        passwordField.typeText("password123")

        // 点击登录
        loginButton.tap()

        // 验证导航到首页
        let homeTitle = app.navigationBars["Home"]
        XCTAssertTrue(homeTitle.waitForExistence(timeout: 5))
    }

    func test_loginFlow_withEmptyFields_showsError() {
        let loginButton = app.buttons["login-button"]
        loginButton.tap()

        let errorAlert = app.alerts.firstMatch
        XCTAssertTrue(errorAlert.waitForExistence(timeout: 2))
    }
}
```

---

## Mock 与依赖注入

### Protocol Mock 模式

```swift
// Service Protocol
protocol UserServiceProtocol {
    func fetchProfile() async throws -> User
    func updateProfile(_ user: User) async throws -> User
}

// Mock 实现
final class MockUserService: UserServiceProtocol {
    var fetchProfileResult: Result<User, Error> = .success(.mock)
    var updateProfileResult: Result<User, Error> = .success(.mock)
    var delay: TimeInterval = 0

    var fetchProfileCallCount = 0
    var updateProfileCallCount = 0

    func fetchProfile() async throws -> User {
        fetchProfileCallCount += 1
        if delay > 0 { try await Task.sleep(for: .seconds(delay)) }
        return try fetchProfileResult.get()
    }

    func updateProfile(_ user: User) async throws -> User {
        updateProfileCallCount += 1
        if delay > 0 { try await Task.sleep(for: .seconds(delay)) }
        return try updateProfileResult.get()
    }
}

// 测试用 Mock 数据
extension User {
    static let mock = User(
        id: 1,
        name: "Test User",
        email: "test@test.com",
        createdAt: Date()
    )
}
```

---

## 最佳实践

1. **命名规范** — `test_方法名_场景_预期结果`（如 `test_signIn_withInvalidEmail_showsError`）
2. **Arrange-Act-Assert** — 每个测试三段式结构清晰
3. **setUp/tearDown** — 在 `setUp` 初始化 SUT 和 Mock，在 `tearDown` 置为 nil 防止状态泄漏
4. **一个测试一个断言** — 每个 test 方法验证一个行为
5. **不测试私有方法** — 通过公开接口间接验证私有逻辑
6. **Async 测试** — 使用 `async` test 方法 + `await`，避免 `XCTestExpectation` 的回调模式
7. **CI 集成** — `xcodebuild test -scheme MyApp -destination 'platform=iOS Simulator,name=iPhone 16'`
