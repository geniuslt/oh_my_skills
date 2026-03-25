# 代码异味识别指南

本文件为 `oms-coding-standards` Skill 的参考资料，帮助识别常见代码异味并提供对应的重构手法。

---

## 代码异味分类

代码异味（Code Smell）按严重程度分为 3 级：

| 等级 | 说明 | 处理策略 |
|------|------|---------|
| **Critical** | 影响正确性或安全性 | 必须立即修复 |
| **Major** | 影响可维护性和可读性 | 当前 PR 中修复 |
| **Minor** | 影响代码整洁度 | 记录为 TODO，后续迭代修复 |

---

## Critical 级异味

### 1. 吞掉异常（Swallowed Exception）

```typescript
// 异味
try {
  await saveOrder(order);
} catch (error) {
  // 什么都不做
}

// 重构
try {
  await saveOrder(order);
} catch (error) {
  logger.error('Failed to save order', { orderId: order.id, error });
  throw new OrderSaveError(order.id, error);
}
```

**识别标志**: 空的 catch 块、只有 `console.log` 的 catch 块。
**重构手法**: 记录日志 + 抛出具体错误类型 + 通知上层调用者。

### 2. 硬编码凭据（Hardcoded Credentials）

```typescript
// 异味
const API_KEY = 'sk-abc123def456';
const DB_PASSWORD = 'myP@ssw0rd';

// 重构
const API_KEY = process.env.API_KEY;
const DB_PASSWORD = process.env.DB_PASSWORD;
if (!API_KEY || !DB_PASSWORD) {
  throw new ConfigError('Missing required environment variables');
}
```

**识别标志**: 代码中出现 key、secret、password、token 字样的字符串字面量。
**重构手法**: 提取到环境变量，启动时校验必要配置存在。

### 3. SQL 注入风险（SQL Injection）

```typescript
// 异味
const query = `SELECT * FROM users WHERE name = '${userName}'`;

// 重构
const query = 'SELECT * FROM users WHERE name = ?';
const result = await db.execute(query, [userName]);
```

**识别标志**: 字符串拼接 SQL 语句，模板字符串中直接嵌入用户输入。
**重构手法**: 使用参数化查询或 ORM。

---

## Major 级异味

### 4. 魔法数字/字符串（Magic Number/String）

```typescript
// 异味
if (retryCount >= 3) { ... }
if (status === 'active') { ... }
setTimeout(callback, 86400000);

// 重构
const MAX_RETRY_COUNT = 3;
const STATUS_ACTIVE = 'active';
const ONE_DAY_MS = 24 * 60 * 60 * 1000;

if (retryCount >= MAX_RETRY_COUNT) { ... }
if (status === STATUS_ACTIVE) { ... }
setTimeout(callback, ONE_DAY_MS);
```

**识别标志**: 代码中直接出现的数字（除 0, 1, -1）和字符串字面量。
**重构手法**: 提取为命名常量或枚举。

### 5. 过深嵌套（Deep Nesting > 3 层）

```typescript
// 异味
function processOrder(order) {
  if (order) {
    if (order.items.length > 0) {
      if (order.status === 'pending') {
        if (order.total > 0) {
          // 业务逻辑...
        }
      }
    }
  }
}

// 重构: Guard Clause
function processOrder(order) {
  if (!order) return;
  if (order.items.length === 0) return;
  if (order.status !== 'pending') return;
  if (order.total <= 0) return;

  // 业务逻辑...
}
```

**识别标志**: 代码缩进超过 3-4 层，形成「箭头形」代码。
**重构手法**: Guard Clause 提前返回、提取子函数、策略模式。

### 6. 超长函数（God Method > 30 行）

```typescript
// 异味: 一个 100+ 行的 processCheckout 函数

// 重构: 拆分为语义清晰的子函数
async function processCheckout(cart: Cart): Promise<Order> {
  const validatedCart = validateCart(cart);
  const pricing = calculatePricing(validatedCart);
  const payment = await processPayment(pricing);
  const order = await createOrder(validatedCart, payment);
  await sendConfirmationEmail(order);
  return order;
}
```

**识别标志**: 函数超过 30 行、需要滚动才能看完、函数名无法准确概括内容。
**重构手法**: 提取方法（Extract Method），每个子函数 < 15 行。

### 7. 重复代码（Duplicated Code）

**识别标志**: 两处或更多地方出现相似的代码块（> 5 行）。
**重构手法**:
- 提取公共函数
- 使用模板方法模式
- 使用高阶函数/泛型

### 8. 超长参数列表（Long Parameter List > 3 个）

```typescript
// 异味
function createUser(name, email, age, role, department, avatar, phone) { ... }

// 重构
interface CreateUserParams {
  name: string;
  email: string;
  age: number;
  role: UserRole;
  department?: string;
  avatar?: string;
  phone?: string;
}
function createUser(params: CreateUserParams) { ... }
```

**识别标志**: 函数参数超过 3 个。
**重构手法**: 引入参数对象（Parameter Object）或 Builder 模式。

---

## Minor 级异味

### 9. 注释与代码不一致（Misleading Comment）

```typescript
// 异味
// 获取用户列表
async function deleteUser(id: string) { ... }
```

**识别标志**: 注释描述与代码行为不符。
**重构手法**: 删除过时注释，或更新注释使之匹配代码。

### 10. 死代码（Dead Code）

**识别标志**: 被注释掉的代码块、永远不会执行的条件分支、未被引用的函数。
**重构手法**: 直接删除。代码历史在 Git 中，无需注释保留。

### 11. 过度工程（Over-Engineering）

**识别标志**: 为只有一种实现的接口建工厂模式、为不会变化的逻辑建策略模式。
**重构手法**: 遵循 YAGNI（You Aren't Gonna Need It），删除不必要的抽象层。

### 12. 上帝类（God Class）

**识别标志**: 一个类有 10+ 个公共方法、500+ 行代码、涉及多个不相关的职责。
**重构手法**: 按职责拆分为多个小类，使用组合代替继承。

---

## 异味识别速查表

| 异味 | 识别关键词 | 严重等级 | 首选重构手法 |
|------|----------|---------|-------------|
| 吞掉异常 | 空 catch | Critical | 记录 + 重抛 |
| 硬编码凭据 | key/secret/password 字面量 | Critical | 环境变量 |
| SQL 注入 | 字符串拼接 SQL | Critical | 参数化查询 |
| 魔法数字 | 非 0/1 的裸数字 | Major | 命名常量 |
| 过深嵌套 | 缩进 > 3 层 | Major | Guard Clause |
| 超长函数 | > 30 行 | Major | 提取方法 |
| 重复代码 | 相似块 > 5 行 | Major | 提取公共函数 |
| 超长参数 | 参数 > 3 个 | Major | 参数对象 |
| 注释过时 | 注释与代码矛盾 | Minor | 删除/更新 |
| 死代码 | 注释块/未引用 | Minor | 删除 |
| 过度工程 | 单实现接口 | Minor | 简化 |
| 上帝类 | 500+ 行/10+ 方法 | Minor | 拆分 |
