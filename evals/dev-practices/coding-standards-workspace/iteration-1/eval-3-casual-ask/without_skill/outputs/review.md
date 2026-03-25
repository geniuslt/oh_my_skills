# Code Review: order-service.ts

## 总体评价

这段代码实现了一个订单处理功能，但存在较多问题，涵盖安全漏洞、代码结构、可维护性等多个方面。下面逐一说明。

---

## 1. SQL 注入漏洞（严重）

```ts
const q = `INSERT INTO orders (user_id, total, status) VALUES ('${data.userId}', ${total}, 'confirmed')`;
await db.query(q);
```

直接将用户输入拼接到 SQL 字符串中，这是典型的 SQL 注入漏洞。攻击者可以通过构造恶意的 `userId` 来执行任意 SQL。

**建议：** 使用参数化查询（prepared statement）：

```ts
await db.query(
  'INSERT INTO orders (user_id, total, status) VALUES ($1, $2, $3)',
  [data.userId, total, 'confirmed']
);
```

---

## 2. 硬编码密钥（严重）

```ts
headers: { 'Authorization': 'Bearer sk-test-key-abc123', ... }
```

API 密钥直接写在源代码中，一旦代码泄露密钥也随之暴露。

**建议：** 从环境变量或密钥管理服务中读取：

```ts
headers: { 'Authorization': `Bearer ${process.env.NOTIFY_API_KEY}`, ... }
```

---

## 3. 深层嵌套的条件判断

`process` 函数中有 5 层 `if` 嵌套，严重影响可读性。

**建议：** 使用 guard clause（提前返回）来扁平化逻辑：

```ts
if (!data?.items?.length || data.status !== 'pending') {
  return null;
}
// 后续逻辑不再需要嵌套
```

---

## 4. 滥用 `any` 类型

`data: any`、`d: any`、`x: any` —— 完全放弃了 TypeScript 的类型安全。

**建议：** 定义明确的接口：

```ts
interface OrderItem {
  price: number;
  qty: number;
}

interface OrderData {
  userId: string;
  email: string;
  status: string;
  items: OrderItem[];
}
```

---

## 5. 函数签名过长

```ts
export async function process(data: any, notify: boolean, retries: number, delay: number, verbose: boolean)
```

5 个参数，其中 `retries` 和 `delay` 在函数体内根本没有使用。参数过多且存在未使用参数。

**建议：** 用 options 对象替代多参数，并移除未使用的参数：

```ts
interface ProcessOptions {
  notify?: boolean;
  verbose?: boolean;
}

export async function processOrder(data: OrderData, options: ProcessOptions = {})
```

---

## 6. 函数命名不清晰

- `process` 太过笼统，而且 `process` 是 Node.js 的全局对象名，容易产生混淆。
- `getData` 同样含糊不清。
- 变量名如 `q`、`d`、`x` 缺乏语义。

**建议：** 使用更具描述性的名称，如 `processOrder`、`getValidOrderItems` 等。

---

## 7. 魔法数字

- `0.08`（税率）虽然赋值给了 `tax`，但放在模块顶层且没有说明适用范围。
- `1000`（折扣门槛）和 `0.95`（95 折）直接硬编码在逻辑中。
- `return { success: true, orderId: 123, total }` 中的 `123` 是硬编码的假数据，实际应该从数据库返回。

**建议：** 将业务常量提取并命名：

```ts
const TAX_RATE = 0.08;
const BULK_DISCOUNT_THRESHOLD = 1000;
const BULK_DISCOUNT_RATE = 0.95;
```

---

## 8. 错误处理不当

- 通知发送失败时 `catch (e) {}` 完全吞掉了异常，没有任何日志或处理。
- 数据库错误只是 `console.log(err)`，生产环境应该使用结构化日志并包含上下文信息。

**建议：**

```ts
catch (e) {
  logger.warn('Failed to send notification', { orderId, email: data.email, error: e });
}
```

---

## 9. 返回值不一致

函数可能返回三种不同结构：
- `{ success: true, orderId, total }`
- `{ success: false }`
- `null`

调用方需要同时判断 null 和 success 字段，增加了使用复杂度。

**建议：** 统一返回类型，或者在失败时抛出异常：

```ts
interface ProcessResult {
  success: boolean;
  orderId?: number;
  total?: number;
  error?: string;
}
```

---

## 10. `getData` 函数缺少空值保护

```ts
export function getData(d: any) {
  return d.items.filter((x: any) => x.price > 0);
}
```

如果 `d` 或 `d.items` 为 `undefined`/`null`，会直接抛出运行时错误。

**建议：**

```ts
export function getValidOrderItems(order: OrderData): OrderItem[] {
  return order?.items?.filter(item => item.price > 0) ?? [];
}
```

---

## 11. 未使用参数

`retries` 和 `delay` 两个参数在函数签名中声明但从未使用。如果是预留的重试逻辑，应该实现它；如果不需要，就不应该出现在签名中。

---

## 12. 注释质量差

```ts
// get data
export function getData(d: any) {
```

注释只是重复了函数名，没有提供任何额外信息。好的注释应该解释"为什么"而不是"是什么"。

---

## 总结

| 类别 | 问题数 | 严重程度 |
|------|--------|---------|
| 安全漏洞 | 2（SQL 注入、硬编码密钥） | 高 |
| 类型安全 | 3（多处 any） | 中 |
| 代码结构 | 3（深层嵌套、长参数列表、命名） | 中 |
| 错误处理 | 2（吞异常、返回值不一致） | 中 |
| 可维护性 | 3（魔法数字、未使用参数、无效注释） | 低-中 |

优先修复安全问题（SQL 注入和硬编码密钥），然后再逐步改善代码结构和类型安全。
