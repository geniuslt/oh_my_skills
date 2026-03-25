# E-Commerce Backend Architecture Design

## 1. System Overview

A Node.js + PostgreSQL e-commerce backend service providing user management, product catalog, shopping cart, order processing, and payment integration.

**Tech Stack:**
- Runtime: Node.js 18+
- Framework: NestJS (TypeScript)
- Database: PostgreSQL 15+
- ORM: Prisma
- Auth: JWT (access + refresh tokens)
- API Style: RESTful JSON API

## 2. Architecture Layers

```
┌─────────────────────────────────────────┐
│             API Gateway / Router        │
├─────────────────────────────────────────┤
│  Controllers (HTTP request handling)    │
├─────────────────────────────────────────┤
│  Services (Business logic)             │
├─────────────────────────────────────────┤
│  Repositories / Prisma Client (Data)   │
├─────────────────────────────────────────┤
│  PostgreSQL Database                   │
└─────────────────────────────────────────┘
```

**Module Structure:**

```
src/
├── app.module.ts
├── main.ts
├── common/
│   ├── guards/          # AuthGuard, RolesGuard
│   ├── interceptors/    # TransformInterceptor, LoggingInterceptor
│   ├── filters/         # HttpExceptionFilter
│   ├── decorators/      # @CurrentUser, @Roles
│   ├── dto/             # PaginationDto, ApiResponse
│   └── utils/
├── modules/
│   ├── auth/
│   ├── user/
│   ├── product/
│   ├── category/
│   ├── cart/
│   ├── order/
│   └── payment/
└── prisma/
    ├── schema.prisma
    └── migrations/
```

---

## 3. Database Schema

### 3.1 ER Diagram (Mermaid)

```mermaid
erDiagram
    users ||--o{ addresses : has
    users ||--o| carts : has
    users ||--o{ orders : places
    carts ||--o{ cart_items : contains
    cart_items }o--|| product_skus : references
    products ||--o{ product_skus : has
    products }o--|| categories : belongs_to
    categories ||--o{ categories : parent
    orders ||--o{ order_items : contains
    order_items }o--|| product_skus : references
    orders ||--o| payments : has
    orders }o--|| addresses : ships_to
```

### 3.2 Table Definitions

#### `users`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK, DEFAULT gen_random_uuid() | Primary key |
| email | VARCHAR(255) | UNIQUE, NOT NULL | Login email |
| password_hash | VARCHAR(255) | NOT NULL | bcrypt hash |
| nickname | VARCHAR(100) | NOT NULL | Display name |
| phone | VARCHAR(20) | UNIQUE | Phone number |
| avatar_url | TEXT | | Profile picture |
| role | VARCHAR(20) | NOT NULL, DEFAULT 'customer' | customer / admin |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'active' | active / disabled |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Indexes: `idx_users_email` ON (email), `idx_users_phone` ON (phone)

#### `addresses`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| user_id | UUID | FK -> users.id, NOT NULL | |
| recipient_name | VARCHAR(100) | NOT NULL | |
| phone | VARCHAR(20) | NOT NULL | |
| province | VARCHAR(50) | NOT NULL | |
| city | VARCHAR(50) | NOT NULL | |
| district | VARCHAR(50) | NOT NULL | |
| detail | VARCHAR(255) | NOT NULL | Street address |
| is_default | BOOLEAN | NOT NULL, DEFAULT false | |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Index: `idx_addresses_user_id` ON (user_id)

#### `categories`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| parent_id | UUID | FK -> categories.id, NULLABLE | Self-referencing |
| name | VARCHAR(100) | NOT NULL | |
| slug | VARCHAR(100) | UNIQUE, NOT NULL | URL-friendly |
| icon_url | TEXT | | |
| sort_order | INT | NOT NULL, DEFAULT 0 | |
| is_active | BOOLEAN | NOT NULL, DEFAULT true | |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Index: `idx_categories_parent_id` ON (parent_id), `idx_categories_slug` ON (slug)

#### `products`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| category_id | UUID | FK -> categories.id, NOT NULL | |
| name | VARCHAR(255) | NOT NULL | |
| slug | VARCHAR(255) | UNIQUE, NOT NULL | |
| description | TEXT | | Rich text |
| images | JSONB | NOT NULL, DEFAULT '[]' | Array of image URLs |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'draft' | draft / active / archived |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Indexes: `idx_products_category_id` ON (category_id), `idx_products_slug` ON (slug), `idx_products_status` ON (status)

Full-text search: `idx_products_fts` GIN ON to_tsvector('simple', name || ' ' || COALESCE(description, ''))

#### `product_skus`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| product_id | UUID | FK -> products.id, NOT NULL | |
| sku_code | VARCHAR(100) | UNIQUE, NOT NULL | e.g. "TSHIRT-RED-L" |
| attributes | JSONB | NOT NULL, DEFAULT '{}' | {"color":"Red","size":"L"} |
| price | DECIMAL(12,2) | NOT NULL | Current selling price |
| original_price | DECIMAL(12,2) | | Strikethrough price |
| stock | INT | NOT NULL, DEFAULT 0 | Available stock |
| is_active | BOOLEAN | NOT NULL, DEFAULT true | |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Indexes: `idx_skus_product_id` ON (product_id), `idx_skus_sku_code` ON (sku_code)

Constraint: `CHECK (price >= 0)`, `CHECK (stock >= 0)`

#### `carts`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| user_id | UUID | FK -> users.id, UNIQUE, NOT NULL | One cart per user |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

#### `cart_items`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| cart_id | UUID | FK -> carts.id, NOT NULL | |
| sku_id | UUID | FK -> product_skus.id, NOT NULL | |
| quantity | INT | NOT NULL, DEFAULT 1 | |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Constraint: `UNIQUE(cart_id, sku_id)`, `CHECK (quantity > 0)`

#### `orders`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| order_no | VARCHAR(32) | UNIQUE, NOT NULL | Human-readable order number |
| user_id | UUID | FK -> users.id, NOT NULL | |
| address_snapshot | JSONB | NOT NULL | Frozen shipping address |
| total_amount | DECIMAL(12,2) | NOT NULL | Sum of items |
| discount_amount | DECIMAL(12,2) | NOT NULL, DEFAULT 0 | |
| shipping_fee | DECIMAL(12,2) | NOT NULL, DEFAULT 0 | |
| payable_amount | DECIMAL(12,2) | NOT NULL | total - discount + shipping |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' | See state machine below |
| remark | TEXT | | Customer note |
| paid_at | TIMESTAMPTZ | | |
| shipped_at | TIMESTAMPTZ | | |
| completed_at | TIMESTAMPTZ | | |
| cancelled_at | TIMESTAMPTZ | | |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Indexes: `idx_orders_user_id` ON (user_id), `idx_orders_order_no` ON (order_no), `idx_orders_status` ON (status)

**Order Status State Machine:**

```
pending -> paid -> shipped -> completed
   |         |
   v         v
cancelled  cancelled (with refund)
```

Valid statuses: `pending`, `paid`, `shipped`, `completed`, `cancelled`

#### `order_items`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| order_id | UUID | FK -> orders.id, NOT NULL | |
| sku_id | UUID | FK -> product_skus.id, NOT NULL | |
| product_snapshot | JSONB | NOT NULL | Frozen product + SKU info |
| quantity | INT | NOT NULL | |
| unit_price | DECIMAL(12,2) | NOT NULL | Price at time of order |
| subtotal | DECIMAL(12,2) | NOT NULL | quantity * unit_price |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Index: `idx_order_items_order_id` ON (order_id)

#### `payments`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| id | UUID | PK | |
| order_id | UUID | FK -> orders.id, UNIQUE, NOT NULL | |
| payment_no | VARCHAR(64) | UNIQUE, NOT NULL | Internal payment ref |
| channel | VARCHAR(20) | NOT NULL | alipay / wechat / stripe |
| channel_trade_no | VARCHAR(128) | | Third-party transaction ID |
| amount | DECIMAL(12,2) | NOT NULL | |
| status | VARCHAR(20) | NOT NULL, DEFAULT 'pending' | pending / success / failed / refunded |
| paid_at | TIMESTAMPTZ | | |
| raw_notify | JSONB | | Full callback payload |
| created_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |
| updated_at | TIMESTAMPTZ | NOT NULL, DEFAULT NOW() | |

Index: `idx_payments_order_id` ON (order_id), `idx_payments_payment_no` ON (payment_no)

---

## 4. API Contracts

**Base URL:** `/api/v1`

**Common Response Envelope:**

```json
{
  "code": 0,
  "message": "success",
  "data": { ... }
}
```

Error response:

```json
{
  "code": 40001,
  "message": "Validation failed",
  "errors": [
    { "field": "email", "message": "must be a valid email" }
  ]
}
```

**Common HTTP Status Codes:**
- 200 OK
- 201 Created
- 400 Bad Request (validation)
- 401 Unauthorized
- 403 Forbidden
- 404 Not Found
- 409 Conflict (duplicate)
- 500 Internal Server Error

**Pagination Query Parameters (shared):**
- `page` (int, default 1)
- `pageSize` (int, default 20, max 100)

**Paginated Response Shape:**

```json
{
  "code": 0,
  "data": {
    "items": [...],
    "total": 128,
    "page": 1,
    "pageSize": 20
  }
}
```

---

### 4.1 Auth Module

#### POST /api/v1/auth/register

Register a new customer account.

**Request Body:**

```json
{
  "email": "user@example.com",
  "password": "Str0ngP@ss",
  "nickname": "John"
}
```

**Response (201):**

```json
{
  "code": 0,
  "data": {
    "user": {
      "id": "uuid",
      "email": "user@example.com",
      "nickname": "John",
      "role": "customer"
    },
    "accessToken": "eyJhbG...",
    "refreshToken": "eyJhbG..."
  }
}
```

#### POST /api/v1/auth/login

**Request Body:**

```json
{
  "email": "user@example.com",
  "password": "Str0ngP@ss"
}
```

**Response (200):** Same shape as register.

#### POST /api/v1/auth/refresh

**Request Body:**

```json
{
  "refreshToken": "eyJhbG..."
}
```

**Response (200):**

```json
{
  "code": 0,
  "data": {
    "accessToken": "eyJhbG...",
    "refreshToken": "eyJhbG..."
  }
}
```

#### POST /api/v1/auth/logout

**Headers:** `Authorization: Bearer <accessToken>`

**Response (200):**

```json
{ "code": 0, "message": "Logged out" }
```

---

### 4.2 User Module

All endpoints require `Authorization: Bearer <token>`.

#### GET /api/v1/users/me

Get current user profile.

**Response (200):**

```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "email": "user@example.com",
    "nickname": "John",
    "phone": "13800138000",
    "avatarUrl": null,
    "role": "customer",
    "createdAt": "2026-01-01T00:00:00Z"
  }
}
```

#### PATCH /api/v1/users/me

Update current user profile.

**Request Body (partial):**

```json
{
  "nickname": "Johnny",
  "phone": "13800138000",
  "avatarUrl": "https://cdn.example.com/avatar.jpg"
}
```

#### PUT /api/v1/users/me/password

Change password.

**Request Body:**

```json
{
  "oldPassword": "Str0ngP@ss",
  "newPassword": "N3wStr0ng!"
}
```

---

### 4.3 Address Module

All require auth. Scoped to current user.

#### GET /api/v1/addresses

List current user's addresses.

**Response (200):**

```json
{
  "code": 0,
  "data": [
    {
      "id": "uuid",
      "recipientName": "John Doe",
      "phone": "13800138000",
      "province": "Guangdong",
      "city": "Shenzhen",
      "district": "Nanshan",
      "detail": "Science Park Road 1",
      "isDefault": true
    }
  ]
}
```

#### POST /api/v1/addresses

Create address.

**Request Body:**

```json
{
  "recipientName": "John Doe",
  "phone": "13800138000",
  "province": "Guangdong",
  "city": "Shenzhen",
  "district": "Nanshan",
  "detail": "Science Park Road 1",
  "isDefault": true
}
```

#### PUT /api/v1/addresses/:id

Update address.

#### DELETE /api/v1/addresses/:id

Delete address.

---

### 4.4 Category Module

#### GET /api/v1/categories

List categories as a tree. Public endpoint.

**Query:** `?flat=true` to return flat list instead of tree.

**Response (200):**

```json
{
  "code": 0,
  "data": [
    {
      "id": "uuid",
      "name": "Electronics",
      "slug": "electronics",
      "iconUrl": "...",
      "children": [
        {
          "id": "uuid",
          "name": "Phones",
          "slug": "phones",
          "children": []
        }
      ]
    }
  ]
}
```

#### POST /api/v1/admin/categories (Admin)

**Request Body:**

```json
{
  "name": "Phones",
  "slug": "phones",
  "parentId": "uuid-or-null",
  "sortOrder": 1
}
```

#### PUT /api/v1/admin/categories/:id (Admin)

#### DELETE /api/v1/admin/categories/:id (Admin)

---

### 4.5 Product Module

#### GET /api/v1/products

List products with filtering. Public endpoint.

**Query Parameters:**
- `categoryId` (uuid) - filter by category
- `keyword` (string) - full-text search
- `status` (string) - filter by status (admin only)
- `minPrice`, `maxPrice` (number)
- `sortBy` (string) - price_asc, price_desc, newest, bestselling
- `page`, `pageSize`

**Response (200):**

```json
{
  "code": 0,
  "data": {
    "items": [
      {
        "id": "uuid",
        "name": "Classic T-Shirt",
        "slug": "classic-t-shirt",
        "images": ["https://cdn.example.com/img1.jpg"],
        "category": { "id": "uuid", "name": "Clothing" },
        "minPrice": 29.99,
        "maxPrice": 39.99,
        "totalStock": 500,
        "createdAt": "2026-01-01T00:00:00Z"
      }
    ],
    "total": 50,
    "page": 1,
    "pageSize": 20
  }
}
```

#### GET /api/v1/products/:slug

Get product detail with all SKUs. Public endpoint.

**Response (200):**

```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "name": "Classic T-Shirt",
    "slug": "classic-t-shirt",
    "description": "<p>Premium cotton...</p>",
    "images": ["url1", "url2"],
    "category": { "id": "uuid", "name": "Clothing" },
    "skus": [
      {
        "id": "uuid",
        "skuCode": "TSHIRT-RED-L",
        "attributes": { "color": "Red", "size": "L" },
        "price": 35.99,
        "originalPrice": 45.00,
        "stock": 120
      }
    ],
    "createdAt": "2026-01-01T00:00:00Z"
  }
}
```

#### POST /api/v1/admin/products (Admin)

Create product with SKUs.

**Request Body:**

```json
{
  "name": "Classic T-Shirt",
  "slug": "classic-t-shirt",
  "categoryId": "uuid",
  "description": "<p>Premium cotton...</p>",
  "images": ["url1", "url2"],
  "status": "active",
  "skus": [
    {
      "skuCode": "TSHIRT-RED-L",
      "attributes": { "color": "Red", "size": "L" },
      "price": 35.99,
      "originalPrice": 45.00,
      "stock": 120
    }
  ]
}
```

#### PUT /api/v1/admin/products/:id (Admin)

Update product and its SKUs.

#### DELETE /api/v1/admin/products/:id (Admin)

Soft-delete (set status to archived).

---

### 4.6 Cart Module

All require auth. One cart per user, auto-created.

#### GET /api/v1/cart

Get current user's cart.

**Response (200):**

```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "items": [
      {
        "id": "uuid",
        "sku": {
          "id": "uuid",
          "skuCode": "TSHIRT-RED-L",
          "attributes": { "color": "Red", "size": "L" },
          "price": 35.99,
          "stock": 120,
          "product": {
            "id": "uuid",
            "name": "Classic T-Shirt",
            "images": ["url1"]
          }
        },
        "quantity": 2,
        "subtotal": 71.98
      }
    ],
    "totalAmount": 71.98,
    "totalItems": 2
  }
}
```

#### POST /api/v1/cart/items

Add item to cart (upsert: if SKU exists, increment quantity).

**Request Body:**

```json
{
  "skuId": "uuid",
  "quantity": 1
}
```

#### PATCH /api/v1/cart/items/:itemId

Update item quantity.

**Request Body:**

```json
{
  "quantity": 3
}
```

#### DELETE /api/v1/cart/items/:itemId

Remove item from cart.

#### DELETE /api/v1/cart/items

Clear entire cart.

---

### 4.7 Order Module

All require auth.

#### POST /api/v1/orders

Create order from cart items.

**Request Body:**

```json
{
  "addressId": "uuid",
  "cartItemIds": ["uuid1", "uuid2"],
  "remark": "Please leave at door"
}
```

**Business Logic:**
1. Validate all cart items exist and SKUs are in stock.
2. Use `SELECT ... FOR UPDATE` to lock SKU rows and decrement stock (prevents overselling).
3. Snapshot product info and address into order.
4. Remove purchased items from cart.
5. All within a single DB transaction.

**Response (201):**

```json
{
  "code": 0,
  "data": {
    "id": "uuid",
    "orderNo": "20260323150000001",
    "status": "pending",
    "payableAmount": 71.98,
    "items": [...],
    "addressSnapshot": {...},
    "createdAt": "2026-03-23T15:00:00Z"
  }
}
```

#### GET /api/v1/orders

List current user's orders.

**Query:** `?status=pending&page=1&pageSize=20`

#### GET /api/v1/orders/:id

Get order detail.

#### POST /api/v1/orders/:id/cancel

Cancel a pending order. Restores stock.

#### GET /api/v1/admin/orders (Admin)

List all orders with filters.

**Query:** `?status=paid&userId=uuid&orderNo=202603...&page=1&pageSize=20`

#### PATCH /api/v1/admin/orders/:id/ship (Admin)

Mark order as shipped.

**Request Body:**

```json
{
  "trackingCompany": "SF Express",
  "trackingNumber": "SF1234567890"
}
```

---

### 4.8 Payment Module

#### POST /api/v1/payments

Create payment for an order.

**Request Body:**

```json
{
  "orderId": "uuid",
  "channel": "stripe"
}
```

**Response (201):**

```json
{
  "code": 0,
  "data": {
    "paymentNo": "PAY20260323150000001",
    "channel": "stripe",
    "amount": 71.98,
    "payUrl": "https://checkout.stripe.com/..."
  }
}
```

#### POST /api/v1/payments/notify/:channel

Webhook endpoint for payment gateway callbacks. No auth required (verified via signature).

**Business Logic:**
1. Verify callback signature.
2. Update payment status to `success`.
3. Update order status to `paid`, set `paid_at`.
4. Idempotent: ignore duplicate notifications.

#### GET /api/v1/payments/:paymentNo/status

Poll payment status (for client-side polling after redirect).

---

## 5. Key Design Decisions

### 5.1 Stock Management

Use pessimistic locking (`SELECT ... FOR UPDATE`) within a transaction when creating orders. This is simpler than optimistic locking for moderate traffic and prevents overselling.

```sql
BEGIN;
SELECT stock FROM product_skus WHERE id = $1 FOR UPDATE;
-- check stock >= requested quantity
UPDATE product_skus SET stock = stock - $2 WHERE id = $1;
-- insert order + order_items
COMMIT;
```

### 5.2 Data Snapshots

Orders store `address_snapshot` and `product_snapshot` as JSONB. This freezes the data at order time so that later edits to products or addresses do not affect historical orders.

### 5.3 Order Number Generation

Format: `YYYYMMDD` + 9-digit sequence. Use a PostgreSQL sequence per day or a snowflake-style generator to ensure uniqueness and sortability.

### 5.4 Authentication

- Access token: JWT, 15-minute expiry, stored in memory on client.
- Refresh token: JWT, 7-day expiry, stored in httpOnly cookie or secure storage.
- Refresh tokens are stored in a DB table (not shown) and can be revoked.

### 5.5 Admin vs Customer Routes

Admin routes are prefixed with `/api/v1/admin/` and protected by a `RolesGuard` that checks `user.role === 'admin'`. Customer routes are under `/api/v1/`.

### 5.6 Idempotency

Payment webhook handlers use `payment_no` as an idempotency key. Duplicate callbacks with the same `channel_trade_no` are ignored.

---

## 6. Non-Functional Considerations

| Concern | Approach |
|---------|----------|
| Rate limiting | `@nestjs/throttler` - 100 req/min per IP for public, 1000 for authenticated |
| Validation | `class-validator` + `class-transformer` on all DTOs |
| Logging | Structured JSON logs via `pino` / `nestjs-pino` |
| Error handling | Global exception filter mapping domain errors to HTTP codes |
| Database migrations | Prisma Migrate for schema versioning |
| Testing | Unit tests for services, integration tests for controllers with test DB |
| CORS | Configured per environment |
| Health check | `GET /api/v1/health` returning DB connectivity status |

---

## 7. API Summary Table

| Method | Endpoint | Auth | Role | Description |
|--------|----------|------|------|-------------|
| POST | /auth/register | No | - | Register |
| POST | /auth/login | No | - | Login |
| POST | /auth/refresh | No | - | Refresh token |
| POST | /auth/logout | Yes | any | Logout |
| GET | /users/me | Yes | any | Get profile |
| PATCH | /users/me | Yes | any | Update profile |
| PUT | /users/me/password | Yes | any | Change password |
| GET | /addresses | Yes | any | List addresses |
| POST | /addresses | Yes | any | Create address |
| PUT | /addresses/:id | Yes | any | Update address |
| DELETE | /addresses/:id | Yes | any | Delete address |
| GET | /categories | No | - | List categories |
| POST | /admin/categories | Yes | admin | Create category |
| PUT | /admin/categories/:id | Yes | admin | Update category |
| DELETE | /admin/categories/:id | Yes | admin | Delete category |
| GET | /products | No | - | List products |
| GET | /products/:slug | No | - | Product detail |
| POST | /admin/products | Yes | admin | Create product |
| PUT | /admin/products/:id | Yes | admin | Update product |
| DELETE | /admin/products/:id | Yes | admin | Archive product |
| GET | /cart | Yes | customer | Get cart |
| POST | /cart/items | Yes | customer | Add to cart |
| PATCH | /cart/items/:itemId | Yes | customer | Update quantity |
| DELETE | /cart/items/:itemId | Yes | customer | Remove item |
| DELETE | /cart/items | Yes | customer | Clear cart |
| POST | /orders | Yes | customer | Create order |
| GET | /orders | Yes | customer | List my orders |
| GET | /orders/:id | Yes | customer | Order detail |
| POST | /orders/:id/cancel | Yes | customer | Cancel order |
| GET | /admin/orders | Yes | admin | List all orders |
| PATCH | /admin/orders/:id/ship | Yes | admin | Ship order |
| POST | /payments | Yes | customer | Create payment |
| POST | /payments/notify/:channel | No | - | Payment webhook |
| GET | /payments/:paymentNo/status | Yes | customer | Payment status |
