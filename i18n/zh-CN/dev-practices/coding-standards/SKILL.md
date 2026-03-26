---
name: oms-coding-standards
description: 开发过程中随时调用，提供项目级别或语言级别的代码风格审查与格式化建议，确保代码提交符合团队规约。负责代码审查、命名规范检查、代码异味识别、函数设计优化。当用户需要 Code Review、检查代码规范、优化代码风格、识别代码异味、审查命名规范、格式化代码、重构建议，或提到 review、lint、代码审查、命名规范、代码风格、代码质量、代码异味、code smell 时激活。
globs: ["src/**/*.{ts,tsx,js,jsx}", "lib/**/*.dart", "app/**/*.swift", "**/*.{py,go,java,kt,cs}"]
---

# Skill: oms-coding-standards（编码规范）

帮助开发者和 Agent 遵循统一的编码规范，包括命名约定、函数设计、错误处理、代码组织和安全规范。在代码审查时提供具体的违规指出和修复建议，确保代码质量可量化、可追溯。

> **核心原则**：好的代码是写给人读的，顺便能让机器执行。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 各语言的主流 Linter 规范（ESLint, Prettier, SwiftLint, dart analyze 等）
- **强制要求**:
  1. 必须指出具体的违规行数和规约名称。
  2. 必须给出修改后的代码片段，不要纯文字说教。
  3. 审查时按严重程度分级：Error（必须修复）> Warning（建议修复）> Info（可改可不改）。

---

## 进阶参考速查

以下详细清单和指南请参阅 `references/` 目录。在执行对应步骤时，读取对应文件获取完整规范。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| 多语言代码审查清单 | `references/code-review-checklists.md` | 执行代码审查时，按语言选择对应清单 |
| 命名规范速查表 | `references/naming-conventions.md` | 检查命名规范时，查阅多语言命名对照 |
| 代码异味识别指南 | `references/code-smell-guide.md` | 识别代码异味并给出重构建议时 |

---

## 执行步骤

### Step 1: 确定审查范围

1. 确认目标代码的**编程语言**和**项目技术栈**
2. 读取项目的 Linter 配置（如 `.eslintrc`, `analysis_options.yaml` 等）
3. 确认审查类型：全量审查 / PR 增量审查 / 单文件审查

### Step 2: 命名规范检查

按语言惯例检查命名一致性：

| 元素 | 风格 | 示例 |
|------|------|------|
| 变量 / 函数 | camelCase | `userName`, `getUserById` |
| 类 / 类型 | PascalCase | `UserService`, `AuthState` |
| 常量 | UPPER_SNAKE | `MAX_RETRY_COUNT`, `API_BASE_URL` |
| 文件名 | kebab-case 或 snake_case | 按项目惯例统一 |
| 目录名 | kebab-case | `user-profile`, `api-client` |

**命名原则**：
- 函数用**动词**开头：`getUserById`、`calculateTotal`、`isValid`
- 变量和类用**名词**：`user`、`orderList`、`AuthService`
- 布尔值用 `is`/`has`/`can`/`should` 前缀：`isLoading`、`hasPermission`
- 禁止无意义缩写：`btn` → `button`、`msg` → `message`（但 `id`、`url`、`api` 通用缩写可接受）

更多多语言命名对照请参阅 `references/naming-conventions.md`。

### Step 3: 函数设计审查

遵循以下 4 项原则：

1. **单一职责** — 一个函数只做一件事
2. **参数不超过 3 个** — 超过用对象/配置类封装
3. **函数体不超过 30 行** — 超过则拆分子函数
4. **尽早返回（Guard Clause）** — 减少嵌套层级

### Step 4: 代码异味识别

识别以下常见代码异味并给出重构建议：

- **魔法数字/字符串** — 提取为命名常量
- **过深嵌套（> 3 层）** — 使用 Guard Clause 或策略模式
- **超长函数（> 30 行）** — 拆分为子函数
- **重复代码** — 提取公共方法或使用模板方法
- **吞掉异常** — 至少记录日志

更多代码异味类型和重构手法请参阅 `references/code-smell-guide.md`。

### Step 5: 输出审查报告

按以下格式输出审查结果：

```
## Code Review 报告

### Error（必须修复）
1. `src/service.ts:45` — [魔法数字] 硬编码 `3` 缺乏语义
   修复: 提取为 `const MAX_RETRY_COUNT = 3;`

### Warning（建议修复）
1. `src/utils.ts:12` — [过深嵌套] 3 层 if 嵌套影响可读性
   建议: 使用 Guard Clause 重构

### Info（可改可不改）
1. `src/types.ts:8` — [命名] `data` 过于泛化
   建议: 改为 `userData` 或 `orderPayload`
```

---

## 错误处理规范

- **不吞掉异常**：至少记录日志
- **使用具体的错误类型**：不要 `catch (error) {}`
- **为用户提供有意义的错误信息**：`"订单不存在"` 而不是 `"Error 404"`
- **区分预期错误和意外错误**：预期错误优雅处理，意外错误上报

---

## 注释规范

**需要注释的场景**：
- **Why** — 解释不显而易见的决策理由
- **Warning** — 标注非直觉行为或已知限制
- **TODO** — 格式 `TODO(负责人): 描述 -- 截止日期`

**不需要注释的场景**：代码本身已经清晰表达意图时。`i++; // increment i` 这种注释是噪音。

---

## 安全规范

- **不硬编码凭据** — API Key、密码、Token 使用环境变量
- **输入验证** — 永远不信任用户输入
- **SQL 注入防护** — 使用参数化查询
- **XSS 防护** — 对用户输入进行转义
- **依赖安全** — 定期更新依赖，关注安全公告

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 审查一段存在魔法数字的代码

```
审查输入:
if (retryCount >= 3) {
  throw new Error('Max retries reached');
}

审查输出:
## Error（必须修复）
- 行 1: [魔法数字] 硬编码 `3` 缺乏业务语义，后续维护者无法理解阈值含义。

修复建议:
const MAX_RETRY_COUNT = 3;
if (retryCount >= MAX_RETRY_COUNT) {
  throw new RetryExhaustedError(`Max retries (${MAX_RETRY_COUNT}) reached`);
}
```

**评析**: 明确指出行号和规约名称，给出可直接替换的修复代码，解释了为什么需要修复。

### 反向范例 (Don't)

```
审查输出:
代码还行，建议优化一下。
```

**评析**: 没有指出具体行数和违规规约，没有给出修复代码，「还行」和「优化一下」是无法执行的模糊建议。

---

## 注意事项

- 不要陷入「单引号还是双引号」这种已有 Prettier/Formatter 代劳的无意义争论。
- 重点关注**逻辑可读性**、**魔法数字**、**过度嵌套**以及**错误处理机制**。
- 审查时保持客观专业，对事不对人。
