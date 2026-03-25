# oms-discovery-architecture 执行记录

---

## Step 1: 加载产品上下文

### 1.1 角色检查

未找到 `.agents/profiles/architect.md`。在测试环境中跳过此前置步骤，直接以 Architect 角色继续。

### 1.2 PRD 分析结果

已完整阅读 `docs/1_prd/prd_ecommerce.md`，提取以下关键信息：

**核心业务实体与关系：**

| 实体 | 关系说明 |
|------|---------|
| User（用户） | 一个用户拥有多个地址、多个订单、一个购物车 |
| Product（商品） | 属于一个分类，可被多个订单包含 |
| Category（分类） | 包含多个商品，支持层级结构 |
| Cart（购物车） | 属于一个用户，包含多个购物车项 |
| CartItem（购物车项） | 关联一个商品，记录数量 |
| Order（订单） | 属于一个用户，包含多个订单项，关联一个收货地址 |
| OrderItem（订单项） | 关联一个商品，记录下单时的价格快照 |
| Payment（支付记录） | 属于一个订单，记录支付渠道与状态 |
| Address（收货地址） | 属于一个用户 |

**用户故事中隐含的数据流向：**

1. 用户注册/登录 → JWT Token 签发 → 后续请求鉴权
2. 浏览商品列表（支持分类筛选、分页、排序） → 查看商品详情
3. 加入购物车 → 修改数量 / 删除 → 结算
4. 结算时选择收货地址 → 生成订单（库存扣减） → 发起支付
5. 支付回调 → 更新订单状态 → 通知用户
6. 用户查看订单列表 / 订单详情

**非功能性需求：**

- 性能：商品列表接口 P95 < 200ms，支撑 1000 QPS
- 安全：密码 bcrypt 加密存储，JWT 认证，敏感操作需二次校验
- 可扩展性：支持后续接入多支付渠道（支付宝、微信、Stripe）
- 数据一致性：订单创建与库存扣减必须在同一事务中

### 1.3 TASK_BOARD 概览

PM 在 TASK_BOARD 中给出了粗略的 WBS：用户模块、商品模块、购物车模块、订单模块、支付模块，但未细化技术依赖和前后端任务拆分。

---

## Step 2: 探测现有代码库与技术选型

### 2.1 技术栈识别

检测到以下信号文件：

| 信号文件 | 识别结果 |
|---------|---------|
| `package.json` | 项目为 Node.js 后端 |
| `tsconfig.json` | 使用 TypeScript |
| `dependencies` 中含 `express` | 基于 Express 框架 |

**技术栈类别判定：Web 后端 -- Node.js + Express + TypeScript**

### 2.2 现有架构分析

- 项目目录结构为典型的 Express 扁平结构（`src/routes/`, `src/controllers/`, `src/models/`）
- 数据库选型：PostgreSQL（已在 PRD 中明确）
- 暂无 ORM 选型痕迹，需要确定

### 2.3 核心技术栈选型建议

基于项目上下文，给出以下有依据的选型建议：

| 决策项 | 建议方案 | 理由 |
|--------|---------|------|
| **数据库** | PostgreSQL 14+ | PRD 明确要求；关系型数据天然适合电商的强关联业务实体（订单-商品-用户）；事务 ACID 保障库存一致性 |
| **ORM / 数据层** | Prisma | TypeScript 原生支持，类型安全的查询构建器，Migration 管理成熟，社区活跃 |
| **认证方案** | JWT (Access Token + Refresh Token) | 无状态认证，适合前后端分离架构；Access Token 短时效（15min），Refresh Token 长时效（7d）存数据库 |
| **密码加密** | bcrypt (cost factor 12) | 行业标准，抗彩虹表攻击 |
| **请求校验** | zod | TypeScript 原生类型推导，运行时 + 编译时双重保障 |
| **缓存策略** | Redis（可选，Phase 2） | 商品列表热点缓存、Session 存储、限流计数器；初期可不引入，先用数据库索引优化 |

> **为什么选 Prisma 而非 TypeORM / Sequelize？**
> - TypeORM：装饰器语法与 Express 生态结合度一般，类型推导不如 Prisma 完善，社区近年活跃度下降
> - Sequelize：JavaScript 优先设计，TypeScript 支持为后加，类型安全性不足
> - Prisma：Schema-first 设计，自动生成完全类型安全的客户端，Migration 工具链成熟

---

**CHECKPOINT** -- 以上是探测到的技术底座与选型建议。

> [模拟] 用户确认：技术栈选型没有问题，继续。

---

## Step 3: 设计核心模块与数据流转

已加载参考指南 `references/web-backend.md`，按照 Web 后端项目的设计核心要点输出。

### 3.1 数据库 Schema 设计

---

#### 表: users -- 用户账户

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| email | VARCHAR(255) | NOT NULL, UNIQUE | 登录邮箱 |
| password_hash | VARCHAR(255) | NOT NULL | bcrypt 加密后的密码 |
| nickname | VARCHAR(100) | NOT NULL | 用户昵称 |
| phone | VARCHAR(20) | UNIQUE, NULLABLE | 手机号（可选） |
| avatar_url | TEXT | NULLABLE | 头像 URL |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'customer' | 角色：customer / admin |
| is_active | BOOLEAN | NOT NULL, DEFAULT true | 是否启用 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**索引：**
- `idx_users_email`: UNIQUE 索引，登录查询
- `idx_users_phone`: UNIQUE 索引（WHERE phone IS NOT NULL），手机号登录

---

#### 表: addresses -- 收货地址

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| user_id | UUID | NOT NULL, FK -> users.id ON DELETE CASCADE | 所属用户 |
| receiver_name | VARCHAR(100) | NOT NULL | 收件人姓名 |
| phone | VARCHAR(20) | NOT NULL | 收件人电话 |
| province | VARCHAR(50) | NOT NULL | 省 |
| city | VARCHAR(50) | NOT NULL | 市 |
| district | VARCHAR(50) | NOT NULL | 区 |
| detail | TEXT | NOT NULL | 详细地址 |
| is_default | BOOLEAN | NOT NULL, DEFAULT false | 是否默认地址 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**索引：**
- `idx_addresses_user_id`: 按用户查询地址列表

---

#### 表: categories -- 商品分类

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| name | VARCHAR(100) | NOT NULL | 分类名称 |
| parent_id | UUID | NULLABLE, FK -> categories.id ON DELETE SET NULL | 父级分类（支持层级） |
| sort_order | INT | NOT NULL, DEFAULT 0 | 排序权重 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**索引：**
- `idx_categories_parent_id`: 查询子分类

---

#### 表: products -- 商品

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| title | VARCHAR(255) | NOT NULL | 商品标题 |
| description | TEXT | NULLABLE | 商品描述（富文本） |
| price | DECIMAL(10,2) | NOT NULL, CHECK(price >= 0) | 销售价格（元） |
| original_price | DECIMAL(10,2) | NULLABLE, CHECK(original_price >= 0) | 原价（划线价） |
| stock | INT | NOT NULL, DEFAULT 0, CHECK(stock >= 0) | 库存数量 |
| category_id | UUID | NOT NULL, FK -> categories.id | 所属分类 |
| images | JSONB | NOT NULL, DEFAULT '[]' | 商品图片 URL 数组 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'draft' | 状态：draft / active / archived |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**索引：**
- `idx_products_category_id`: 按分类筛选商品
- `idx_products_status`: 过滤上架/下架商品
- `idx_products_created_at`: 按时间排序的列表查询
- `idx_products_price`: 价格区间筛选

> **设计决策 - images 字段使用 JSONB：** 商品图片 URL 列表是非结构化的纯字符串数组，无需单独建表做关联查询。JSONB 在 PostgreSQL 中支持索引，足以满足需求。

---

#### 表: cart_items -- 购物车项

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| user_id | UUID | NOT NULL, FK -> users.id ON DELETE CASCADE | 所属用户 |
| product_id | UUID | NOT NULL, FK -> products.id ON DELETE CASCADE | 关联商品 |
| quantity | INT | NOT NULL, DEFAULT 1, CHECK(quantity > 0) | 数量 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 添加时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**约束：**
- UNIQUE(user_id, product_id)：同一用户同一商品只有一条记录，重复添加走更新数量

**索引：**
- `idx_cart_items_user_id`: 查询用户购物车

> **设计决策 - 无独立 carts 表：** 购物车与用户是 1:1 关系，用 cart_items.user_id 直接关联即可，减少不必要的 JOIN。若未来需要多购物车（如收藏夹功能），再拆分。

---

#### 表: orders -- 订单

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_no | VARCHAR(32) | NOT NULL, UNIQUE | 订单编号（业务可读，如 ORD20260324xxxx） |
| user_id | UUID | NOT NULL, FK -> users.id | 下单用户 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending_payment' | 订单状态（见枚举） |
| total_amount | DECIMAL(10,2) | NOT NULL | 订单总金额 |
| receiver_name | VARCHAR(100) | NOT NULL | 收件人姓名（快照） |
| receiver_phone | VARCHAR(20) | NOT NULL | 收件人电话（快照） |
| receiver_address | TEXT | NOT NULL | 收货地址（快照） |
| remark | TEXT | NULLABLE | 用户备注 |
| paid_at | TIMESTAMP | NULLABLE | 支付时间 |
| shipped_at | TIMESTAMP | NULLABLE | 发货时间 |
| completed_at | TIMESTAMP | NULLABLE | 完成时间 |
| cancelled_at | TIMESTAMP | NULLABLE | 取消时间 |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**订单状态枚举值：**
- `pending_payment` -- 待支付
- `paid` -- 已支付
- `shipped` -- 已发货
- `completed` -- 已完成
- `cancelled` -- 已取消
- `refunding` -- 退款中
- `refunded` -- 已退款

> **设计决策 - 地址快照：** 收货地址做快照存储（receiver_name / receiver_phone / receiver_address 三个字段），而非外键引用 addresses 表。原因：用户下单后可能修改/删除地址，订单必须保留下单时的完整地址信息。

**索引：**
- `idx_orders_user_id`: 用户查询自己的订单
- `idx_orders_order_no`: 按订单号精确查询
- `idx_orders_status`: 按状态筛选（管理后台）
- `idx_orders_created_at`: 按时间排序

---

#### 表: order_items -- 订单项

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_id | UUID | NOT NULL, FK -> orders.id ON DELETE CASCADE | 所属订单 |
| product_id | UUID | NOT NULL, FK -> products.id | 关联商品 |
| product_title | VARCHAR(255) | NOT NULL | 商品标题（快照） |
| product_image | TEXT | NULLABLE | 商品主图（快照） |
| price | DECIMAL(10,2) | NOT NULL | 下单时单价（快照） |
| quantity | INT | NOT NULL, CHECK(quantity > 0) | 购买数量 |
| subtotal | DECIMAL(10,2) | NOT NULL | 小计 = price * quantity |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |

**索引：**
- `idx_order_items_order_id`: 查询订单下所有商品
- `idx_order_items_product_id`: 查询某商品的所有订单（运营分析）

---

#### 表: payments -- 支付记录

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID | PK, DEFAULT gen_random_uuid() | 主键 |
| order_id | UUID | NOT NULL, FK -> orders.id | 关联订单 |
| payment_no | VARCHAR(64) | NOT NULL, UNIQUE | 支付流水号 |
| channel | VARCHAR(20) | NOT NULL | 支付渠道：alipay / wechat / stripe |
| amount | DECIMAL(10,2) | NOT NULL | 支付金额 |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' | 支付状态：pending / success / failed / refunded |
| channel_trade_no | VARCHAR(128) | NULLABLE | 第三方支付平台交易号 |
| paid_at | TIMESTAMP | NULLABLE | 支付成功时间 |
| raw_callback | JSONB | NULLABLE | 支付回调原始数据（用于对账） |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

**索引：**
- `idx_payments_order_id`: 按订单查支付记录
- `idx_payments_payment_no`: 按支付流水号查询

---

#### 实体关系汇总

```
users 1 ──< N addresses
users 1 ──< N cart_items >── 1 products
users 1 ──< N orders
orders 1 ──< N order_items >── 1 products
orders 1 ──< N payments
products N >── 1 categories
categories (self-referencing: parent_id -> id)
```

---

### 3.2 分层架构设计

```
┌─────────────────────────────────────────────┐
│                 Client (SPA / Mobile)        │
└──────────────────┬──────────────────────────┘
                   │ HTTPS
┌──────────────────▼──────────────────────────┐
│              Express App                     │
│  ┌────────────────────────────────────────┐  │
│  │ Middleware Layer                       │  │
│  │  - CORS                               │  │
│  │  - Request Logger (morgan)            │  │
│  │  - JSON Body Parser                   │  │
│  │  - Auth Guard (JWT verify)            │  │
│  │  - Rate Limiter                       │  │
│  │  - Global Error Handler               │  │
│  └────────────────────────────────────────┘  │
│                                              │
│  ┌────────────────────────────────────────┐  │
│  │ Controller Layer (路由 + 入参校验)      │  │
│  │  - AuthController                     │  │
│  │  - UserController                     │  │
│  │  - ProductController                  │  │
│  │  - CartController                     │  │
│  │  - OrderController                    │  │
│  │  - PaymentController (webhook)        │  │
│  └──────────────┬─────────────────────────┘  │
│                 │ DTO (zod schemas)          │
│  ┌──────────────▼─────────────────────────┐  │
│  │ Service Layer (业务逻辑 + 事务管理)      │  │
│  │  - AuthService                        │  │
│  │  - UserService                        │  │
│  │  - ProductService                     │  │
│  │  - CartService                        │  │
│  │  - OrderService (含库存扣减事务)        │  │
│  │  - PaymentService (含回调验签)         │  │
│  └──────────────┬─────────────────────────┘  │
│                 │ Prisma Client              │
│  ┌──────────────▼─────────────────────────┐  │
│  │ Data Access Layer (Prisma ORM)         │  │
│  └──────────────┬─────────────────────────┘  │
└─────────────────┼────────────────────────────┘
                  │
         ┌────────▼────────┐
         │   PostgreSQL     │
         └─────────────────┘
```

**各层职责边界：**

| 层 | 职责 | 禁忌 |
|---|------|------|
| Controller | 路由定义、zod 入参校验、响应格式化、HTTP 状态码 | 不包含业务逻辑，不直接调用 Prisma |
| Service | 业务规则执行、事务管理（prisma.$transaction）、跨实体编排 | 不操作 HTTP req/res 对象 |
| Prisma Layer | 由 Prisma schema 自动生成，提供类型安全的 CRUD | 不包含业务规则 |

**通用中间件清单：**

| 中间件 | 方案 | 说明 |
|--------|------|------|
| 认证 | 自定义 JWT 中间件 | 解析 Bearer Token，注入 `req.user` |
| 请求日志 | morgan + winston | 开发环境控制台输出，生产环境结构化 JSON 日志 |
| 错误处理 | 全局 Error Handler | 统一错误格式 `{ error: { code, message, details? } }` |
| 限流 | express-rate-limit | 登录接口：5次/分钟；通用接口：100次/分钟 |
| CORS | cors 中间件 | 白名单域名配置 |
| 请求体解析 | express.json() | 限制 body 大小 10MB |

---

**CHECKPOINT** -- 以上是核心数据库 Schema 与分层架构设计。

> [模拟] 用户确认：Schema 和架构设计没有问题，继续细化接口。

---

## Step 4: 细化接口与内部契约细节

### 4.1 认证模块

---

#### POST /api/v1/auth/register

**用途**: 用户注册
**认证**: 不需要

**Request Body**:
```json
{
  "email": "string -- 邮箱，必填，合法邮箱格式",
  "password": "string -- 密码，必填，8-32位，含大小写字母和数字",
  "nickname": "string -- 昵称，必填，2-50字符"
}
```

**Response 201 (Created)**:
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

**Error 409 (Conflict)**:
```json
{
  "error": {
    "code": "EMAIL_ALREADY_EXISTS",
    "message": "该邮箱已被注册"
  }
}
```

---

#### POST /api/v1/auth/login

**用途**: 用户登录，获取 Token 对
**认证**: 不需要

**Request Body**:
```json
{
  "email": "string -- 登录邮箱",
  "password": "string -- 登录密码"
}
```

**Response 200 (Success)**:
```json
{
  "data": {
    "access_token": "string -- JWT Access Token，有效期15分钟",
    "refresh_token": "string -- Refresh Token，有效期7天",
    "expires_in": 900
  }
}
```

**Error 401 (Unauthorized)**:
```json
{
  "error": {
    "code": "INVALID_CREDENTIALS",
    "message": "邮箱或密码错误"
  }
}
```

---

#### POST /api/v1/auth/refresh

**用途**: 刷新 Access Token
**认证**: 不需要（携带 Refresh Token）

**Request Body**:
```json
{
  "refresh_token": "string -- 有效的 Refresh Token"
}
```

**Response 200 (Success)**:
```json
{
  "data": {
    "access_token": "string -- 新的 JWT Access Token",
    "expires_in": 900
  }
}
```

---

### 4.2 用户模块

---

#### GET /api/v1/users/me

**用途**: 获取当前登录用户信息
**认证**: 需要

**Response 200**:
```json
{
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "nickname": "张三",
    "phone": "13800138000",
    "avatar_url": "https://...",
    "role": "customer",
    "created_at": "2026-03-24T10:00:00Z"
  }
}
```

---

#### PUT /api/v1/users/me

**用途**: 更新当前用户资料
**认证**: 需要

**Request Body**:
```json
{
  "nickname": "string? -- 昵称",
  "phone": "string? -- 手机号",
  "avatar_url": "string? -- 头像URL"
}
```

**Response 200**: 同 GET /users/me 的 data 结构

---

### 4.3 收货地址模块

---

#### GET /api/v1/addresses

**用途**: 获取当前用户的所有收货地址
**认证**: 需要

**Response 200**:
```json
{
  "data": [
    {
      "id": "uuid",
      "receiver_name": "张三",
      "phone": "13800138000",
      "province": "广东省",
      "city": "深圳市",
      "district": "南山区",
      "detail": "科技园xxx号",
      "is_default": true
    }
  ]
}
```

---

#### POST /api/v1/addresses

**用途**: 新增收货地址
**认证**: 需要

**Request Body**:
```json
{
  "receiver_name": "string -- 收件人姓名",
  "phone": "string -- 收件人电话",
  "province": "string -- 省",
  "city": "string -- 市",
  "district": "string -- 区",
  "detail": "string -- 详细地址",
  "is_default": "boolean? -- 是否设为默认，默认 false"
}
```

**Response 201**: 返回创建的地址对象

> 业务逻辑：若 is_default=true，自动将该用户其他地址的 is_default 设为 false。

---

#### PUT /api/v1/addresses/:id

**用途**: 修改收货地址
**认证**: 需要（仅限地址所有者）

**Request Body**: 同 POST，所有字段可选

**Response 200**: 返回更新后的地址对象

---

#### DELETE /api/v1/addresses/:id

**用途**: 删除收货地址
**认证**: 需要（仅限地址所有者）

**Response 204**: No Content

---

### 4.4 商品模块

---

#### GET /api/v1/products

**用途**: 商品列表（支持分页、筛选、排序）
**认证**: 不需要

**Query Params**:

| 参数 | 类型 | 说明 |
|------|------|------|
| page | number? | 页码，默认 1 |
| limit | number? | 每页条数，默认 20，最大 100 |
| category_id | uuid? | 按分类筛选 |
| status | string? | 商品状态（仅 admin 可用） |
| min_price | number? | 最低价格 |
| max_price | number? | 最高价格 |
| keyword | string? | 标题模糊搜索 |
| sort | string? | 排序：`-created_at`（默认）、`price`、`-price` |

**Response 200**:
```json
{
  "data": [
    {
      "id": "uuid",
      "title": "iPhone 16 Pro",
      "price": 8999.00,
      "original_price": 9999.00,
      "stock": 150,
      "category_id": "uuid",
      "images": ["https://..."],
      "status": "active",
      "created_at": "2026-03-20T08:00:00Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 156
  }
}
```

---

#### GET /api/v1/products/:id

**用途**: 商品详情
**认证**: 不需要

**Response 200**:
```json
{
  "data": {
    "id": "uuid",
    "title": "iPhone 16 Pro",
    "description": "<p>商品描述富文本...</p>",
    "price": 8999.00,
    "original_price": 9999.00,
    "stock": 150,
    "category": {
      "id": "uuid",
      "name": "手机"
    },
    "images": ["https://..."],
    "status": "active",
    "created_at": "2026-03-20T08:00:00Z"
  }
}
```

**Error 404**:
```json
{
  "error": {
    "code": "PRODUCT_NOT_FOUND",
    "message": "商品不存在"
  }
}
```

---

#### POST /api/v1/products (Admin)

**用途**: 创建商品
**认证**: 需要（仅 admin）

**Request Body**:
```json
{
  "title": "string -- 商品标题",
  "description": "string? -- 商品描述",
  "price": "number -- 销售价格",
  "original_price": "number? -- 原价",
  "stock": "number -- 库存数量",
  "category_id": "uuid -- 分类ID",
  "images": "string[] -- 图片URL数组",
  "status": "string? -- draft(默认) / active"
}
```

**Response 201**: 返回完整商品对象

---

#### PUT /api/v1/products/:id (Admin)

**用途**: 更新商品信息
**认证**: 需要（仅 admin）

**Request Body**: 同 POST，所有字段可选

**Response 200**: 返回更新后的商品对象

---

#### GET /api/v1/categories

**用途**: 获取分类树
**认证**: 不需要

**Response 200**:
```json
{
  "data": [
    {
      "id": "uuid",
      "name": "电子产品",
      "parent_id": null,
      "sort_order": 1,
      "children": [
        {
          "id": "uuid",
          "name": "手机",
          "parent_id": "uuid",
          "sort_order": 1,
          "children": []
        }
      ]
    }
  ]
}
```

---

### 4.5 购物车模块

---

#### GET /api/v1/cart

**用途**: 获取当前用户的购物车
**认证**: 需要

**Response 200**:
```json
{
  "data": {
    "items": [
      {
        "id": "uuid -- cart_item id",
        "product": {
          "id": "uuid",
          "title": "iPhone 16 Pro",
          "price": 8999.00,
          "stock": 150,
          "image": "https://..."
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

#### POST /api/v1/cart/items

**用途**: 添加商品到购物车
**认证**: 需要

**Request Body**:
```json
{
  "product_id": "uuid -- 商品ID",
  "quantity": "number? -- 数量，默认 1"
}
```

**Response 200**: 返回完整购物车数据

> 业务逻辑：若该商品已在购物车中，则累加数量。需校验库存是否充足。

**Error 400**:
```json
{
  "error": {
    "code": "INSUFFICIENT_STOCK",
    "message": "商品库存不足"
  }
}
```

---

#### PUT /api/v1/cart/items/:id

**用途**: 修改购物车项数量
**认证**: 需要

**Request Body**:
```json
{
  "quantity": "number -- 新数量，必须 > 0"
}
```

**Response 200**: 返回完整购物车数据

---

#### DELETE /api/v1/cart/items/:id

**用途**: 从购物车删除商品
**认证**: 需要

**Response 204**: No Content

---

#### DELETE /api/v1/cart

**用途**: 清空购物车
**认证**: 需要

**Response 204**: No Content

---

### 4.6 订单模块

---

#### POST /api/v1/orders

**用途**: 从购物车结算创建订单
**认证**: 需要

**Request Body**:
```json
{
  "address_id": "uuid -- 收货地址ID",
  "cart_item_ids": "uuid[] -- 要结算的购物车项ID（支持部分结算）",
  "remark": "string? -- 订单备注"
}
```

**Response 201**:
```json
{
  "data": {
    "id": "uuid",
    "order_no": "ORD20260324001",
    "status": "pending_payment",
    "total_amount": 17998.00,
    "items": [
      {
        "product_id": "uuid",
        "product_title": "iPhone 16 Pro",
        "product_image": "https://...",
        "price": 8999.00,
        "quantity": 2,
        "subtotal": 17998.00
      }
    ],
    "receiver_name": "张三",
    "receiver_phone": "13800138000",
    "receiver_address": "广东省深圳市南山区...",
    "remark": null,
    "created_at": "2026-03-24T10:30:00Z"
  }
}
```

> **关键事务逻辑**（在 `prisma.$transaction` 中原子执行）：
> 1. 校验所有购物车项存在且商品上架
> 2. 检查每个商品库存 >= 购买数量
> 3. 扣减库存（使用乐观锁：`WHERE stock >= quantity`）
> 4. 快照地址信息和商品信息到订单
> 5. 创建订单 + 订单项
> 6. 删除对应购物车项

**Error 400**:
```json
{
  "error": {
    "code": "INSUFFICIENT_STOCK",
    "message": "以下商品库存不足",
    "details": [
      { "product_id": "uuid", "title": "iPhone 16 Pro", "available": 5, "requested": 10 }
    ]
  }
}
```

---

#### GET /api/v1/orders

**用途**: 获取当前用户的订单列表
**认证**: 需要

**Query Params**:

| 参数 | 类型 | 说明 |
|------|------|------|
| page | number? | 页码，默认 1 |
| limit | number? | 每页条数，默认 20 |
| status | string? | 按状态筛选 |

**Response 200**:
```json
{
  "data": [
    {
      "id": "uuid",
      "order_no": "ORD20260324001",
      "status": "pending_payment",
      "total_amount": 17998.00,
      "items_count": 2,
      "first_item": {
        "product_title": "iPhone 16 Pro",
        "product_image": "https://...",
        "quantity": 1
      },
      "created_at": "2026-03-24T10:30:00Z"
    }
  ],
  "meta": {
    "page": 1,
    "limit": 20,
    "total": 5
  }
}
```

---

#### GET /api/v1/orders/:id

**用途**: 获取订单详情
**认证**: 需要（仅限订单所有者或 admin）

**Response 200**:
```json
{
  "data": {
    "id": "uuid",
    "order_no": "ORD20260324001",
    "status": "paid",
    "total_amount": 17998.00,
    "items": [
      {
        "product_id": "uuid",
        "product_title": "iPhone 16 Pro",
        "product_image": "https://...",
        "price": 8999.00,
        "quantity": 2,
        "subtotal": 17998.00
      }
    ],
    "receiver_name": "张三",
    "receiver_phone": "13800138000",
    "receiver_address": "广东省深圳市南山区...",
    "remark": null,
    "payment": {
      "payment_no": "PAY20260324001",
      "channel": "alipay",
      "amount": 17998.00,
      "status": "success",
      "paid_at": "2026-03-24T10:35:00Z"
    },
    "paid_at": "2026-03-24T10:35:00Z",
    "created_at": "2026-03-24T10:30:00Z"
  }
}
```

---

#### POST /api/v1/orders/:id/cancel

**用途**: 取消订单
**认证**: 需要（仅限订单所有者）

**Response 200**:
```json
{
  "data": {
    "id": "uuid",
    "order_no": "ORD20260324001",
    "status": "cancelled",
    "cancelled_at": "2026-03-24T11:00:00Z"
  }
}
```

> 业务逻辑：仅 `pending_payment` 状态可取消。取消时恢复库存。

**Error 400**:
```json
{
  "error": {
    "code": "ORDER_CANNOT_BE_CANCELLED",
    "message": "当前订单状态不允许取消"
  }
}
```

---

### 4.7 支付模块

---

#### POST /api/v1/payments

**用途**: 为订单发起支付
**认证**: 需要

**Request Body**:
```json
{
  "order_id": "uuid -- 订单ID",
  "channel": "string -- 支付渠道：alipay / wechat / stripe"
}
```

**Response 200**:
```json
{
  "data": {
    "payment_no": "PAY20260324001",
    "channel": "alipay",
    "amount": 17998.00,
    "pay_url": "https://... -- 支付跳转/唤起链接"
  }
}
```

> 业务逻辑：仅 `pending_payment` 状态的订单可发起支付。创建 payment 记录后调用第三方支付渠道创建预支付。

---

#### POST /api/v1/payments/callback/:channel

**用途**: 支付渠道异步回调通知
**认证**: 不需要（但需验签）

> 各渠道回调数据格式不同，由 PaymentService 统一抽象处理。
> 验签通过后：更新 payment 状态 -> 更新 order 状态为 `paid` -> 记录 paid_at 时间戳。
> 必须做幂等处理：同一 payment_no 多次回调只处理一次。

**Response 200**: 返回渠道要求的成功响应格式（如支付宝返回 `success` 字符串）

---

### 4.8 全局错误响应格式

所有接口的错误响应遵循统一结构：

```json
{
  "error": {
    "code": "ERROR_CODE_IN_UPPER_SNAKE_CASE",
    "message": "人类可读的错误描述",
    "details": []
  }
}
```

**通用错误码：**

| HTTP Status | Error Code | 说明 |
|-------------|-----------|------|
| 400 | VALIDATION_ERROR | 请求参数校验失败，details 含具体字段错误 |
| 401 | UNAUTHORIZED | 未登录或 Token 过期 |
| 403 | FORBIDDEN | 无权限执行此操作 |
| 404 | RESOURCE_NOT_FOUND | 资源不存在 |
| 409 | CONFLICT | 资源冲突（如邮箱已注册） |
| 429 | RATE_LIMIT_EXCEEDED | 请求频率超限 |
| 500 | INTERNAL_ERROR | 服务器内部错误 |

---

**CHECKPOINT** -- 以上是完整的 API 接口契约。

> [模拟] 用户确认：接口设计完整，可以进行文件落地。

---

## Step 5: 归档技术文档与拆解技术任务

### 5.1 架构与模块规范

以下内容写入 `docs/2_architecture/architecture.md`：

- 分层架构图（Controller -> Service -> Prisma -> PostgreSQL）
- 中间件清单与配置说明
- 技术选型决策记录（含选 A 而非 B 的理由）

以下内容写入 `docs/2_architecture/data_models.md`：

- 完整的数据库 Schema（8 张表的字段定义）
- 实体关系图
- 索引策略说明
- 关键设计决策（地址快照、无独立 cart 表、乐观锁库存扣减）

### 5.2 接口契约规范

以下内容写入 `docs/specs/api_specs.md`：

- 完整的 RESTful API 接口列表（认证、用户、地址、商品、分类、购物车、订单、支付共 20+ 个接口）
- 请求/响应体结构定义
- 全局错误响应格式与错误码表

### 5.3 TASK_BOARD 技术任务补充

向 `docs/master/TASK_BOARD.md` 注入以下技术任务：

**前置基建任务（Phase 0 - 基础设施）：**

| Task ID | 任务 | 优先级 | 依赖 |
|---------|------|--------|------|
| T-100 | 项目脚手架搭建（Express + TS + ESLint + Prettier） | P0 | 无 |
| T-101 | Prisma 初始化 + 数据库连接配置 | P0 | T-100 |
| T-102 | 数据库 Migration：创建 users, addresses 表 | P0 | T-101 |
| T-103 | 数据库 Migration：创建 categories, products 表 | P0 | T-101 |
| T-104 | 数据库 Migration：创建 cart_items 表 | P0 | T-101 |
| T-105 | 数据库 Migration：创建 orders, order_items, payments 表 | P0 | T-101 |
| T-106 | 通用中间件搭建（CORS、Logger、Error Handler、Rate Limiter） | P0 | T-100 |
| T-107 | JWT 认证中间件 + Auth Guard | P0 | T-106 |
| T-108 | zod 校验工具封装 + 全局校验中间件 | P0 | T-106 |
| T-109 | 统一响应格式封装（success / error helpers） | P0 | T-100 |

**业务模块任务（Phase 1 - 核心功能）：**

| Task ID | 任务 | 优先级 | 依赖 |
|---------|------|--------|------|
| T-110 | 认证模块：注册 + 登录 + Token 刷新 | P0 | T-102, T-107 |
| T-111 | 用户模块：获取/更新个人信息 | P1 | T-110 |
| T-112 | 地址模块：CRUD 收货地址 | P1 | T-110 |
| T-113 | 分类模块：分类树查询（+ Admin 管理） | P1 | T-103 |
| T-114 | 商品模块：列表查询 + 详情 + Admin CRUD | P0 | T-103, T-113 |
| T-115 | 购物车模块：添加/修改/删除/清空 | P0 | T-104, T-110, T-114 |
| T-116 | 订单模块：结算创建 + 列表 + 详情 + 取消 | P0 | T-105, T-112, T-115 |
| T-117 | 支付模块：发起支付 + 回调处理 | P0 | T-116 |

**技术风险标注：**

- **T-116（订单创建）** -- 高复杂度。涉及事务中的库存扣减（乐观锁）、地址快照、购物车清理。建议预留 2x 估时。
- **T-117（支付回调）** -- 需对接第三方支付 SDK，回调验签逻辑各渠道不同。建议先用 Mock 模式开发，后续逐个渠道联调。

---

## Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[环境硬管控/阶段完结锁] 技术设计阶段已彻底结束。上下文缓存已满荷。
为避免在后续真正敲打代码时产生记忆污染或幻觉，强烈禁止 AI 自动越权开始编写业务代码。控制权交回人类主理人。

下一步：请强烈建议用户新开干净的 AI 对话 (Clear Context)，然后在全新的沙盘中直接呼叫 orchestrator：
oms-orch-dispatch backend T-100 开始进行绝对安全的契约编程！
```
