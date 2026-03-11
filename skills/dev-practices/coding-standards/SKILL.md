---
name: "oms:coding-standards"
description: 开发过程中随时调用，提供项目级别或语言级别的代码风格审查与格式化建议，确保代码提交符合团队规约。
globs: ["src/**/*.{ts,tsx,js,jsx}", "lib/**/*.dart", "app/**/*.swift"]
---

## 使用方式

```
在写代码遇到风格拿捏不准，或者代码 Review 前激活：
“/skill coding-standards 帮我 Review 一下这个组件的代码规范”
```

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：代码规范检查的基准。

- **框架/库版本**: 各语言的主流 Linter 规范（如 ESLint, Prettier, SwiftLint 等）。
- **强制要求**:
  1. 必须指出具体的违规行数和规约名称。
  2. 必须给出修改后的代码片段，不要纯文字说教。

---

# 核心关注点

适用于所有编程语言和项目类型的通用编码规范。

---

## 命名约定

### 通用规则

| 元素 | 风格 | 示例 |
|------|------|------|
| 变量 / 函数 | camelCase | `userName`, `getUserById` |
| 类 / 类型 | PascalCase | `UserService`, `AuthState` |
| 常量 | UPPER_SNAKE | `MAX_RETRY_COUNT`, `API_BASE_URL` |
| 枚举值 | PascalCase 或 UPPER_SNAKE | 按语言惯例 |
| 文件名 | kebab-case 或 snake_case | 按项目惯例统一 |
| 目录名 | kebab-case | `user-profile`, `api-client` |

### 命名原则

- **动词开头**命名函数：`getUserById`、`calculateTotal`、`isValid`
- **名词**命名变量和类：`user`、`orderList`、`AuthService`
- **布尔值**用 `is`/`has`/`can`/`should` 前缀：`isLoading`、`hasPermission`
- **不使用无意义缩写**：`btn` → `button`、`msg` → `message`（但 `id`、`url`、`api` 等通用缩写可接受）
- **避免负面命名**：`isDisabled` 优于 `isNotEnabled`

---

## 函数设计

### 原则

1. **单一职责**：一个函数只做一件事
2. **参数不超过 3 个**：超过用对象/配置类封装
3. **函数体不超过 30 行**：超过则拆分子函数
4. **尽早返回**（Guard Clause）：减少嵌套

### 示例

```
// ❌ 深层嵌套
function processOrder(order) {
  if (order) {
    if (order.items.length > 0) {
      if (order.status === 'pending') {
        // 业务逻辑...
      }
    }
  }
}

// ✅ Guard Clause
function processOrder(order) {
  if (!order) return;
  if (order.items.length === 0) return;
  if (order.status !== 'pending') return;
  
  // 业务逻辑...
}
```

---

## 错误处理

- **不吞掉异常**：至少记录日志
- **使用具体的错误类型**：不要 `catch (error) {}`
- **为用户提供有意义的错误信息**：`"订单不存在"` 而不是 `"Error 404"`
- **区分预期错误和意外错误**：预期错误优雅处理，意外错误上报

---

## 注释规范

### 什么时候需要注释

- **Why**：解释为什么这样做（不显而易见的决策）
- **Warning**：标注非直觉的行为或已知限制
- **TODO**：标注待完成的工作，格式 `TODO(负责人): 描述 — 截止日期`

### 什么时候不需要注释

- 代码本身已经清晰表达意图时
- `i++; // increment i` ← 这种注释是噪音

---

## 代码组织

### 文件结构

文件内容的推荐顺序：

1. 导入/引用（按用途分组，组间空行）
2. 类型定义 / 接口
3. 常量
4. 主类 / 主函数
5. 辅助函数（私有）

### 导入排序

1. 标准库 / 语言内置
2. 第三方库
3. 项目内部模块（按层级远到近）

---

## 注意事项

- 不要陷入诸如“单引号还是双引号”这种已有 Prettier 代劳的无意义争论。
- 重点关注**逻辑可读性**、**魔法数字**、**过度嵌套**以及**错误处理机制**。

---

## Few-Shot 最佳范例 (Examples)

### 🟢 正向范例 (Do)
```typescript
// 规范：提取魔法数字，使用有意义的常量名
const MAX_RETRY_COUNT = 3;
if (retryCount >= MAX_RETRY_COUNT) {
  throw new Error('Max retries reached');
}
```

### 🔴 反向范例 (Don't)
```typescript
if (retryCount >= 3) { // 错误：魔法数字 3 缺乏业务语义
  throw new Error('Max retries reached');
}
```

---

## 安全规范

- **不硬编码凭据**：API Key、密码、Token → 环境变量
- **输入验证**：永远不信任用户输入
- **SQL 注入防护**：使用参数化查询
- **XSS 防护**：对用户输入进行转义
- **依赖安全**：定期更新依赖，关注安全公告

