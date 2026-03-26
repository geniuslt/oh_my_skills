# Naming Convention Quick Reference

This file is a reference for the `oms-coding-standards` Skill, providing multi-language naming convention comparisons and common naming anti-patterns.

---

## Multi-Language Naming Style Comparison

| Element | TypeScript | Dart | Swift | Python | Go |
|---------|-----------|------|-------|--------|-----|
| Variable | `camelCase` | `camelCase` | `camelCase` | `snake_case` | `camelCase` |
| Function | `camelCase` | `camelCase` | `camelCase` | `snake_case` | `CamelCase`(exported) / `camelCase`(private) |
| Class/Struct | `PascalCase` | `PascalCase` | `PascalCase` | `PascalCase` | `PascalCase` |
| Interface | `PascalCase` | No prefix | `PascalCase` | `PascalCase` | `PascalCase` + er suffix |
| Constant | `UPPER_SNAKE` | `camelCase` | `camelCase` | `UPPER_SNAKE` | `CamelCase` or `UPPER_SNAKE` |
| Enum Value | `PascalCase` | `camelCase` | `camelCase` | `UPPER_SNAKE` | `PascalCase` |
| File Name | `kebab-case` | `snake_case` | `PascalCase` | `snake_case` | `snake_case` |
| Package/Module | `kebab-case` | `snake_case` | PascalCase | `snake_case` | `lowercase` |

---

## Naming Principles Explained

### 1. Function Naming -- Start with a Verb

| Type | Prefix | Example |
|------|--------|---------|
| Retrieve data | `get`, `fetch`, `find`, `query` | `getUserById`, `fetchOrders` |
| Create data | `create`, `build`, `generate` | `createOrder`, `buildQuery` |
| Update data | `update`, `set`, `modify` | `updateProfile`, `setTheme` |
| Delete data | `delete`, `remove`, `clear` | `deleteUser`, `removeItem` |
| Check/Validate | `is`, `has`, `can`, `should`, `validate` | `isValid`, `hasPermission` |
| Convert | `to`, `from`, `parse`, `format` | `toJson`, `fromMap`, `parseDate` |
| Event handling | `on`, `handle` | `onSubmit`, `handleClick` |

### 2. Boolean Variable Naming

```
Correct:                          Incorrect:
isLoading                      loading (unclear if boolean or state object)
hasPermission                  permission (ambiguous semantics)
canEdit                        edit (verb, looks like a function name)
shouldRefresh                  refresh (looks like a function name)
isAuthenticated                authenticated (missing prefix)
```

### 3. Collection Naming -- Plurals or Descriptive Words

```
Correct:                          Incorrect:
users                          userList (redundant suffix)
orderItems                     orderItemArray (redundant suffix)
selectedIds                    selected (type unclear)
tagMap                         tags (if it's a Map type, needs clarification)
```

### 4. Abbreviation Rules

**Acceptable common abbreviations**:

| Abbreviation | Full Form |
|-------------|-----------|
| `id` | identifier |
| `url` | uniform resource locator |
| `api` | application programming interface |
| `db` | database |
| `config` | configuration |
| `auth` | authentication |
| `env` | environment |
| `i`, `j`, `k` | only in short loops |

**Prohibited abbreviations**:

| Wrong Abbreviation | Correct Form | Reason |
|-------------------|-------------|--------|
| `btn` | `button` | Saving 3 characters isn't worth sacrificing readability |
| `msg` | `message` | Same as above |
| `usr` | `user` | Same as above |
| `pwd` | `password` | Same as above |
| `tmp` | `temporary` or a more specific name | Semantics too weak |
| `val` | Use a specific name | Semantics too weak |
| `cb` | `callback` or `onComplete` | Semantics too weak |
| `e` | `error` or `event` | Ambiguous |

---

## Common Naming Anti-Patterns

### 1. Meaningless Names

```
Wrong: data, info, result, temp, value, item, obj
Reason: These names can be used in any context, meaning they convey no information

Correct: userData, orderInfo, validationResult, cachedToken
```

### 2. Negative Names

```
Wrong: isNotEnabled, isNotVisible, hasNoPermission
Reason: Double negation is hard to understand -- what does if (!isNotEnabled) equal?

Correct: isDisabled, isHidden, lacksPermission
```

### 3. Type Redundancy

```
Wrong: userString, ageInt, nameStr, priceFloat
Reason: Type information should be carried by the type system, not encoded in variable names

Correct: userName, age, fullName, price
```

### 4. Hungarian Notation

```
Wrong: strName, intAge, bIsValid, arrUsers
Reason: Modern languages have complete type systems, Hungarian notation is obsolete

Correct: name, age, isValid, users
```

### 5. Single-Letter Variables (Outside Loops)

```
Wrong: const u = getUser(); const o = createOrder(u);
Reason: Once you leave the current line, the reader has no idea what these mean

Correct: const user = getUser(); const order = createOrder(user);
Exception: for (let i = 0; i < items.length; i++) -- loop variables are fine
```

---

## File Naming Conventions

### By Language

| Language | Rule | Example |
|----------|------|---------|
| TypeScript/JS | kebab-case | `user-service.ts`, `order-list.tsx` |
| Dart | snake_case | `user_service.dart`, `order_list.dart` |
| Swift | PascalCase | `UserService.swift`, `OrderList.swift` |
| Python | snake_case | `user_service.py`, `order_list.py` |
| Go | snake_case | `user_service.go`, `order_list_test.go` |

### Special File Naming

| Type | Rule | Example |
|------|------|---------|
| Test files | Same name as source file + suffix | `user_service_test.dart`, `UserService.test.ts` |
| Type definitions | `types` or `models` | `user.types.ts`, `order_model.dart` |
| Constants files | `constants` | `api_constants.dart`, `config.constants.ts` |
| Utility functions | `utils` or `helpers` | `date_utils.ts`, `string_helper.dart` |
