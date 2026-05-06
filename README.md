# SwiftNetworkingKit

[![CI](https://github.com/rouzbeh-abadi/SwiftNetworkingKit/actions/workflows/ci.yml/badge.svg)](https://github.com/rouzbeh-abadi/SwiftNetworkingKit/actions/workflows/ci.yml)

A clean, enum-driven networking layer for Swift built on async/await. Define your entire API as an enum and let the framework handle the rest.

## Requirements

- iOS 15.0+ / macOS 12.0+ / tvOS 15.0+ / watchOS 8.0+
- Swift 5.9+

## Installation

Add to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/rouzbeh-abadi/SwiftNetworkingKit.git", from: "1.0.0")
]
```

## Quick Start

### 1. Register Your URLs

Store all base URLs in one place using `URLRegistry`:

```swift
import SwiftNetworkingKit

enum URLs {
    static let registry = URLRegistry([
        "production": URL(string: "https://api.myapp.com")!,
        "staging": URL(string: "https://staging.myapp.com")!
    ])
}
```

### 2. Define Your API as an Enum

Each case is an endpoint. The `Request` protocol asks for what it needs, and sensible defaults handle the rest:

```swift
enum UserAPI: Request {

    case list
    case get(id: Int)
    case create(name: String, email: String)
    case update(id: Int, name: String)
    case delete(id: Int)
    case search(query: String, page: Int)

    var baseURL: URL {
        URLs.registry["production"] ?? URL(string: "https://fallback.myapp.com")!
    }

    var path: String {
        switch self {
        case .list:               return "/users"
        case .get(let id):        return "/users/\(id)"
        case .create:             return "/users"
        case .update(let id, _):  return "/users/\(id)"
        case .delete(let id):     return "/users/\(id)"
        case .search:             return "/users/search"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .list, .get, .search:  return .get
        case .create:               return .post
        case .update:               return .put
        case .delete:               return .delete
        }
    }

    var body: Data? {
        switch self {
        case .create(let name, let email):
            return try? JSONEncoder().encode(["name": name, "email": email])
        case .update(_, let name):
            return try? JSONEncoder().encode(["name": name])
        default:
            return nil
        }
    }

    var contentType: ContentType? {
        switch self {
        case .create, .update: return .json
        default: return nil
        }
    }

    var queryItems: [URLQueryItem] {
        switch self {
        case .search(let query, let page):
            return [
                URLQueryItem(name: "q", value: query),
                URLQueryItem(name: "page", value: "\(page)")
            ]
        default:
            return []
        }
    }
}
```

### 3. Make Requests

```swift
let client = NetworkClient()

// Decode JSON into a model
let response = try await client.send(UserAPI.get(id: 42), expecting: User.self)
print(response.data.name)

// Raw data
let raw = try await client.send(UserAPI.list)
print(raw.statusCode)

// POST
let created = try await client.send(
    UserAPI.create(name: "Alice", email: "alice@example.com"),
    expecting: User.self
)

// DELETE
_ = try await client.send(UserAPI.delete(id: 5))
```

## Authentication

Add a bearer token to every request using `AuthInterceptor`:

```swift
let client = NetworkClient(
    requestInterceptors: [
        AuthInterceptor { await TokenStore.shared.currentToken }
    ]
)
```

## Content Types

Use the `ContentType` enum instead of raw strings:

```swift
var contentType: ContentType? {
    switch self {
    case .create: return .json              // application/json
    case .upload: return .multipartFormData  // multipart/form-data
    case .submit: return .formURLEncoded     // application/x-www-form-urlencoded
    default: return nil
    }
}
```

## Error Handling

All errors are typed via `NetworkError`:

```swift
do {
    let user = try await client.send(UserAPI.get(id: 1), expecting: User.self)
} catch NetworkError.unauthorized {
    // Token expired
} catch NetworkError.notFound {
    // User does not exist
} catch NetworkError.serverError(let code) {
    // 5xx
} catch NetworkError.noConnection {
    // Offline
}
```

## Custom Interceptors

Implement `RequestInterceptor` or `ResponseInterceptor`:

```swift
struct ApiKeyInterceptor: RequestInterceptor {
    let apiKey: String

    func intercept(_ request: URLRequest) async throws -> URLRequest {
        var modified = request
        modified.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        return modified
    }
}

let client = NetworkClient(
    requestInterceptors: [
        ApiKeyInterceptor(apiKey: "sk-123"),
        AuthInterceptor { await getToken() }
    ]
)
```

## Architecture

| File | Purpose |
|---|---|
| `Request.swift` | Protocol your API enums conform to |
| `URLRegistry.swift` | Central store for all base URLs |
| `HTTPMethod.swift` | `.get`, `.post`, `.put`, `.patch`, `.delete`, `.head` |
| `ContentType.swift` | `.json`, `.formURLEncoded`, `.multipartFormData`, `.xml`, `.plainText` |
| `NetworkClient.swift` | Executes requests, runs interceptors, maps errors |
| `NetworkResponse.swift` | Generic typed response with status code and headers |
| `NetworkError.swift` | Typed error cases for every failure mode |
| `Interceptor.swift` | `RequestInterceptor` and `ResponseInterceptor` protocols |
| `AuthInterceptor.swift` | Built-in bearer token interceptor |

## License

MIT License. See [LICENSE](LICENSE) for details.
