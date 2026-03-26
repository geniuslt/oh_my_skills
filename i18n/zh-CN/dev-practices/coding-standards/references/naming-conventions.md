# 命名规范速查表

本文件为 `oms-coding-standards` Skill 的参考资料，提供多语言命名规范对照和常见命名反模式。

---

## 多语言命名风格对照

| 元素 | TypeScript | Dart | Swift | Python | Go |
|------|-----------|------|-------|--------|-----|
| 变量 | `camelCase` | `camelCase` | `camelCase` | `snake_case` | `camelCase` |
| 函数 | `camelCase` | `camelCase` | `camelCase` | `snake_case` | `CamelCase`(导出) / `camelCase`(私有) |
| 类/结构体 | `PascalCase` | `PascalCase` | `PascalCase` | `PascalCase` | `PascalCase` |
| 接口 | `PascalCase` | 无前缀 | `PascalCase` | `PascalCase` | `PascalCase` + er 后缀 |
| 常量 | `UPPER_SNAKE` | `camelCase` | `camelCase` | `UPPER_SNAKE` | `CamelCase` 或 `UPPER_SNAKE` |
| 枚举值 | `PascalCase` | `camelCase` | `camelCase` | `UPPER_SNAKE` | `PascalCase` |
| 文件名 | `kebab-case` | `snake_case` | `PascalCase` | `snake_case` | `snake_case` |
| 包/模块 | `kebab-case` | `snake_case` | PascalCase | `snake_case` | `lowercase` |

---

## 命名原则详解

### 1. 函数命名 — 动词开头

| 类型 | 前缀 | 示例 |
|------|------|------|
| 获取数据 | `get`, `fetch`, `find`, `query` | `getUserById`, `fetchOrders` |
| 创建数据 | `create`, `build`, `generate` | `createOrder`, `buildQuery` |
| 更新数据 | `update`, `set`, `modify` | `updateProfile`, `setTheme` |
| 删除数据 | `delete`, `remove`, `clear` | `deleteUser`, `removeItem` |
| 判断/校验 | `is`, `has`, `can`, `should`, `validate` | `isValid`, `hasPermission` |
| 转换 | `to`, `from`, `parse`, `format` | `toJson`, `fromMap`, `parseDate` |
| 事件处理 | `on`, `handle` | `onSubmit`, `handleClick` |

### 2. 布尔变量命名

```
正确:                           错误:
isLoading                      loading（不清楚是布尔还是状态对象）
hasPermission                  permission（语义模糊）
canEdit                        edit（动词，像函数名）
shouldRefresh                  refresh（像函数名）
isAuthenticated                authenticated（缺前缀）
```

### 3. 集合命名 — 复数或含义词

```
正确:                           错误:
users                          userList（冗余后缀）
orderItems                     orderItemArray（冗余后缀）
selectedIds                    selected（类型不明）
tagMap                         tags（如果是 Map 类型，需要明确）
```

### 4. 缩写规则

**可接受的通用缩写**：

| 缩写 | 全称 |
|------|------|
| `id` | identifier |
| `url` | uniform resource locator |
| `api` | application programming interface |
| `db` | database |
| `config` | configuration |
| `auth` | authentication |
| `env` | environment |
| `i`, `j`, `k` | 仅在短循环中使用 |

**禁止的缩写**：

| 错误缩写 | 正确写法 | 原因 |
|----------|---------|------|
| `btn` | `button` | 节省 3 个字符不值得牺牲可读性 |
| `msg` | `message` | 同上 |
| `usr` | `user` | 同上 |
| `pwd` | `password` | 同上 |
| `tmp` | `temporary` 或更具体的名称 | 语义太弱 |
| `val` | 用具体名称 | 语义太弱 |
| `cb` | `callback` 或 `onComplete` | 语义太弱 |
| `e` | `error` 或 `event` | 歧义 |

---

## 常见命名反模式

### 1. 无意义命名

```
错误: data, info, result, temp, value, item, obj
原因: 这些名字在任何上下文中都能用，说明它没有传达信息

正确: userData, orderInfo, validationResult, cachedToken
```

### 2. 否定命名

```
错误: isNotEnabled, isNotVisible, hasNoPermission
原因: 双重否定难以理解 if (!isNotEnabled) 等于什么？

正确: isDisabled, isHidden, lacksPermission
```

### 3. 类型冗余

```
错误: userString, ageInt, nameStr, priceFloat
原因: 类型信息应由类型系统承载，不应编码在变量名中

正确: userName, age, fullName, price
```

### 4. 匈牙利命名法

```
错误: strName, intAge, bIsValid, arrUsers
原因: 现代语言有完善的类型系统，匈牙利命名法已过时

正确: name, age, isValid, users
```

### 5. 单字母变量（循环外）

```
错误: const u = getUser(); const o = createOrder(u);
原因: 一旦脱离当前行，读者完全无法理解

正确: const user = getUser(); const order = createOrder(user);
例外: for (let i = 0; i < items.length; i++) — 循环变量可以
```

---

## 文件命名约定

### 按语言分类

| 语言 | 规则 | 示例 |
|------|------|------|
| TypeScript/JS | kebab-case | `user-service.ts`, `order-list.tsx` |
| Dart | snake_case | `user_service.dart`, `order_list.dart` |
| Swift | PascalCase | `UserService.swift`, `OrderList.swift` |
| Python | snake_case | `user_service.py`, `order_list.py` |
| Go | snake_case | `user_service.go`, `order_list_test.go` |

### 特殊文件命名

| 类型 | 规则 | 示例 |
|------|------|------|
| 测试文件 | 与源文件同名 + 后缀 | `user_service_test.dart`, `UserService.test.ts` |
| 类型定义 | `types` 或 `models` | `user.types.ts`, `order_model.dart` |
| 常量文件 | `constants` | `api_constants.dart`, `config.constants.ts` |
| 工具函数 | `utils` 或 `helpers` | `date_utils.ts`, `string_helper.dart` |
