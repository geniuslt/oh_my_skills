# Multi-Language Code Review Checklists

This file is a reference for the `oms-coding-standards` Skill, providing Code Review checklists organized by language. Select the appropriate checklist for the target language when reviewing code.

---

## Universal Checklist (Applicable to All Languages)

### Logical Correctness

- [ ] Are boundary conditions handled (null, zero, negative, maximum values)
- [ ] Do loops have exit conditions to avoid infinite loops
- [ ] Are there race conditions in concurrent scenarios
- [ ] Are error paths handled correctly (not just testing the happy path)

### Security

- [ ] No hardcoded credentials (API Keys, passwords, Tokens)
- [ ] User input is validated and escaped
- [ ] SQL queries use parameterized binding
- [ ] Sensitive data is not printed to logs
- [ ] CORS/CSP configuration is correct (web applications)

### Readability

- [ ] Naming is clear and follows language conventions
- [ ] Function body < 30 lines
- [ ] Nesting level < 4 layers
- [ ] No magic numbers/strings
- [ ] Comments explain Why, not What

### Testing

- [ ] Critical paths have unit test coverage
- [ ] Test case names describe the scenario and expectation
- [ ] Mock/Stub usage is reasonable, not over-mocked

---

## TypeScript / JavaScript Specific

### Type Safety

- [ ] No use of `any` type (use `unknown` + type guards when truly needed)
- [ ] Function return types are explicitly declared
- [ ] Generic constraints are explicit (avoid `T extends any`)
- [ ] `null` / `undefined` handled with optional chaining `?.` and nullish coalescing `??`

### Async Handling

- [ ] `async/await` preferred over `.then()` chains
- [ ] Promises have `.catch()` or try-catch
- [ ] Parallel requests use `Promise.all()` rather than sequential await
- [ ] No floating Promises (un-awaited async calls)

### React Specific (if applicable)

- [ ] Component Props have complete TypeScript interface definitions
- [ ] useEffect dependency arrays are complete
- [ ] Avoid creating new objects/functions in render (use useMemo/useCallback)
- [ ] Key attributes use stable unique values (not index)
- [ ] State lifting is reasonable, avoid prop drilling > 3 levels

---

## Dart / Flutter Specific

### Types & Null Safety

- [ ] Null safety enabled, no `!` force unwrapping (unless commented with reason)
- [ ] Use `final` over `var` (immutability first)
- [ ] Collection types declare generic parameters `List<User>` not `List`

### Widget Design

- [ ] Widget tree depth < 5 levels (extract sub-Widgets if exceeded)
- [ ] StatelessWidget preferred over StatefulWidget (use stateless when possible)
- [ ] `const` constructors used wherever possible
- [ ] BuildContext not used across async boundaries (`if (!mounted) return;`)

### State Management

- [ ] State logic separated from UI (using Provider/Riverpod/Bloc)
- [ ] Avoid side effects in build()
- [ ] dispose() releases controllers and subscriptions

---

## Swift / iOS Specific

### Memory Management

- [ ] Closures use `[weak self]` to avoid retain cycles
- [ ] Delegates declared as `weak`
- [ ] Large images/data released promptly

### Swift Conventions

- [ ] Use `guard let` over nested `if let`
- [ ] Enum associated values preferred over string constants
- [ ] Protocol-oriented programming preferred over inheritance
- [ ] `@MainActor` annotation for UI operations

### UI

- [ ] Auto Layout constraints are complete and unambiguous
- [ ] Dark Mode adaptation
- [ ] No hardcoded font sizes (use Dynamic Type)

---

## Python Specific

### Style

- [ ] Follows PEP 8 (line length < 88 or < 120, per project config)
- [ ] Type Hints are complete
- [ ] Docstrings follow Google/NumPy style

### Security

- [ ] Use `pathlib` instead of string concatenation for paths
- [ ] File operations use `with` context manager
- [ ] No use of `eval()` / `exec()`

### Performance

- [ ] Large datasets use generators instead of lists
- [ ] Avoid repeated computation in loops
- [ ] Use standard library `collections.defaultdict` / `Counter` etc.

---

## Go Specific

### Conventions

- [ ] Error handling `if err != nil` not omitted
- [ ] Exported functions have doc comments
- [ ] Interfaces are small and focused (1-3 methods)
- [ ] Use `context.Context` to pass cancellation signals and timeouts

### Concurrency

- [ ] Goroutines have exit mechanisms (context or done channel)
- [ ] Shared state uses `sync.Mutex` or channels
- [ ] Avoid goroutine leaks

### Testing

- [ ] Table-Driven Tests pattern
- [ ] Use `testify` or standard library `testing`
- [ ] Benchmark tests cover hot paths
