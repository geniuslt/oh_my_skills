## Code Review 报告

**文件**: `order-service.ts`
**语言**: TypeScript
**审查类型**: 单文件审查

---

### Error（必须修复）

1. **`order-service.ts:24` — [硬编码凭据] Authorization header 中硬编码了 API Key**

   `'Bearer sk-test-key-abc123'` 直接写在代码中，一旦提交到版本控制将泄露凭据。

   修复：
   ```typescript
   const NOTIFICATION_API_KEY = process.env.NOTIFICATION_API_KEY;
   if (!NOTIFICATION_API_KEY) {
     throw new Error('Missing NOTIFICATION_API_KEY environment variable');
   }

   headers: {
     'Authorization': `Bearer ${NOTIFICATION_API_KEY}`,
     'Content-Type': 'application/json'
   }
   ```

2. **`order-service.ts:19` — [SQL 注入] 使用字符串模板拼接 SQL 语句**

   `VALUES ('${data.userId}', ${total}, 'confirmed')` 直接将用户输入拼入 SQL，攻击者可通过 `userId` 注入任意 SQL。

   修复：
   ```typescript
   const query = 'INSERT INTO orders (user_id, total, status) VALUES (?, ?, ?)';
   await db.query(query, [data.userId, total, 'confirmed']);
   ```

3. **`order-service.ts:28-29` — [吞掉异常] 通知发送失败时 catch 块为空**

   通知请求失败后完全静默，无法排查问题。

   修复：
   ```typescript
   } catch (error) {
     logger.warn('Failed to send order notification', {
       email: data.email,
       error,
     });
   }
   ```

4. **`order-service.ts:5` — [类型安全] 参数使用 `any` 类型**

   `data: any` 完全绕过了 TypeScript 的类型检查，失去了编译期错误防护。

   修复：
   ```typescript
   interface OrderItem {
     price: number;
     qty: number;
   }

   interface OrderData {
     items: OrderItem[];
     status: string;
     userId: string;
     email: string;
   }

   export async function processOrder(order: OrderData, options: ProcessOrderOptions): Promise<OrderResult> {
     // ...
   }
   ```

---

### Warning（建议修复）

1. **`order-service.ts:6-9` — [过深嵌套] 4 层 if 嵌套形成箭头形代码**

   `if (data)` > `if (data.items)` > `if (data.items.length > 0)` > `if (data.status === 'pending')` 嵌套 4 层，严重影响可读性。

   建议使用 Guard Clause 重构：
   ```typescript
   export async function processOrder(order: OrderData, options: ProcessOrderOptions): Promise<OrderResult | null> {
     if (!order?.items?.length) return null;
     if (order.status !== 'pending') return null;

     // 业务逻辑（无嵌套）...
   }
   ```

2. **`order-service.ts:5` — [超长参数列表] 函数有 5 个参数**

   `process(data, notify, retries, delay, verbose)` 有 5 个参数，超过 3 个上限，调用时难以记住参数顺序。

   建议引入参数对象：
   ```typescript
   interface ProcessOrderOptions {
     notify: boolean;
     retries: number;
     delay: number;
     verbose: boolean;
   }

   export async function processOrder(order: OrderData, options: ProcessOrderOptions): Promise<OrderResult | null> {
     // ...
   }
   ```

3. **`order-service.ts:16` — [魔法数字] 硬编码折扣阈值 `1000` 和折扣率 `0.95`**

   `total > 1000` 和 `total * 0.95` 缺乏业务语义，维护者无法理解这些数字的含义。

   建议：
   ```typescript
   const BULK_ORDER_THRESHOLD = 1000;
   const BULK_DISCOUNT_RATE = 0.05;

   if (total > BULK_ORDER_THRESHOLD) {
     total = total * (1 - BULK_DISCOUNT_RATE);
   }
   ```

4. **`order-service.ts:3` — [魔法数字] 税率常量命名不清晰**

   `const tax = 0.08;` 命名过于简短且不符合常量命名规范。

   建议：
   ```typescript
   const TAX_RATE = 0.08;
   ```

5. **`order-service.ts:5` — [超长函数] `process` 函数承担了过多职责**

   该函数同时承担：输入校验、计算总价、应用折扣、计算税费、数据库写入、发送通知、日志输出。应拆分为多个语义清晰的子函数。

   建议：
   ```typescript
   function calculateOrderTotal(items: OrderItem[]): number {
     return items.reduce((sum, item) => sum + item.price * item.qty, 0);
   }

   function applyTax(amount: number, taxRate: number): number {
     return amount + amount * taxRate;
   }

   function applyBulkDiscount(total: number): number {
     if (total > BULK_ORDER_THRESHOLD) {
       return total * (1 - BULK_DISCOUNT_RATE);
     }
     return total;
   }
   ```

6. **`order-service.ts:34` — [魔法数字] 返回值中硬编码 `orderId: 123`**

   `orderId: 123` 显然应该是数据库插入后返回的真实 ID，而非硬编码。

   建议：
   ```typescript
   const result = await db.query(query, [order.userId, total, 'confirmed']);
   return { success: true, orderId: result.insertId, total };
   ```

7. **`order-service.ts:35-37` — [错误处理] 外层 catch 只用 console.log 记录错误**

   数据库写入失败是严重错误，仅 `console.log(err)` 不够。应使用结构化日志并包含上下文信息。

   建议：
   ```typescript
   } catch (error) {
     logger.error('Failed to create order', {
       userId: order.userId,
       total,
       error,
     });
     return { success: false, error: 'Order creation failed' };
   }
   ```

---

### Info（可改可不改）

1. **`order-service.ts:5` — [命名] 函数名 `process` 过于泛化**

   `process` 没有传达任何业务语义。

   建议改为 `processOrder` 或 `createOrder`。

2. **`order-service.ts:47` — [命名] 函数名 `getData` 和参数名 `d` 过于泛化**

   `getData(d: any)` 三处问题：函数名无意义、参数名是单字母、参数类型是 `any`。

   建议：
   ```typescript
   export function filterValidItems(order: OrderData): OrderItem[] {
     return order.items.filter((item) => item.price > 0);
   }
   ```

3. **`order-service.ts:48` — [命名] 回调参数 `x` 是单字母变量**

   `.filter((x: any) => ...)` 中 `x` 缺乏语义。

   建议改为 `item`：`.filter((item: OrderItem) => item.price > 0)`

4. **`order-service.ts:46` — [注释] `// get data` 注释是噪音**

   注释仅重复了函数名，没有额外价值。应删除或改为解释 Why（例如为什么只过滤 price > 0 的项目）。

5. **`order-service.ts:9` — [魔法字符串] `'pending'` 和 `'confirmed'` 应提取为枚举或常量**

   建议：
   ```typescript
   enum OrderStatus {
     Pending = 'pending',
     Confirmed = 'confirmed',
   }
   ```

---

### 问题汇总

| 等级 | 数量 | 关键问题 |
|------|------|---------|
| Error | 4 | 硬编码凭据、SQL 注入、吞掉异常、缺少类型定义 |
| Warning | 7 | 过深嵌套、超长参数、魔法数字、超长函数、硬编码 ID、错误处理不足 |
| Info | 5 | 命名泛化、噪音注释、魔法字符串 |

**总体评价**: 该文件存在多个 Critical 级别的安全隐患（SQL 注入、凭据泄露），必须在合并前修复。代码结构上存在典型的「箭头形」嵌套和职责过重的单体函数，建议按上述方案拆分重构。类型安全方面，大量使用 `any` 完全放弃了 TypeScript 的优势，应定义明确的接口类型。
