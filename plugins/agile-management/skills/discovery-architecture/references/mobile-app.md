# Mobile App Architecture Design Reference Guide

This file is a reference for the `oms-discovery-architecture` Skill, loaded when the project is identified as a mobile app tech stack (Flutter / SwiftUI / Kotlin / React Native, etc.).

---

## State Management Architecture Design

The core of mobile architecture is **state management** — determining how data flows, where it is held, and how it responds to changes.

### State Layering Template

```
## State Architecture Tree

### Global State (App-level, shared across pages)
| State Name | Data Content | Lifecycle | Persistence |
|------------|-------------|-----------|-------------|
| AuthState | User login status, Token, role | App lifecycle | Yes (Secure Storage) |
| AppConfigState | Theme, language, feature flags | App lifecycle | Yes (Local Storage) |
| {StateName} | {description} | {lifecycle} | {Yes/No} |

### Page-Level State (created/destroyed with page)
| State Name | Parent Page | Data Content | Source |
|------------|-------------|-------------|--------|
| ProductListState | Product List Page | Product array, pagination info, filter criteria | API + Local Cache |
| {StateName} | {page} | {description} | {source} |

### Ephemeral State (UI-level, not persisted)
- Form input intermediate values
- Animation progress
- Pull-to-refresh / load-more loading state
```

### State Management Selection Reference by Framework

| Framework | Recommended | Use Case | Alternative |
|-----------|-------------|----------|-------------|
| Flutter | Riverpod 2.x | Medium to large projects requiring dependency injection | Bloc (team prefers event-driven) |
| SwiftUI | TCA (The Composable Architecture) | Emphasis on testability and modularity | MVVM + Combine |
| Kotlin/Android | MVI + Kotlin Flow | Unidirectional data flow | MVVM + LiveData |
| React Native | Zustand / Jotai | Lightweight and flexible | Redux Toolkit (large projects) |

---

## Data Entity and Local Cache Design

### Data Entity Definition Template

```
## Entity: {EntityName} — {purpose}

| Field | Type | Nullable | Description | Source |
|-------|------|----------|-------------|--------|
| id | String | No | Unique identifier | API |
| {field} | {type} | {Yes/No} | {description} | {API / Local Computation / User Input} |
| syncedAt | DateTime | Yes | Last sync time | Local Record |

### Serialization
- JSON serialization approach: {json_serializable / Codable / Moshi / manual}
- Special handling: {e.g., DateTime format, enum mapping}
```

### Local Storage Options Comparison

| Option | Use Case | Query Capability | Flutter | iOS | Android |
|--------|----------|-----------------|---------|-----|---------|
| Key-Value | Settings, Token, simple flags | None | SharedPreferences | UserDefaults | SharedPreferences |
| Document Store | Medium complexity caching | By Key | Hive | File System | DataStore |
| Relational DB | Complex queries, offline-first | Full SQL | Drift (Moor) | Core Data / GRDB | Room |
| Secure Storage | Token, passwords, secret keys | None | flutter_secure_storage | Keychain | EncryptedSharedPreferences |

### Caching Strategy Template

```
## Caching Strategy: {resource name}

- Strategy: {Cache-First / Network-First / Stale-While-Revalidate}
- TTL: {expiration time, e.g., 30 minutes / never expires, manual refresh by user}
- Invalidation conditions: {clear on user logout / migrate on version upgrade / manual pull-to-refresh}
- Conflict resolution: {server-first / local-first / merge strategy}
```

---

## Layered Architecture Reference

### Clean Architecture Layers

```
Presentation (UI Layer)
  ├── Pages / Screens — Page components
  ├── Widgets / Views — Reusable UI components
  └── ViewModels / Blocs — Page logic and state management
      ↓ calls
Domain (Domain Layer, optional)
  ├── UseCases — Business use cases
  └── Entities — Domain models
      ↓ calls
Data (Data Layer)
  ├── Repositories — Data orchestration (remote + local)
  ├── Remote DataSources — API calls
  └── Local DataSources — Local storage
```

### Responsibility Boundaries per Layer

| Layer | Responsibilities | Anti-Patterns |
|-------|-----------------|---------------|
| Presentation | UI rendering, user interaction response, state binding | Must not call APIs or operate databases directly |
| Domain | Business rule encapsulation (e.g., price calculation, permission checks) | Must not depend on any framework APIs |
| Data/Repository | Data source decisions (cache-first vs network-first) | Must not contain UI logic |
| DataSource | Atomic operations on a single data source | Must not make data source decisions |

---

## Network Layer Design

### Network Layer Encapsulation Template

```
## Network Layer Architecture

### Base Configuration
- Base URL: {configuration approach, e.g., environment variables / Flavor}
- Timeout: Connection {10s}, Read {30s}
- Retry: {automatic retry strategy, e.g., 3 times with exponential backoff}

### Interceptor / Middleware List
| Order | Name | Responsibility |
|-------|------|---------------|
| 1 | AuthInterceptor | Automatically inject Token, handle 401 refresh |
| 2 | LogInterceptor | Request/response logging (Debug only) |
| 3 | ErrorInterceptor | Unified exception conversion to app-level error types |
| 4 | CacheInterceptor | Conditional caching (e.g., ETag / Last-Modified) |

### Error Handling
- Network unreachable → Prompt user to check network, display cached data (if available)
- 401 Unauthorized → Attempt Token refresh, redirect to login on failure
- 5xx Server Error → Display generic error page, auto-report
- Business error → Parse error code, display corresponding message
```

---

## Navigation Design

### Navigation Structure Template

```
## Navigation Architecture

### Route Table
| Route | Page | Parameters | Authentication Required |
|-------|------|-----------|----------------------|
| / | SplashScreen | None | No |
| /login | LoginScreen | None | No |
| /home | HomeScreen | None | Yes |
| /product/:id | ProductDetailScreen | id: String | Yes |

### Route Guards
- Unauthenticated user accessing a protected page → Redirect to /login, return after login
- Deep Link → Parse URL Scheme, route to corresponding page

### Tab Navigation Structure (if applicable)
BottomNavigation
  ├── Tab 0: Home (HomeScreen)
  ├── Tab 1: Categories (CategoryScreen)
  ├── Tab 2: Cart (CartScreen)
  └── Tab 3: Profile (ProfileScreen)
```
