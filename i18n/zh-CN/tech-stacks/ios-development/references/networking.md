# iOS 网络层与安全指南

## 目录
1. [API Client 架构](#api-client-架构)
2. [Token 管理](#token-管理)
3. [错误处理](#错误处理)
4. [证书固定](#证书固定)
5. [最佳实践](#最佳实践)

---

## API Client 架构

### Endpoint 定义

```swift
enum Endpoint {
    case getUser(id: Int)
    case updateUser(id: Int, body: UpdateUserRequest)
    case listTodos(page: Int, limit: Int)
    case createTodo(body: CreateTodoRequest)

    var path: String {
        switch self {
        case .getUser(let id):          return "/users/\(id)"
        case .updateUser(let id, _):    return "/users/\(id)"
        case .listTodos:                return "/todos"
        case .createTodo:               return "/todos"
        }
    }

    var method: String {
        switch self {
        case .getUser, .listTodos:      return "GET"
        case .updateUser:               return "PUT"
        case .createTodo:               return "POST"
        }
    }

    var body: Encodable? {
        switch self {
        case .updateUser(_, let body):  return body
        case .createTodo(let body):     return body
        default:                        return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .listTodos(let page, let limit):
            return [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "limit", value: "\(limit)"),
            ]
        default:
            return nil
        }
    }
}
```

### API Client 实现

```swift
protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
}

final class APIClient: APIClientProtocol {
    private let session: URLSession
    private let baseURL: URL
    private let decoder: JSONDecoder
    private let encoder: JSONEncoder
    private let tokenProvider: TokenProviderProtocol

    init(
        baseURL: URL,
        session: URLSession = .shared,
        tokenProvider: TokenProviderProtocol
    ) {
        self.baseURL = baseURL
        self.session = session
        self.tokenProvider = tokenProvider

        self.decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        decoder.keyDecodingStrategy = .convertFromSnakeCase

        self.encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.keyEncodingStrategy = .convertToSnakeCase
    }

    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        var urlRequest = try buildRequest(endpoint)

        // 注入 Token
        if let token = try await tokenProvider.getAccessToken() {
            urlRequest.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, response) = try await session.data(for: urlRequest)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            return try decoder.decode(T.self, from: data)
        case 401:
            // Token 过期，尝试刷新后重试
            try await tokenProvider.refreshToken()
            return try await request(endpoint)
        case 400...499:
            let errorBody = try? decoder.decode(ServerError.self, from: data)
            throw APIError.clientError(
                statusCode: httpResponse.statusCode,
                message: errorBody?.message
            )
        case 500...599:
            throw APIError.serverError(statusCode: httpResponse.statusCode)
        default:
            throw APIError.unexpectedStatusCode(httpResponse.statusCode)
        }
    }

    private func buildRequest(_ endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents(url: baseURL.appendingPathComponent(endpoint.path),
                                        resolvingAgainstBaseURL: true)!
        components.queryItems = endpoint.queryItems

        var request = URLRequest(url: components.url!)
        request.httpMethod = endpoint.method
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        if let body = endpoint.body {
            request.httpBody = try encoder.encode(body)
        }

        return request
    }
}
```

---

## Token 管理

```swift
protocol TokenProviderProtocol {
    func getAccessToken() async throws -> String?
    func refreshToken() async throws
    func clearTokens()
}

final class KeychainTokenProvider: TokenProviderProtocol {
    private let keychain: KeychainWrapper
    private let refreshLock = NSLock()
    private var isRefreshing = false

    private enum Keys {
        static let accessToken = "com.app.accessToken"
        static let refreshToken = "com.app.refreshToken"
    }

    init(keychain: KeychainWrapper = .standard) {
        self.keychain = keychain
    }

    func getAccessToken() async throws -> String? {
        return keychain.string(forKey: Keys.accessToken)
    }

    func refreshToken() async throws {
        // 防止并发刷新
        refreshLock.lock()
        guard !isRefreshing else {
            refreshLock.unlock()
            return
        }
        isRefreshing = true
        refreshLock.unlock()

        defer {
            refreshLock.lock()
            isRefreshing = false
            refreshLock.unlock()
        }

        guard let refreshToken = keychain.string(forKey: Keys.refreshToken) else {
            throw AuthError.noRefreshToken
        }

        // 调用刷新接口
        let (data, _) = try await URLSession.shared.data(
            for: buildRefreshRequest(token: refreshToken)
        )
        let tokens = try JSONDecoder().decode(TokenResponse.self, from: data)

        // 更新 Keychain
        keychain.set(tokens.accessToken, forKey: Keys.accessToken)
        keychain.set(tokens.refreshToken, forKey: Keys.refreshToken)
    }

    func clearTokens() {
        keychain.removeObject(forKey: Keys.accessToken)
        keychain.removeObject(forKey: Keys.refreshToken)
    }
}
```

---

## 错误处理

```swift
enum APIError: LocalizedError {
    case invalidResponse
    case clientError(statusCode: Int, message: String?)
    case serverError(statusCode: Int)
    case unexpectedStatusCode(Int)
    case decodingFailed(Error)
    case networkUnavailable

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid server response"
        case .clientError(_, let message):
            return message ?? "Request failed"
        case .serverError:
            return "Server error, please try again later"
        case .unexpectedStatusCode(let code):
            return "Unexpected status code: \(code)"
        case .decodingFailed(let error):
            return "Data parsing error: \(error.localizedDescription)"
        case .networkUnavailable:
            return "Network unavailable"
        }
    }
}
```

---

## 证书固定

对安全性要求高的 App（金融、医疗），使用证书固定防止中间人攻击。

```swift
final class PinnedURLSessionDelegate: NSObject, URLSessionDelegate {
    private let pinnedCertificates: [Data]

    init(pinnedCertificates: [Data]) {
        self.pinnedCertificates = pinnedCertificates
    }

    func urlSession(
        _ session: URLSession,
        didReceive challenge: URLAuthenticationChallenge
    ) async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        guard let serverTrust = challenge.protectionSpace.serverTrust,
              let certificate = SecTrustCopyCertificateChain(serverTrust)
                as? [SecCertificate],
              let serverCert = certificate.first else {
            return (.cancelAuthenticationChallenge, nil)
        }

        let serverCertData = SecCertificateCopyData(serverCert) as Data

        if pinnedCertificates.contains(serverCertData) {
            return (.useCredential, URLCredential(trust: serverTrust))
        } else {
            return (.cancelAuthenticationChallenge, nil)
        }
    }
}
```

---

## 最佳实践

1. **Base URL 通过 xcconfig 配置** — 不同环境（Dev/Staging/Prod）使用不同配置文件
2. **所有网络请求可取消** — 页面退出时取消正在进行的请求
3. **请求超时设置** — `URLSessionConfiguration.default.timeoutIntervalForRequest = 30`
4. **响应缓存** — 利用 `URLCache` 和 HTTP 缓存头减少重复请求
5. **网络状态监听** — 使用 `NWPathMonitor` 监听网络变化，离线时给予提示
6. **日志记录** — Debug 模式下记录请求/响应详情，Release 模式关闭
