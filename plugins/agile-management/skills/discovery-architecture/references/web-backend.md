# Web 后端架构设计参考指南

本文件为 `oms-discovery-architecture` Skill 的参考资料，当识别到项目为 Web 后端 / 全栈技术栈时加载。

---

## 数据库 Schema 设计模板

每张表使用以下格式描述，确保足够的精度让开发者可以直接编写 Migration：

```
## 表: {table_name} — {一句话用途}

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID / BIGINT | PK, AUTO_INCREMENT | 主键 |
| {field} | {type} | {NOT NULL / UNIQUE / DEFAULT / FK} | {业务含义} |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

### 关系
- {table_a}.{fk_field} → {table_b}.id (多对一)
- {table_a} ←→ {table_b} 通过 {join_table} (多对多)

### 索引策略
- idx_{table}_{field}: 基于 {查询场景} 的高频查询优化
```

### Schema 设计原则

1. **主键策略**: 优先使用 UUID（分布式友好）或自增整数（性能优先），团队统一即可
2. **时间戳**: 每张表必须有 `created_at` 和 `updated_at`
3. **软删除**: 如需软删除，添加 `deleted_at` 字段（nullable），配合查询过滤
4. **枚举字段**: 使用数据库原生 ENUM 或 VARCHAR + 应用层校验，需在文档中列出所有有效值
5. **JSON 字段**: 仅用于真正非结构化的数据，结构化数据应拆成独立表

---

## API 接口契约模板

使用 RESTful 风格，每个接口按以下格式输出：

```
### [METHOD] /api/v{version}/{resource}

**用途**: {接口功能的一句话描述}
**认证**: 需要 / 不需要 / 可选

**Request**:
- Headers: { Authorization: Bearer {token} }
- Path Params: { id: string — 资源 ID }
- Query Params: { page?: number, limit?: number, sort?: string }
- Body:
  ```json
  {
    "field_name": "string — 字段说明",
    "nested": {
      "sub_field": "number — 子字段说明"
    }
  }
  ```

**Response 200 (Success)**:
  ```json
  {
    "data": { ... },
    "meta": {
      "page": 1,
      "limit": 20,
      "total": 156
    }
  }
  ```

**Response 4xx/5xx (Error)**:
  ```json
  {
    "error": {
      "code": "VALIDATION_ERROR",
      "message": "人类可读的错误信息",
      "details": [
        { "field": "email", "message": "格式不合法" }
      ]
    }
  }
  ```
```

### API 设计原则

1. **资源命名**: 使用复数名词（`/users`、`/orders`），避免动词
2. **版本控制**: URL 路径中包含版本号 `/api/v1/`
3. **分页**: 列表接口必须支持分页，默认 `limit=20`
4. **过滤与排序**: 使用 query params（`?status=active&sort=-created_at`）
5. **错误格式**: 全局统一错误响应结构，含 `code`（机器可读）和 `message`（人类可读）
6. **幂等性**: PUT 和 DELETE 操作必须幂等

---

## 分层架构参考

### 典型三层架构

```
Controller (路由/入参校验)
    ↓ DTO (数据传输对象)
Service (业务逻辑/事务)
    ↓ Entity (领域模型)
Repository (数据访问/ORM)
    ↓ SQL / NoSQL Query
Database
```

### 各层职责边界

| 层 | 职责 | 禁忌 |
|---|------|------|
| Controller | 入参校验、响应格式化、HTTP 状态码 | 不包含业务逻辑 |
| Service | 业务规则、事务管理、跨 Repository 编排 | 不直接操作 HTTP 请求/响应 |
| Repository | 数据 CRUD、查询构建 | 不包含业务规则 |

### 通用中间件清单

设计时考虑是否需要以下通用中间件，按需在架构文档中标注：

- 认证中间件（JWT / Session / OAuth）
- 请求日志
- 错误处理（全局异常捕获）
- 请求限流（Rate Limiting）
- CORS 配置
