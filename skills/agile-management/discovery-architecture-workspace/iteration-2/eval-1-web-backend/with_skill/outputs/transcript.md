# Architecture Design Transcript — E-Commerce Backend

**Skill**: oms-discovery-architecture-web
**Date**: 2026-03-24
**Project**: Node.js + PostgreSQL E-Commerce Backend Service
**PRD Source**: `docs/1_prd/prd_ecommerce.md`

---

## Step 1: 加载产品上下文

### 1.1 阅读 PRD (`docs/1_prd/prd_ecommerce.md`)

**核心业务实体与关系：**

| 实体 | 说明 | 核心关系 |
|------|------|----------|
| User | 消费者与管理员 | 1 → N Address, 1 → N Order, 1 → 1 Cart |
| Product | 商品 SKU | N → 1 Category, 1 → N CartItem, 1 → N OrderItem |
| Category | 商品分类（支持层级） | 自引用父子关系 |
| Cart | 购物车（每用户唯一） | 1 → N CartItem |
| CartItem | 购物车条目 | N → 1 Product |
| Order | 订单主表 | 1 → N OrderItem, N → 1 User, 1 → 1 Payment |
| OrderItem | 订单明细（快照） | N → 1 Product |
| Payment | 支付记录 | N → 1 Order |
| Address | 收货地址 | N → 1 User |

**数据流向（读写路径）：**

- **商品浏览（读 heavy）**: 首页推荐 → 分类筛选 → 商品详情 → 库存查询
- **购物车（读写 balanced）**: 加购 → 改数量 → 删商品 → 查购物车
- **下单（写 heavy + 事务）**: 购物车结算 → 创建订单 + 扣库存 + 清购物车（需事务保证）
- **支付（写 + 外部调用）**: 发起支付 → 支付回调 → 更新订单状态
- **用户管理（读写 balanced）**: 注册 → 登录 → 个人信息 → 地址管理

**非功能性需求：**

- **性能**: 商品列表接口 p95 < 200ms；库存扣减支持乐观锁防超卖
- **安全**: 密码 bcrypt 存储；API 认证 + 鉴权；SQL 注入/XSS 防护
- **可扩展性**: 支付渠道可插拔；商品属性可扩展；未来可拆微服务

### 1.2 浏览 WBS (`docs/master/TASK_BOARD.md`)

PM 粗略任务拆解包含：
- P0: 用户注册/登录、商品 CRUD、购物车、下单流程
- P1: 支付集成、订单状态流转
- P2: 商品搜索、订单导出、数据统计

---

## Step 2: 探测技术栈与选型确认

### 2.1 信号文件探测

| 信号文件 | 探测结果 |
|----------|---------|
| `package.json` | 存在 — Node.js 项目 |
| `tsconfig.json` | 存在 — TypeScript 启用 |
| 框架 | NestJS（`@nestjs/core` in dependencies） |

**技术底座确认**: Node.js + TypeScript + NestJS

### 2.2 选型建议（附理由）

**数据库: PostgreSQL 14+**
- 理由: 电商核心域（用户-商品-订单-支付）是强关联关系模型，需要事务 ACID 保证（下单 = 扣库存 + 创建订单 + 清购物车）。PostgreSQL 的 `DECIMAL` 精度、行级锁、丰富索引类型（GIN for 全文搜索）均为电商场景优选。
- 备选对比: MySQL 可行但 JSON 操作和高级索引弱于 PG；MongoDB 不适合强关联+事务场景。

**ORM / 数据层: Prisma**
- 理由: TypeScript 原生类型安全，Schema-first 设计与 Migration 工具链成熟。生成的 Client 有完整类型推导，与 NestJS 集成顺畅。
- 备选对比: TypeORM 装饰器风格类型推导较弱，Active Record 模式不利于分层解耦；MikroORM 社区规模偏小。

**认证方案: JWT Access Token + Refresh Token**
- 理由: 前后端分离架构，无状态认证降低服务端存储压力。Access Token 短有效期（15min），Refresh Token 长有效期（7d）存数据库，支持主动失效。
- 备选对比: Session 方案需要服务端存储，水平扩展需 Redis 共享；OAuth2 适合第三方登录但作为基础认证过重。

**缓存策略: Redis（按需引入）**
- 理由: 初期 P0 阶段暂不引入，依靠 PostgreSQL 查询优化+合理索引。P1 阶段引入 Redis 用于：商品列表热数据缓存（TTL 5min）、用户登录频率限制（Rate Limiting）、购物车临时存储（游客场景）。
- 理由不提前引入: 避免过早复杂化，YAGNI 原则。

---

### CHECKPOINT 1 — 技术底座探测结果和选型建议

> **暂停等待用户确认。**
>
> 以上技术选型是否认可？如需调整（如换 TypeORM、加 Redis 到 P0），请在此指出。

**[模拟用户确认]**: 选型 OK，继续。

---

## Step 3: 数据库 Schema 与核心架构设计

### 3.1 数据库 Schema 设计

> 主键策略: 全局统一使用 UUID（分布式友好，避免自增 ID 信息泄露）

---

#### 表: users — 用户账户

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| email | VARCHAR(255) | UNIQUE, NOT NULL | 登录邮箱 |
| password_hash | VARCHAR(255) | NOT NULL | bcrypt 哈希 |
| nickname | VARCHAR(100) | NOT NULL | 昵称 |
| phone | VARCHAR(20) | UNIQUE, NULLABLE | 手机号 |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'customer' | 枚举: customer, admin |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'active' | 枚举: active, disabled |
| last_login_at | TIMESTAMP | NULLABLE | 最后登录时间 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |
| deleted_at | TIMESTAMP | NULLABLE | 软删除标记 |

**索引策略:**
- `idx_users_email`: UNIQUE — 登录查询
- `idx_users_phone`: UNIQUE — 手机号查询（WHERE phone IS NOT NULL）
- `idx_users_deleted_at`: 过滤已删除用户

---

#### 表: addresses — 收货地址

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| user_id | UUID | FK → users.id, NOT NULL | 所属用户 |
| label | VARCHAR(50) | NOT NULL | 标签: 家、公司 |
| recipient_name | VARCHAR(100) | NOT NULL | 收件人姓名 |
| phone | VARCHAR(20) | NOT NULL | 收件人电话 |
| province | VARCHAR(50) | NOT NULL | 省 |
| city | VARCHAR(50) | NOT NULL | 市 |
| district | VARCHAR(50) | NOT NULL | 区 |
| street | VARCHAR(255) | NOT NULL | 详细地址 |
| postal_code | VARCHAR(10) | NULLABLE | 邮编 |
| is_default | BOOLEAN | NOT NULL, DEFAULT false | 是否默认地址 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:** addresses.user_id → users.id (多对一)

**索引策略:**
- `idx_addresses_user_id`: 查询用户的所有地址

---

#### 表: categories — 商品分类

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| name | VARCHAR(100) | NOT NULL | 分类名 |
| slug | VARCHAR(100) | UNIQUE, NOT NULL | URL-safe 标识 |
| parent_id | UUID | FK → categories.id, NULLABLE | 父分类（支持层级） |
| sort_order | INT | NOT NULL, DEFAULT 0 | 排序权重 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:** categories.parent_id → categories.id (自引用, 多对一)

**索引策略:**
- `idx_categories_slug`: UNIQUE — URL 路由查询
- `idx_categories_parent_id`: 子分类查询

---

#### 表: products — 商品

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| title | VARCHAR(255) | NOT NULL | 商品标题 |
| description | TEXT | NULLABLE | 商品描述 |
| price | DECIMAL(10,2) | NOT NULL, CHECK(price >= 0) | 单价（元） |
| compare_at_price | DECIMAL(10,2) | NULLABLE | 原价（划线价） |
| stock | INT | NOT NULL, DEFAULT 0, CHECK(stock >= 0) | 库存数量 |
| category_id | UUID | FK → categories.id, NULLABLE | 所属分类 |
| images | JSONB | NOT NULL, DEFAULT '[]' | 图片 URL 列表 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'draft' | 枚举: draft, active, archived |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |
| deleted_at | TIMESTAMP | NULLABLE | 软删除标记 |

**关系:** products.category_id → categories.id (多对一)

**索引策略:**
- `idx_products_category_id`: 分类筛选
- `idx_products_status`: 状态过滤
- `idx_products_price`: 价格排序/范围查询
- `idx_products_created_at`: 最新商品排序
- `idx_products_deleted_at`: 过滤已删除商品

**设计决策 — images 用 JSONB:**
图片列表是非结构化、无需独立查询的附属数据，用 JSONB 存储避免多余 JOIN。若未来需要独立管理媒体资源再拆表。

---

#### 表: carts — 购物车

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| user_id | UUID | FK → users.id, UNIQUE, NOT NULL | 用户（一对一） |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:** carts.user_id → users.id (一对一, UNIQUE 约束)

**索引策略:**
- `idx_carts_user_id`: UNIQUE — 按用户查购物车

---

#### 表: cart_items — 购物车条目

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| cart_id | UUID | FK → carts.id, NOT NULL | 所属购物车 |
| product_id | UUID | FK → products.id, NOT NULL | 商品 |
| quantity | INT | NOT NULL, CHECK(quantity > 0) | 数量 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:**
- cart_items.cart_id → carts.id (多对一)
- cart_items.product_id → products.id (多对一)

**索引策略:**
- `idx_cart_items_cart_id`: 查询购物车内所有条目
- `uidx_cart_items_cart_product`: UNIQUE(cart_id, product_id) — 同商品不重复

---

#### 表: orders — 订单

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_no | VARCHAR(32) | UNIQUE, NOT NULL | 业务订单号（如 ORD-20260324-XXXX） |
| user_id | UUID | FK → users.id, NOT NULL | 下单用户 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' | 枚举: pending, paid, shipped, delivered, cancelled, refunded |
| total_amount | DECIMAL(10,2) | NOT NULL | 订单总金额 |
| shipping_address | JSONB | NOT NULL | 收货地址快照 |
| note | TEXT | NULLABLE | 买家备注 |
| paid_at | TIMESTAMP | NULLABLE | 支付时间 |
| shipped_at | TIMESTAMP | NULLABLE | 发货时间 |
| delivered_at | TIMESTAMP | NULLABLE | 签收时间 |
| cancelled_at | TIMESTAMP | NULLABLE | 取消时间 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:** orders.user_id → users.id (多对一)

**设计决策 — shipping_address 用 JSONB:**
下单时对地址做快照，避免用户后续修改地址影响历史订单。

**索引策略:**
- `idx_orders_order_no`: UNIQUE — 按订单号查询
- `idx_orders_user_id`: 查询用户的所有订单
- `idx_orders_status`: 按状态过滤
- `idx_orders_created_at`: 时间排序

---

#### 表: order_items — 订单明细

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_id | UUID | FK → orders.id, NOT NULL | 所属订单 |
| product_id | UUID | FK → products.id, NOT NULL | 商品 |
| product_snapshot | JSONB | NOT NULL | 下单时商品快照（title, price, image） |
| quantity | INT | NOT NULL, CHECK(quantity > 0) | 数量 |
| unit_price | DECIMAL(10,2) | NOT NULL | 下单时单价 |
| subtotal | DECIMAL(10,2) | NOT NULL | 小计 = quantity * unit_price |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |

**关系:**
- order_items.order_id → orders.id (多对一, CASCADE DELETE)
- order_items.product_id → products.id (多对一)

**索引策略:**
- `idx_order_items_order_id`: 查询订单的所有明细

---

#### 表: payments — 支付记录

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_id | UUID | FK → orders.id, NOT NULL | 关联订单 |
| method | VARCHAR(30) | NOT NULL | 枚举: alipay, wechat_pay, credit_card |
| transaction_id | VARCHAR(128) | UNIQUE, NULLABLE | 第三方支付流水号 |
| amount | DECIMAL(10,2) | NOT NULL | 支付金额 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' | 枚举: pending, success, failed, refunded |
| paid_at | TIMESTAMP | NULLABLE | 实际支付时间 |
| raw_callback | JSONB | NULLABLE | 支付回调原始数据（调试用） |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**关系:** payments.order_id → orders.id (多对一)

**索引策略:**
- `idx_payments_order_id`: 按订单查支付记录
- `idx_payments_transaction_id`: UNIQUE — 按第三方流水号查询
- `idx_payments_status`: 对账时按状态过滤

---

### ER 关系总览

```
users 1 ── N addresses
users 1 ── 1 carts
users 1 ── N orders

carts 1 ── N cart_items
cart_items N ── 1 products

categories (自引用 parent_id)
categories 1 ── N products

orders 1 ── N order_items
order_items N ── 1 products
orders 1 ── N payments
```

---

### 3.2 分层架构设计

```
Client (HTTP Request)
    ↓
Guard / Middleware (认证, 限流, CORS, 日志)
    ↓
Controller (路由映射, 入参校验 via class-validator, 响应格式化)
    ↓ DTO
Service (业务逻辑, 事务编排, 外部服务调用)
    ↓ Entity / Prisma Model
Repository / Prisma Client (数据访问, 查询构建)
    ↓ SQL
PostgreSQL
```

| 层 | 职责 | 禁忌 |
|---|------|------|
| Guard / Middleware | JWT 验证、角色鉴权、请求日志、限流、CORS | 不包含业务逻辑 |
| Controller | 入参校验（class-validator + class-transformer）、HTTP 状态码、响应 DTO 格式化 | 不包含业务逻辑，不直接调用 Prisma |
| Service | 业务规则（库存扣减、订单状态机、价格计算）、事务管理（Prisma $transaction）、跨模块编排 | 不直接操作 HTTP Request/Response |
| Repository (Prisma) | 数据 CRUD、查询构建、分页 | 不包含业务规则 |

**通用中间件清单:**

| 中间件 | 是否 P0 | 说明 |
|--------|---------|------|
| JwtAuthGuard | P0 | JWT 令牌验证 |
| RolesGuard | P0 | 基于角色的访问控制（customer / admin） |
| RequestLoggerInterceptor | P0 | 请求日志（method, path, duration, status） |
| GlobalExceptionFilter | P0 | 统一异常捕获，返回标准错误结构 |
| ValidationPipe | P0 | class-validator 入参校验 |
| ThrottlerGuard | P1 | 请求限流（依赖 @nestjs/throttler） |
| CorsMiddleware | P0 | CORS 跨域配置 |

**项目目录结构建议 (NestJS):**

```
src/
├── common/              # 共享模块
│   ├── decorators/       # 自定义装饰器（CurrentUser 等）
│   ├── dto/              # 通用 DTO（分页、响应包装）
│   ├── filters/          # 全局异常过滤器
│   ├── guards/           # 认证/鉴权守卫
│   ├── interceptors/     # 日志、响应格式化拦截器
│   └── pipes/            # 自定义管道
├── modules/
│   ├── auth/             # 认证模块（登录、注册、Token 刷新）
│   ├── users/            # 用户模块
│   ├── products/         # 商品模块
│   ├── categories/       # 分类模块
│   ├── carts/            # 购物车模块
│   ├── orders/           # 订单模块
│   └── payments/         # 支付模块
├── prisma/               # Prisma 相关
│   ├── schema.prisma
│   └── migrations/
├── app.module.ts
└── main.ts
```

---

### CHECKPOINT 2 — Schema 设计和架构骨架

> **暂停等待用户确认。**
>
> 请审阅以上 9 张表的 Schema 设计和分层架构方案。重点关注：
> 1. 表结构和字段是否覆盖业务需求？
> 2. 主键 UUID 策略是否接受？
> 3. 分层职责划分是否清晰？

**[模拟用户确认]**: Schema 和架构方案 OK，继续 API 设计。

---

## Step 4: API 接口契约

### 统一响应格式

**成功响应:**
```json
{
  "data": { ... },
  "meta": { "page": 1, "limit": 20, "total": 156 }
}
```

**错误响应:**
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "邮箱格式不正确",
    "details": [
      { "field": "email", "message": "must be a valid email" }
    ]
  }
}
```

**通用错误码:**

| HTTP Status | Code | 场景 |
|------------|------|------|
| 400 | VALIDATION_ERROR | 入参校验失败 |
| 401 | UNAUTHORIZED | 未登录或 Token 过期 |
| 403 | FORBIDDEN | 无权限 |
| 404 | NOT_FOUND | 资源不存在 |
| 409 | CONFLICT | 资源冲突（如邮箱已注册） |
| 422 | BUSINESS_ERROR | 业务规则失败（如库存不足） |
| 429 | RATE_LIMITED | 请求频率超限 |
| 500 | INTERNAL_ERROR | 服务端异常 |

---

### 4.1 认证模块 (Auth)

#### [POST] /api/v1/auth/register
用途: 用户注册
认证: 不需要

Request:
- Body:
```json
{
  "email": "string — 登录邮箱 (required)",
  "password": "string — 密码, 8-64字符 (required)",
  "nickname": "string — 昵称 (required)",
  "phone": "string — 手机号 (optional)"
}
```

Response 201:
```json
{
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "nickname": "张三",
    "role": "customer",
    "created_at": "2026-03-24T10:00:00Z"
  }
}
```

Error 409:
```json
{ "error": { "code": "CONFLICT", "message": "该邮箱已注册" } }
```

---

#### [POST] /api/v1/auth/login
用途: 用户登录，获取 Token
认证: 不需要

Request:
- Body:
```json
{
  "email": "string — 登录邮箱 (required)",
  "password": "string — 密码 (required)"
}
```

Response 200:
```json
{
  "data": {
    "access_token": "jwt-string",
    "refresh_token": "jwt-string",
    "expires_in": 900
  }
}
```

Error 401:
```json
{ "error": { "code": "UNAUTHORIZED", "message": "邮箱或密码错误" } }
```

---

#### [POST] /api/v1/auth/refresh
用途: 刷新 Access Token
认证: 不需要（Refresh Token 在 Body 中）

Request:
- Body:
```json
{
  "refresh_token": "string — Refresh Token (required)"
}
```

Response 200:
```json
{
  "data": {
    "access_token": "new-jwt-string",
    "expires_in": 900
  }
}
```

---

### 4.2 用户模块 (Users)

#### [GET] /api/v1/users/me
用途: 获取当前用户信息
认证: 需要

Response 200:
```json
{
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "nickname": "张三",
    "phone": "13800138000",
    "role": "customer",
    "created_at": "2026-03-24T10:00:00Z"
  }
}
```

---

#### [PATCH] /api/v1/users/me
用途: 更新当前用户信息
认证: 需要

Request:
- Body:
```json
{
  "nickname": "string — 昵称 (optional)",
  "phone": "string — 手机号 (optional)"
}
```

Response 200: 同 GET /users/me 格式

---

### 4.3 地址模块 (Addresses)

#### [GET] /api/v1/users/me/addresses
用途: 获取当前用户的所有收货地址
认证: 需要

Response 200:
```json
{
  "data": [
    {
      "id": "uuid",
      "label": "家",
      "recipient_name": "张三",
      "phone": "13800138000",
      "province": "浙江省",
      "city": "杭州市",
      "district": "西湖区",
      "street": "文三路 123 号",
      "postal_code": "310000",
      "is_default": true
    }
  ]
}
```

---

#### [POST] /api/v1/users/me/addresses
用途: 新增收货地址
认证: 需要

Request:
- Body:
```json
{
  "label": "string (required)",
  "recipient_name": "string (required)",
  "phone": "string (required)",
  "province": "string (required)",
  "city": "string (required)",
  "district": "string (required)",
  "street": "string (required)",
  "postal_code": "string (optional)",
  "is_default": "boolean (optional, default false)"
}
```

Response 201: 同单个地址格式

---

#### [PUT] /api/v1/users/me/addresses/:id
用途: 更新收货地址（幂等）
认证: 需要

Request:
- Path Params: `{ id: UUID }`
- Body: 同 POST 格式

Response 200: 同单个地址格式

---

#### [DELETE] /api/v1/users/me/addresses/:id
用途: 删除收货地址（幂等）
认证: 需要

Request:
- Path Params: `{ id: UUID }`

Response 204: No Content

---

### 4.4 分类模块 (Categories)

#### [GET] /api/v1/categories
用途: 获取分类树
认证: 不需要

Query Params: `{ parent_id?: UUID }`

Response 200:
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "电子产品",
      "slug": "electronics",
      "parent_id": null,
      "sort_order": 1,
      "children": [
        { "id": "uuid", "name": "手机", "slug": "phones", "parent_id": "uuid", "sort_order": 1 }
      ]
    }
  ]
}
```

---

#### [POST] /api/v1/categories
用途: 创建分类（管理员）
认证: 需要 (role: admin)

Request:
- Body:
```json
{
  "name": "string (required)",
  "slug": "string (required)",
  "parent_id": "UUID (optional)",
  "sort_order": "number (optional, default 0)"
}
```

Response 201: 同单个分类格式

---

### 4.5 商品模块 (Products)

#### [GET] /api/v1/products
用途: 商品列表（分页、筛选、排序）
认证: 不需要

Query Params:
```
{
  page?: number (default 1),
  limit?: number (default 20, max 100),
  category_id?: UUID,
  status?: "active",
  price_min?: number,
  price_max?: number,
  sort?: string (default "-created_at", 可选: "price", "-price", "created_at", "-created_at"),
  keyword?: string (标题模糊搜索)
}
```

Response 200:
```json
{
  "data": [
    {
      "id": "uuid",
      "title": "iPhone 16 Pro",
      "price": 8999.00,
      "compare_at_price": 9999.00,
      "stock": 150,
      "category_id": "uuid",
      "images": ["https://cdn.example.com/img1.jpg"],
      "status": "active",
      "created_at": "2026-03-24T10:00:00Z"
    }
  ],
  "meta": { "page": 1, "limit": 20, "total": 156 }
}
```

---

#### [GET] /api/v1/products/:id
用途: 商品详情
认证: 不需要

Request:
- Path Params: `{ id: UUID }`

Response 200:
```json
{
  "data": {
    "id": "uuid",
    "title": "iPhone 16 Pro",
    "description": "最新款 iPhone...",
    "price": 8999.00,
    "compare_at_price": 9999.00,
    "stock": 150,
    "category": { "id": "uuid", "name": "手机", "slug": "phones" },
    "images": ["https://cdn.example.com/img1.jpg", "https://cdn.example.com/img2.jpg"],
    "status": "active",
    "created_at": "2026-03-24T10:00:00Z",
    "updated_at": "2026-03-24T10:00:00Z"
  }
}
```

---

#### [POST] /api/v1/products
用途: 创建商品（管理员）
认证: 需要 (role: admin)

Request:
- Body:
```json
{
  "title": "string (required)",
  "description": "string (optional)",
  "price": "number (required, >= 0)",
  "compare_at_price": "number (optional)",
  "stock": "number (required, >= 0)",
  "category_id": "UUID (optional)",
  "images": "string[] (optional)",
  "status": "string (optional, default 'draft')"
}
```

Response 201: 同商品详情格式

---

#### [PUT] /api/v1/products/:id
用途: 更新商品（管理员, 幂等）
认证: 需要 (role: admin)

Request:
- Path Params: `{ id: UUID }`
- Body: 同 POST 格式（全量覆盖）

Response 200: 同商品详情格式

---

#### [DELETE] /api/v1/products/:id
用途: 删除商品（管理员, 软删除, 幂等）
认证: 需要 (role: admin)

Request:
- Path Params: `{ id: UUID }`

Response 204: No Content

---

### 4.6 购物车模块 (Carts)

#### [GET] /api/v1/cart
用途: 获取当前用户购物车
认证: 需要

Response 200:
```json
{
  "data": {
    "id": "uuid",
    "items": [
      {
        "id": "uuid",
        "product": {
          "id": "uuid",
          "title": "iPhone 16 Pro",
          "price": 8999.00,
          "stock": 150,
          "image": "https://cdn.example.com/img1.jpg"
        },
        "quantity": 2,
        "subtotal": 17998.00
      }
    ],
    "total_amount": 17998.00,
    "total_items": 1
  }
}
```

---

#### [POST] /api/v1/cart/items
用途: 添加商品到购物车（已存在则增加数量）
认证: 需要

Request:
- Body:
```json
{
  "product_id": "UUID (required)",
  "quantity": "number (required, >= 1)"
}
```

Response 200: 同 GET /cart 格式

Error 422:
```json
{ "error": { "code": "BUSINESS_ERROR", "message": "库存不足" } }
```

---

#### [PATCH] /api/v1/cart/items/:itemId
用途: 修改购物车条目数量
认证: 需要

Request:
- Path Params: `{ itemId: UUID }`
- Body:
```json
{
  "quantity": "number (required, >= 1)"
}
```

Response 200: 同 GET /cart 格式

---

#### [DELETE] /api/v1/cart/items/:itemId
用途: 删除购物车条目（幂等）
认证: 需要

Request:
- Path Params: `{ itemId: UUID }`

Response 204: No Content

---

#### [DELETE] /api/v1/cart
用途: 清空购物车（幂等）
认证: 需要

Response 204: No Content

---

### 4.7 订单模块 (Orders)

#### [POST] /api/v1/orders
用途: 从购物车创建订单（事务: 校验库存 → 扣库存 → 创建订单 → 清购物车）
认证: 需要

Request:
- Body:
```json
{
  "address_id": "UUID — 收货地址 (required)",
  "note": "string — 买家备注 (optional)"
}
```

Response 201:
```json
{
  "data": {
    "id": "uuid",
    "order_no": "ORD-20260324-A1B2",
    "status": "pending",
    "total_amount": 17998.00,
    "items": [
      {
        "product_snapshot": { "title": "iPhone 16 Pro", "price": 8999.00 },
        "quantity": 2,
        "unit_price": 8999.00,
        "subtotal": 17998.00
      }
    ],
    "shipping_address": { "recipient_name": "张三", "phone": "13800138000", "...": "..." },
    "created_at": "2026-03-24T10:30:00Z"
  }
}
```

Error 422:
```json
{ "error": { "code": "BUSINESS_ERROR", "message": "商品 'iPhone 16 Pro' 库存不足，当前库存 2，请求数量 5" } }
```

**关键事务逻辑:**
```
BEGIN TRANSACTION
  1. 获取购物车条目 + 锁定相关商品行 (SELECT ... FOR UPDATE)
  2. 逐条校验库存 >= 请求数量
  3. 扣减库存 (UPDATE products SET stock = stock - quantity)
  4. 快照地址 + 商品信息
  5. 创建 orders + order_items
  6. 清空 cart_items
COMMIT
```

---

#### [GET] /api/v1/orders
用途: 查询当前用户的订单列表
认证: 需要

Query Params:
```
{
  page?: number (default 1),
  limit?: number (default 20),
  status?: "pending" | "paid" | "shipped" | "delivered" | "cancelled",
  sort?: string (default "-created_at")
}
```

Response 200:
```json
{
  "data": [
    {
      "id": "uuid",
      "order_no": "ORD-20260324-A1B2",
      "status": "pending",
      "total_amount": 17998.00,
      "items_count": 2,
      "created_at": "2026-03-24T10:30:00Z"
    }
  ],
  "meta": { "page": 1, "limit": 20, "total": 5 }
}
```

---

#### [GET] /api/v1/orders/:id
用途: 订单详情
认证: 需要（只能查自己的订单，admin 可查所有）

Request:
- Path Params: `{ id: UUID }`

Response 200: 同 POST 创建订单的返回格式（含完整 items 和 shipping_address）

---

#### [POST] /api/v1/orders/:id/cancel
用途: 取消订单（仅 pending 状态可取消，恢复库存）
认证: 需要

Request:
- Path Params: `{ id: UUID }`

Response 200:
```json
{
  "data": { "id": "uuid", "order_no": "ORD-20260324-A1B2", "status": "cancelled", "cancelled_at": "2026-03-24T11:00:00Z" }
}
```

Error 422:
```json
{ "error": { "code": "BUSINESS_ERROR", "message": "订单已支付，无法取消" } }
```

---

### 4.8 支付模块 (Payments)

#### [POST] /api/v1/orders/:id/pay
用途: 发起支付（创建支付记录，返回第三方支付参数）
认证: 需要

Request:
- Path Params: `{ id: UUID }`
- Body:
```json
{
  "method": "string — 支付方式: alipay | wechat_pay | credit_card (required)"
}
```

Response 200:
```json
{
  "data": {
    "payment_id": "uuid",
    "method": "alipay",
    "amount": 17998.00,
    "pay_url": "https://pay.alipay.com/...",
    "expires_at": "2026-03-24T11:00:00Z"
  }
}
```

Error 422:
```json
{ "error": { "code": "BUSINESS_ERROR", "message": "订单状态不允许支付" } }
```

---

#### [POST] /api/v1/payments/callback/:method
用途: 第三方支付回调（验签 → 更新支付状态 → 更新订单状态）
认证: 不需要（第三方回调，使用签名验证）

Request:
- Path Params: `{ method: "alipay" | "wechat_pay" }`
- Body: 第三方回调原始数据

Response 200: `"success"` (按各支付渠道要求返回)

**关键逻辑:**
```
1. 验证回调签名
2. 根据 transaction_id 查找 payment 记录
3. 幂等检查（已处理则跳过）
4. 更新 payment.status = 'success', payment.paid_at
5. 更新 order.status = 'paid', order.paid_at
6. 记录 raw_callback
```

---

### 4.9 管理端接口 (Admin)

#### [GET] /api/v1/admin/orders
用途: 管理员查询所有订单
认证: 需要 (role: admin)

Query Params: 同 GET /orders，额外支持 `user_id?: UUID`

---

#### [POST] /api/v1/admin/orders/:id/ship
用途: 管理员标记发货
认证: 需要 (role: admin)

Request:
- Path Params: `{ id: UUID }`

Response 200:
```json
{
  "data": { "id": "uuid", "order_no": "ORD-20260324-A1B2", "status": "shipped", "shipped_at": "2026-03-25T09:00:00Z" }
}
```

---

### API 接口汇总表

| 模块 | Method | 路径 | 认证 | 优先级 |
|------|--------|------|------|--------|
| Auth | POST | /api/v1/auth/register | No | P0 |
| Auth | POST | /api/v1/auth/login | No | P0 |
| Auth | POST | /api/v1/auth/refresh | No | P0 |
| Users | GET | /api/v1/users/me | Yes | P0 |
| Users | PATCH | /api/v1/users/me | Yes | P0 |
| Addresses | GET | /api/v1/users/me/addresses | Yes | P0 |
| Addresses | POST | /api/v1/users/me/addresses | Yes | P0 |
| Addresses | PUT | /api/v1/users/me/addresses/:id | Yes | P0 |
| Addresses | DELETE | /api/v1/users/me/addresses/:id | Yes | P0 |
| Categories | GET | /api/v1/categories | No | P0 |
| Categories | POST | /api/v1/categories | Admin | P0 |
| Products | GET | /api/v1/products | No | P0 |
| Products | GET | /api/v1/products/:id | No | P0 |
| Products | POST | /api/v1/products | Admin | P0 |
| Products | PUT | /api/v1/products/:id | Admin | P0 |
| Products | DELETE | /api/v1/products/:id | Admin | P0 |
| Cart | GET | /api/v1/cart | Yes | P0 |
| Cart | POST | /api/v1/cart/items | Yes | P0 |
| Cart | PATCH | /api/v1/cart/items/:itemId | Yes | P0 |
| Cart | DELETE | /api/v1/cart/items/:itemId | Yes | P0 |
| Cart | DELETE | /api/v1/cart | Yes | P0 |
| Orders | POST | /api/v1/orders | Yes | P0 |
| Orders | GET | /api/v1/orders | Yes | P0 |
| Orders | GET | /api/v1/orders/:id | Yes | P0 |
| Orders | POST | /api/v1/orders/:id/cancel | Yes | P0 |
| Payments | POST | /api/v1/orders/:id/pay | Yes | P1 |
| Payments | POST | /api/v1/payments/callback/:method | No (签名) | P1 |
| Admin | GET | /api/v1/admin/orders | Admin | P1 |
| Admin | POST | /api/v1/admin/orders/:id/ship | Admin | P1 |

---

### CHECKPOINT 3 — 完整 API 契约

> **暂停等待用户确认。**
>
> 以上 API 契约共 29 个接口，覆盖用户认证、商品管理、购物车、订单、支付五大模块。请审阅：
> 1. 接口是否遗漏关键业务场景？
> 2. 请求/响应结构是否合理？
> 3. 错误码和状态码是否统一？

**[模拟用户确认]**: API 契约 OK，继续归档和任务拆解。

---

## Step 5: 归档与任务拆解

### 5.1 文档归档路径

| 文档 | 输出路径 | 说明 |
|------|---------|------|
| 架构设计 | `docs/2_architecture/architecture.md` | 技术选型、分层架构、目录结构、中间件清单 |
| 数据模型 | `docs/2_architecture/data_models.md` | 全部 Schema 定义、ER 关系、索引策略 |
| API 契约 | `docs/specs/api_specs.md` | 全部 API 接口定义、请求响应格式、错误码 |

### 5.2 任务拆解 (TASK_BOARD 细化)

#### Phase 0: 基建 (Sprint 0)

| 任务 ID | 任务 | 依赖 | 估时 |
|---------|------|------|------|
| T-001 | NestJS 项目脚手架初始化 + 目录结构 | — | 2h |
| T-002 | Prisma 集成 + schema.prisma 编写 | T-001 | 3h |
| T-003 | 数据库 Migration（全部表） | T-002 | 2h |
| T-004 | 全局异常过滤器 + 响应格式化拦截器 | T-001 | 2h |
| T-005 | JWT 认证模块（Guard + Strategy） | T-001 | 3h |
| T-006 | 角色鉴权 Guard | T-005 | 1h |
| T-007 | 请求日志中间件 | T-001 | 1h |
| T-008 | ValidationPipe + class-validator 配置 | T-001 | 1h |

#### Phase 1: 核心业务 (Sprint 1)

| 任务 ID | 任务 | 依赖 | 估时 |
|---------|------|------|------|
| T-101 | Auth 模块: 注册/登录/刷新 Token | T-003, T-005 | 4h |
| T-102 | Users 模块: 个人信息 CRUD | T-101 | 2h |
| T-103 | Addresses 模块: 地址 CRUD | T-101 | 2h |
| T-104 | Categories 模块: 分类 CRUD | T-003, T-006 | 2h |
| T-105 | Products 模块: 商品 CRUD + 列表筛选分页 | T-003, T-006 | 5h |
| T-106 | Cart 模块: 购物车全套操作 | T-105 | 4h |
| T-107 | Orders 模块: 下单事务 + 订单查询 + 取消 | T-106, T-103 | 6h |

#### Phase 2: 支付与管理 (Sprint 2)

| 任务 ID | 任务 | 依赖 | 估时 |
|---------|------|------|------|
| T-201 | Payments 模块: 发起支付 + 回调处理 | T-107 | 5h |
| T-202 | Admin 订单管理 + 发货 | T-107 | 3h |
| T-203 | 请求限流（ThrottlerGuard） | T-001 | 1h |
| T-204 | 集成测试（核心下单流程） | T-107 | 4h |

#### 技术风险标注

| 风险 | 影响 | 缓解措施 |
|------|------|---------|
| 下单并发扣库存 | 超卖 | SELECT FOR UPDATE 行锁 + CHECK(stock >= 0) 约束双保险 |
| 支付回调幂等性 | 重复处理 | 基于 transaction_id 唯一索引 + 状态机校验 |
| JWT 泄露 | 账户安全 | Access Token 短有效期(15min) + Refresh Token 绑定设备指纹 |

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## 设计决策摘要

| 决策 | 选择 | 理由 |
|------|------|------|
| 数据库 | PostgreSQL 14+ | 强关联关系模型 + ACID 事务 + DECIMAL 精度 + GIN 索引 |
| ORM | Prisma | TypeScript 原生类型安全 + Migration 成熟 + Schema-first |
| 认证 | JWT Access + Refresh | 无状态、前后端分离友好、支持主动失效 |
| 主键 | UUID | 分布式友好、避免 ID 信息泄露 |
| 软删除 | deleted_at nullable | 数据可恢复、审计友好 |
| 地址/商品快照 | JSONB in orders | 历史订单不受源数据修改影响 |
| 缓存 | P1 引入 Redis | YAGNI，P0 先靠索引优化 |
