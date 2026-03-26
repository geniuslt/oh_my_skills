---
name: oms-discovery-architecture-mobile
description: Takes over from the PRD to perform architecture design for mobile App projects, producing state management architecture, data entity definitions, local storage strategies, network layer design, and technical task breakdown. Applicable to mobile stacks such as Flutter/Dart, SwiftUI/Swift, Kotlin/Android, React Native. This Skill should be used when users mention mobile architecture design, state management, local storage, App layered architecture, offline-first, network layer encapsulation, or when the project contains mobile signal files such as pubspec.yaml/Podfile/build.gradle.kts/android/. Even if the user simply says "help me design the architecture," this Skill should be activated as long as the project is a mobile App project.
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/2_architecture/*", "pubspec.yaml", "Podfile", "build.gradle.kts", "android/**", "ios/**", "Package.swift"]
---

# Skill: oms-discovery-architecture-mobile (Mobile App Architecture Design)

After the PM completes the PRD, the Architect leads the technical architecture design for mobile App projects. Outputs include state management architecture, data entity definitions, local storage strategies, network layer design, and technical task breakdown.

All design decisions must include rationale (why choose A over B) to facilitate team retrospection. Do not impose Web backend architecture (such as SQL table creation, REST route definitions) on purely mobile projects.

---

## Execution Mode

> This Skill is an interactive workflow. Points marked with `CHECKPOINT` must pause and wait for user confirmation.
> Once the architecture specification output is complete, execution must stop immediately. Automatically starting to write business code is strictly prohibited.

---

## Execution Steps

### Step 1: Load Product Context

**Role Context (Optional)**: If `.agents/profiles/architect.md` exists, read it; otherwise, begin directly from the Architect's perspective.

1. Thoroughly read the latest PRD under `docs/1_prd/`, extracting:
   - Core business entities and data flow directions
   - Offline/online scenario analysis (which features need offline availability)
   - Non-functional requirements (launch speed, weak network tolerance, target platforms)
2. Review `docs/master/TASK_BOARD.md` to understand the PM's rough WBS

### Step 2: Detect Tech Stack and Confirm Selections

Scan project signal files to identify the technology foundation:

| Signal File | Tech Stack | Further Verification |
|-------------|------------|---------------------|
| `pubspec.yaml` | Flutter/Dart | Check existing dependencies (Riverpod/Bloc/Dio, etc.) |
| `Package.swift` + `*.xcodeproj` | iOS/SwiftUI | Check TCA / Combine usage |
| `build.gradle.kts` + `android/` | Android/Kotlin | Check Jetpack Compose / Hilt |
| `package.json` + `react-native` | React Native | Check Zustand/Redux |

Based on detection results, propose **well-reasoned selection recommendations** (rather than open-ended questions):

- **State Management**: Recommend a solution with comparative rationale (e.g., "Riverpod 2.x's dependency injection is superior to Bloc's pure event-driven approach, suitable for medium-to-large projects")
- **Local Storage**: Key-Value / Document Store / Relational DB, with data complexity analysis
- **Network Layer**: Dio / URLSession / Retrofit encapsulation approach
- **Secure Storage**: Secure storage solution for tokens and sensitive data (e.g., flutter_secure_storage / Keychain / EncryptedSharedPreferences)

**`CHECKPOINT` — Present tech stack detection results and selection recommendations, wait for user confirmation.**

### Step 3: State Management Architecture and Layered Design

#### 3.1 State Management Architecture Tree

Distinguish three state layers, with clear lifecycle and persistence strategies:

```
## State Architecture Tree

### Global State (App-level, shared across pages)
| State Name | Data Content | Lifecycle | Persisted |
|------------|-------------|-----------|-----------|
| AuthState | User login status, Token, role | App lifecycle | Yes (Secure Storage) |
| AppConfigState | Theme, language, feature flags | App lifecycle | Yes (Local Storage) |

### Page-level State (Created/destroyed with page)
| State Name | Owning Page | Data Content | Source |
|------------|-------------|-------------|--------|
| {StateName} | {Page} | {Description} | {API + Local Cache} |

### Ephemeral State (UI-level, not persisted)
- Form input intermediate values
- Animation progress
- Pull-to-refresh/load-more loading states
```

**State Management Selection Reference:**

| Framework | Recommended Solution | Applicable Scenario | Alternative |
|-----------|---------------------|---------------------|-------------|
| Flutter | Riverpod 2.x | Medium-to-large projects requiring dependency injection | Bloc (if team prefers event-driven) |
| SwiftUI | TCA (The Composable Architecture) | Emphasis on testability and modularity | MVVM + Combine |
| Kotlin/Android | MVI + Kotlin Flow | Unidirectional data flow | MVVM + LiveData |
| React Native | Zustand / Jotai | Lightweight and flexible | Redux Toolkit (large projects) |

#### 3.2 Layered Architecture Design

```
Presentation (UI Layer)
  ├── Pages / Screens — Page components
  ├── Widgets / Views — Reusable UI components
  └── ViewModels / Blocs — Page logic and state management
      ↓ Calls
Domain (Domain Layer, optional)
  ├── UseCases — Business use cases
  └── Entities — Domain models
      ↓ Calls
Data (Data Layer)
  ├── Repositories — Data orchestration (Remote + Local)
  ├── Remote DataSources — API calls
  └── Local DataSources — Local storage
```

| Layer | Responsibility | Anti-patterns |
|-------|---------------|---------------|
| Presentation | UI rendering, user interaction response, state binding | Must not directly call APIs or operate databases |
| Domain | Business rule encapsulation (e.g., price calculation, permission checks) | Must not depend on any framework APIs |
| Data/Repository | Data source decisions (cache-first or network-first) | Must not contain UI logic |
| DataSource | Atomic operations on a single data source | Must not make data source decisions |

**Layered Design Principles:**
- Use Repository pattern to abstract data sources; the UI layer should be unaware of whether data comes from API or local cache
- Tokens and sensitive data must use secure storage (Keychain / EncryptedSharedPreferences / flutter_secure_storage); storing in SharedPreferences or UserDefaults is prohibited
- Define clear caching strategies: Cache-First (local priority) / Network-First (network priority) / Stale-While-Revalidate (return cache first, refresh in background), differentiated by business scenario

**`CHECKPOINT` — Present state management architecture and layered design, wait for user confirmation.**

### Step 4: Data Entities and Network Layer Design

#### 4.1 Data Entity Definitions

```
## Entity: {EntityName} — {purpose}

| Field | Type | Nullable | Description | Source |
|-------|------|----------|-------------|--------|
| id | String | No | Unique identifier | API |
| {field} | {type} | {Yes/No} | {description} | {API/Local Computation/User Input} |
| syncedAt | DateTime | Yes | Last sync time | Local record |

### Serialization
- JSON serialization approach: {json_serializable / Codable / Moshi / manual}
- Special handling: {e.g., DateTime format, enum mapping}
```

**Local Storage Approach Comparison:**

| Approach | Applicable Scenario | Query Capability | Flutter | iOS | Android |
|----------|---------------------|-----------------|---------|-----|---------|
| Key-Value | Settings, Token, simple flags | None | SharedPreferences | UserDefaults | SharedPreferences |
| Document Store | Medium complexity caching | By Key | Hive | File system | DataStore |
| Relational DB | Complex queries, offline-first | Full SQL | Drift (Moor) | Core Data / GRDB | Room |
| Secure Storage | Tokens, passwords, keys | None | flutter_secure_storage | Keychain | EncryptedSharedPreferences |

#### 4.2 Network Layer Architecture

```
### Base Configuration
- Base URL: {configuration management approach, e.g., environment variables / Flavor}
- Timeout: Connection {10s}, Read {30s}
- Retry: {automatic retry strategy, e.g., 3 retries with exponential backoff}

### Interceptor / Middleware Checklist
| Order | Name | Responsibility |
|-------|------|---------------|
| 1 | AuthInterceptor | Auto-inject Token, handle 401 refresh |
| 2 | LogInterceptor | Request/response logging (Debug only) |
| 3 | ErrorInterceptor | Unified exception conversion to app-layer error types |
| 4 | CacheInterceptor | Conditional caching (e.g., ETag / Last-Modified) |

### Error Handling
- Network unreachable → Prompt user to check network, display cached data (if available)
- 401 Unauthorized → Attempt Token refresh, redirect to login on failure
- 5xx Server Error → Display generic error page, auto-report
- Business error → Parse error code, display corresponding message
```

#### 4.3 Caching Strategy Definition

```
## Caching Strategy: {resource name}

- Strategy: {Cache-First / Network-First / Stale-While-Revalidate}
- TTL: {expiration time, e.g., 30 minutes / never expires, user manually refreshes}
- Invalidation Condition: {clear on user logout / migrate on version upgrade / manual pull-to-refresh}
- Conflict Resolution: {server-first / local-first / merge strategy}
```

#### 4.4 Navigation Architecture

```
### Route Table
| Route | Page | Parameters | Auth Required |
|-------|------|------------|---------------|
| / | SplashScreen | None | No |
| /login | LoginScreen | None | No |
| /home | HomeScreen | None | Yes |
| /detail/:id | DetailScreen | id: String | Yes |

### Route Guards
- Unauthenticated user accessing auth-required page → Redirect to /login, redirect back after login
- Deep Link → Parse URL Scheme, route to corresponding page
```

**`CHECKPOINT` — Present data entities, network layer, and navigation architecture, wait for user confirmation.**

### Step 5: Archiving and Task Breakdown

1. **Save architecture document** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **Refine TASK_BOARD** → Add infrastructure tasks (project initialization, state management skeleton, network layer encapsulation), detail dependency relationships, flag technical risks

Incremental rule: Modify existing files by appending/merging; full overwrite is prohibited.

### Step 6: Hand Off to Development (Hard Stop)

```
Architecture and technical contracts have been finalized and documented.
Reference path: docs/2_architecture/

[Phase Completion Lock] The technical design phase has ended. Automatically starting to write business code is prohibited.
Next step: Open a new AI conversation and invoke oms-orch-dispatch to begin contract-based programming.
```

---

## Few-Shot Examples

### Do

```
Step 2: Selection Recommendations
- State Management: Riverpod 2.x (AsyncNotifier is better suited for async data flows than StateNotifier), rather than Bloc (event-driven pattern is over-engineering for simple scenarios)
- Local Storage: Drift (complex queries + offline-first requirements), rather than Hive (no SQL query capability, difficult data associations)
- Secure Storage: flutter_secure_storage (Token encrypted storage in Keychain/Keystore), rather than SharedPreferences (plaintext storage, insecure)

Step 3: State Management Fragment
Global State:
  AuthState: Token + User Role → Persisted to Secure Storage
  ThemeState: Theme preference → Persisted to SharedPreferences
Page-level State:
  DietLogState: Diet record list + Pagination → Cache-First + 30min TTL
```

### Don't

```
Error: Designed PostgreSQL table creation SQL and Express routes for a purely mobile App
Reason: Mobile projects should focus on state management + local storage + network layer + navigation

Error: Token storage approach only said "store locally" without specifying secure storage
Reason: Tokens and sensitive data must use Keychain / EncryptedSharedPreferences and other secure storage; plaintext storage is a security risk
```
