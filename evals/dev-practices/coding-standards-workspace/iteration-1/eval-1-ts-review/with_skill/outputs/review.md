## Code Review 报告

**文件**: `order-service.ts`
**语言**: TypeScript
**审查类型**: 单文件审查

---

### Error（必须修复）

1. **`order-service.ts:25` — [硬编码凭据] API Key 直接写在代码中**

   `'Authorization': 'Bearer sk-test-key-abc123'` 将 API Token 硬编码在源码内，一旦代码推送到仓库即泄露凭据，属于 Critical 级安全风险。

   修复：
   ```typescript
   const NOTIFICATION_API_TOKEN = process.env.NOTIFICATION_API_TOKEN;
   if (!NOTIFICATION_API_TOKEN) {
     throw new Error('Missing NOTIFICATION_API_TOKEN environment variable');
   }

   // 使用时
   headers: { 'Authorization': `Bearer ${NOTIFICATION_API_TOKEN}`, 'Content-Type': 'application/json' }
   ```

2. **`order-service.ts:19` — [SQL 注入] 字符串拼接构造 SQL 语句**

   `` `INSERT INTO orders (user_id, total, status) VALUES ('${data.userId}', ${total}, 'confirmed')` `` 直接将用户输入 `data.userId` 拼接进 SQL，攻击者可注入任意 SQL。

   修复：
   ```typescript
   const query = 'INSERT INTO orders (user_id, total, status) VALUES (?, ?, ?)';
   await db.query(query, [data.userId, total, 'confirmed']);
   ```

3. **`order-service.ts:28-29` — [吞掉异常] 通知发送的 catch 块为空**

   `catch (e) {}` 完全吞掉了异常，通知失败时无法排查问题。

   修复：
   ```typescript
   } catch (error) {
     console.error('Failed to send notification', { email: data.email, error });
     // 通知失败不应阻断主流程，但必须记录日志
   }
   ```

4. **`order-service.ts:5` — [any 类型] 参数 `data` 使用 `any` 类型**

   `data: any` 完全绕过了 TypeScript 的类型检查，后续对 `data.items`、`data.status`、`data.userId`、`data.email` 的访问均无类型保护。

   修复：
   ```typescript
   interface OrderItem {
     price: number;
     qty: number;
   }

   interface OrderRequest {
     items: OrderItem[];
     status: string;
     userId: string;
     email: string;
   }

   export async function processOrder(order: OrderRequest, options: ProcessOrderOptions): Promise<ProcessOrderResult | null> {
     // ...
   }
   ```

5. **`order-service.ts:47-48` — [any 类型] `getData` 参数和回调均使用 `any`**

   `d: any` 和 `(x: any)` 均缺乏类型约束，调用方传入任何值都不会被编译器拦截。

   修复：
   ```typescript
   export function getValidItems(order: OrderRequest): OrderItem[] {
     return order.items.filter((item) => item.price > 0);
   }
   ```

---

### Warning（建议修复）

1. **`order-service.ts:6-42` — [过深嵌套] 最深嵌套达 7 层，远超 3 层上限**

   4 层 `if` 嵌套 + `try` + `if (notify)` + `try` 形成了严重的「箭头形」代码，极难阅读和维护。

   建议使用 Guard Clause 重构：
   ```typescript
   export async function processOrder(order: OrderRequest, options: ProcessOrderOptions): Promise<ProcessOrderResult | null> {
     if (!order?.items?.length) return null;
     if (order.status !== 'pending') return null;

     const total = calculateTotal(order.items);
     await insertOrder(order.userId, total);

     if (options.notify) {
       await notifyUser(order.email, total);
     }

     return { success: true, orderId: generatedId, total };
   }
   ```

2. **`order-service.ts:5` — [超长参数列表] 函数有 5 个参数，超过 3 个上限**

   `process(data, notify, retries, delay, verbose)` 有 5 个参数，且 `retries` 和 `delay` 在函数体内从未使用。

   建议封装为参数对象：
   ```typescript
   interface ProcessOrderOptions {
     notify: boolean;
     retries?: number;
     delay?: number;
     verbose?: boolean;
   }

   export async function processOrder(order: OrderRequest, options: ProcessOrderOptions): Promise<ProcessOrderResult | null> {
     // ...
   }
   ```

3. **`order-service.ts:5` — [命名] 函数名 `process` 过于泛化**

   `process` 无法表达业务语义，读者无法从函数名推断其处理的是订单。

   建议：改为 `processOrder` 或 `createOrderFromCart`。

4. **`order-service.ts:5` — [未使用参数] `retries` 和 `delay` 参数从未使用**

   这两个参数在函数体中完全没有被引用，属于死代码。

   建议：移除未使用参数，或在重试逻辑中实际使用它们。

5. **`order-service.ts:34` — [硬编码返回值] `orderId: 123` 是硬编码的假数据**

   返回值中 `orderId` 固定为 `123`，应使用数据库插入后返回的真实 ID。

   修复：
   ```typescript
   const result = await db.query(query, [order.userId, total, 'confirmed']);
   return { success: true, orderId: result.insertId, total };
   ```

6. **`order-service.ts:5-44` — [超长函数] `process` 函数体 39 行，超过 30 行上限**

   函数承担了验证、计算、持久化、通知、日志多项职责，违反单一职责原则。

   建议拆分为：
   - `calculateTotal(items: OrderItem[]): number` — 计算金额
   - `applyDiscount(total: number): number` — 折扣逻辑
   - `insertOrder(userId: string, total: number): Promise<number>` — 持久化
   - `notifyUser(email: string, total: number): Promise<void>` — 通知

7. **`order-service.ts:35-37` — [错误处理不完整] 主 catch 块仅 `console.log`**

   `catch (err) { console.log(err); return { success: false }; }` 没有抛出错误也没有使用结构化日志，调用方拿到 `{ success: false }` 后无法获知失败原因。

   建议：
   ```typescript
   } catch (error) {
     console.error('Failed to process order', { userId: order.userId, error });
     return { success: false, error: error instanceof Error ? error.message : 'Unknown error' };
   }
   ```

---

### Info（可改可不改）

1. **`order-service.ts:3` — [命名] 常量 `tax` 应使用 UPPER_SNAKE_CASE**

   `const tax = 0.08;` 作为模块级常量应遵循 `UPPER_SNAKE_CASE` 命名约定。

   建议：改为 `const TAX_RATE = 0.08;`

2. **`order-service.ts:16` — [魔法数字] `0.95` 和 `1000` 缺乏业务语义**

   `if (total > 1000) { total = total * 0.95; }` 中的 `1000` 和 `0.95` 是魔法数字，读者无法理解这是什么折扣规则。

   建议：
   ```typescript
   const DISCOUNT_THRESHOLD = 1000;
   const DISCOUNT_RATE = 0.95; // 5% off for orders over threshold

   if (total > DISCOUNT_THRESHOLD) {
     total = total * DISCOUNT_RATE;
   }
   ```

3. **`order-service.ts:46` — [注释与代码不一致] 注释 `// get data` 不准确**

   注释写 `get data` 但函数实际是过滤出价格大于 0 的有效商品。

   建议：删除该注释，改用更具语义的函数名 `getValidItems`。

4. **`order-service.ts:47` — [命名] 参数 `d` 和变量 `x` 是无意义的单字母命名**

   `getData(d: any)` 中 `d` 和 `filter((x: any) => ...)` 中 `x` 都无法传达含义。

   建议：
   ```typescript
   export function getValidItems(order: OrderRequest): OrderItem[] {
     return order.items.filter((item) => item.price > 0);
   }
   ```

5. **`order-service.ts:9` — [魔法字符串] `'pending'` 和 `'confirmed'` 应提取为枚举或常量**

   订单状态使用字符串字面量散落在代码中，后续新增状态容易出现拼写错误。

   建议：
   ```typescript
   enum OrderStatus {
     Pending = 'pending',
     Confirmed = 'confirmed',
   }
   ```

6. **`order-service.ts:43` — [返回值不一致] 函数可能返回对象或 `null`**

   正常路径返回 `{ success: true, ... }` 或 `{ success: false }`，异常路径返回 `null`，调用方需要同时检查 null 和 success 字段。

   建议：统一返回结构，不返回 `null`，始终返回包含 `success` 字段的对象。

---

### 审查总结

| 等级 | 数量 | 关键问题 |
|------|------|---------|
| Error | 5 | 硬编码凭据、SQL 注入、吞掉异常、any 类型滥用 |
| Warning | 7 | 过深嵌套(7层)、超长参数、超长函数、命名泛化、未使用参数 |
| Info | 6 | 魔法数字/字符串、命名风格、注释不准确、返回值不一致 |

**最高优先级**：修复 SQL 注入和硬编码凭据，这两项是安全漏洞，必须在合并前解决。
