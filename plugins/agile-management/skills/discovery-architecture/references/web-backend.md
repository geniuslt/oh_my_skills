# Web Backend Architecture Design Reference Guide

This file is a reference for the `oms-discovery-architecture` Skill, loaded when the project is identified as a Web backend / full-stack tech stack.

---

## DB Schema Design Template

Each table is described using the following format, with enough precision for developers to write migrations directly:

```
## Table: {table_name} — {one-line purpose}

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID / BIGINT | PK, AUTO_INCREMENT | Primary key |
| {field} | {type} | {NOT NULL / UNIQUE / DEFAULT / FK} | {business meaning} |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | Creation time |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | Last update time |

### Relationships
- {table_a}.{fk_field} → {table_b}.id (many-to-one)
- {table_a} <-> {table_b} via {join_table} (many-to-many)

### Index Strategy
- idx_{table}_{field}: High-frequency query optimization based on {query scenario}
```

### Schema Design Principles

1. **Primary key strategy**: Prefer UUID (distributed-friendly) or auto-increment integer (performance-first); team consistency is key
2. **Timestamps**: Every table must have `created_at` and `updated_at`
3. **Soft delete**: If needed, add a `deleted_at` field (nullable) with query filtering
4. **Enum fields**: Use database-native ENUM or VARCHAR + application-level validation; list all valid values in documentation
5. **JSON fields**: Use only for truly unstructured data; structured data should be split into separate tables

---

## API Contract Template

Use RESTful style, with each endpoint described in the following format:

```
### [METHOD] /api/v{version}/{resource}

**Purpose**: {one-line description of the endpoint}
**Authentication**: Required / Not required / Optional

**Request**:
- Headers: { Authorization: Bearer {token} }
- Path Params: { id: string — Resource ID }
- Query Params: { page?: number, limit?: number, sort?: string }
- Body:
  ```json
  {
    "field_name": "string — field description",
    "nested": {
      "sub_field": "number — sub-field description"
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
      "message": "Human-readable error message",
      "details": [
        { "field": "email", "message": "Invalid format" }
      ]
    }
  }
  ```
```

### API Design Principles

1. **Resource naming**: Use plural nouns (`/users`, `/orders`); avoid verbs
2. **Versioning**: Include version number in URL path `/api/v1/`
3. **Pagination**: List endpoints must support pagination, default `limit=20`
4. **Filtering and sorting**: Use query params (`?status=active&sort=-created_at`)
5. **Error format**: Globally unified error response structure with `code` (machine-readable) and `message` (human-readable)
6. **Idempotency**: PUT and DELETE operations must be idempotent

---

## Layered Architecture Reference

### Typical Three-Layer Architecture

```
Controller (Routing / Input Validation)
    ↓ DTO (Data Transfer Object)
Service (Business Logic / Transactions)
    ↓ Entity (Domain Model)
Repository (Data Access / ORM)
    ↓ SQL / NoSQL Query
Database
```

### Responsibility Boundaries per Layer

| Layer | Responsibilities | Anti-Patterns |
|-------|-----------------|---------------|
| Controller | Input validation, response formatting, HTTP status codes | Must not contain business logic |
| Service | Business rules, transaction management, cross-Repository orchestration | Must not directly handle HTTP request/response |
| Repository | Data CRUD, query construction | Must not contain business rules |

### Common Middleware Checklist

Consider whether the following common middleware is needed during design, and note them in the architecture document as appropriate:

- Authentication middleware (JWT / Session / OAuth)
- Request logging
- Error handling (global exception catching)
- Rate limiting
- CORS configuration
