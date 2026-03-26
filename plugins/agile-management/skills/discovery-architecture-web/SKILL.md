---
name: oms-discovery-architecture-web
description: Takes over from the PRD to perform architecture design for Web backend/full-stack projects, producing DB Schema, RESTful API contracts, layered architecture specifications, and technical task breakdown. Applicable to backend stacks such as Node.js/Express/Nest, Go/Gin, Java/Spring Boot, Python/FastAPI/Django, paired with databases like PostgreSQL/MySQL/MongoDB. This Skill should be used when users mention backend architecture design, database modeling, API design, interface contracts, backend technology selection, or when the project contains backend signal files such as package.json/go.mod/pom.xml/requirements.txt. Even if the user simply says "help me design the architecture," this Skill should be activated as long as the project is a Web backend or full-stack project.
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/2_architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt", "pom.xml", "build.gradle", "tsconfig.json"]
---

# Skill: oms-discovery-architecture-web (Web Backend Architecture Design)

After the PM completes the PRD, the Architect leads the technical architecture design for Web backend/full-stack projects. Outputs include DB Schema, API contracts, layered architecture specifications, and technical task breakdown.

All design decisions must include rationale (why choose A over B) to facilitate team retrospection. Do not impose frontend UI architecture on purely backend projects.

---

## Execution Mode

> This Skill is an interactive workflow. Points marked with `CHECKPOINT` must pause and wait for user confirmation.
> Once the architecture specification output is complete, execution must stop immediately. Automatically starting to write business code is strictly prohibited.

---

## Execution Steps

### Step 1: Load Product Context

**Role Context (Optional)**: If `.agents/profiles/architect.md` exists, read it; otherwise, begin directly from the Architect's perspective.

1. Thoroughly read the latest PRD under `docs/1_prd/`, extracting:
   - Core business entities and relationships
   - Data flow directions (read/write paths implied in user stories)
   - Non-functional requirements (performance, security, scalability constraints)
2. Review `docs/master/TASK_BOARD.md` to understand the PM's rough WBS

### Step 2: Detect Tech Stack and Confirm Selections

Scan project signal files to identify the technology foundation:

| Signal File | Tech Stack | Further Verification |
|-------------|------------|---------------------|
| `package.json` + `tsconfig.json` | Node.js Backend | Check framework (Express/Nest/Fastify) |
| `go.mod` | Go Backend | Check router (Gin/Echo/Fiber) |
| `pom.xml` / `build.gradle` | Java Backend | Check Spring Boot version |
| `requirements.txt` / `pyproject.toml` | Python Backend | Check Django/FastAPI/Flask |

Based on detection results, propose **well-reasoned selection recommendations** (rather than open-ended questions):

- **Database**: Relational vs Document-based, with rationale (e.g., "The strong relational nature of e-commerce orders suits PostgreSQL")
- **ORM / Data Layer**: Recommend a specific solution with comparison to alternatives
- **Authentication**: JWT / Session / OAuth, with applicable scenario analysis
- **Caching Strategy**: Whether Redis is needed, and which scenarios benefit from caching

**`CHECKPOINT` — Present tech stack detection results and selection recommendations, wait for user confirmation.**

### Step 3: DB Schema and Core Architecture Design

#### 3.1 DB Schema Design

Output each table in the following format, with precision sufficient for directly writing Migrations:

```
## Table: {table_name} — {one-line purpose}

| Field | Type | Constraints | Description |
|-------|------|-------------|-------------|
| id | UUID / BIGINT | PK | Primary key |
| {field} | {type} | {constraints} | {business meaning} |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | Creation time |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | Update time |

### Relationships
- {table_a}.{fk} → {table_b}.id (many-to-one)

### Index Strategy
- idx_{table}_{field}: Optimized based on {query scenario}
```

**Schema Design Principles:**
- Every table must have `created_at` and `updated_at` timestamps
- Primary key strategy should be unified across the team (UUID for distributed-friendliness / auto-increment integer for performance priority)
- Soft deletes use `deleted_at` (nullable), paired with query filtering
- Enum fields must list all valid values
- JSON fields should only be used for truly unstructured data; structured data should be normalized into separate tables

#### 3.2 Layered Architecture Design

```
Controller (Routing/Input Validation)
    ↓ DTO
Service (Business Logic/Transactions)
    ↓ Entity
Repository (Data Access/ORM)
    ↓ Query
Database
```

| Layer | Responsibility | Anti-patterns |
|-------|---------------|---------------|
| Controller | Input validation, response formatting, HTTP status codes | Must not contain business logic |
| Service | Business rules, transaction management, cross-Repository orchestration | Must not directly manipulate HTTP requests/responses |
| Repository | Data CRUD, query construction | Must not contain business rules |

**Common Middleware Checklist** (mark as needed): Authentication middleware, Request logging, Global exception handling, Rate Limiting, CORS configuration

**`CHECKPOINT` — Present Schema design and architecture skeleton, wait for user confirmation.**

### Step 4: API Contracts

Output each endpoint in the following format:

```
### [METHOD] /api/v{version}/{resource}
Purpose: {one-line description}
Authentication: Required / Not required

Request:
- Path Params: { id: string }
- Query Params: { page?: number, limit?: number, sort?: string }
- Body: { "field": "type — description" }

Response 200:
{ "data": { ... }, "meta": { "page": 1, "limit": 20, "total": 156 } }

Error 4xx/5xx:
{ "error": { "code": "VALIDATION_ERROR", "message": "...", "details": [...] } }
```

**API Design Principles:**
- Resource names use plural nouns (`/users`, `/orders`), avoid verbs
- URL paths include version number `/api/v1/`
- List endpoints must support pagination, default `limit=20`
- Filtering and sorting use query params (`?status=active&sort=-created_at`)
- Globally unified error structure: `code` (machine-readable) + `message` (human-readable)
- PUT/DELETE must be idempotent

**`CHECKPOINT` — Present complete API contracts, wait for user confirmation.**

### Step 5: Archiving and Task Breakdown

1. **Save architecture document** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **Save API contracts** → `docs/specs/api_specs.md`
3. **Refine TASK_BOARD** → Add infrastructure tasks (Migration, framework initialization), detail dependency relationships, flag technical risks

Incremental rule: Modify existing files by appending/merging; full overwrite is prohibited.

### Step 6: Hand Off to Development (Hard Stop)

```
Architecture and technical contracts have been finalized and documented.
Reference path: docs/2_architecture/ and docs/specs/

[Phase Completion Lock] The technical design phase has ended. Automatically starting to write business code is prohibited.
Next step: Open a new AI conversation and invoke oms-orch-dispatch to begin contract-based programming.
```

---

## Few-Shot Examples

### Do

```
Step 2: Selection Recommendations
- Database: PostgreSQL 14+ (Strong relational nature of orders-products-users requires ACID transactions)
- ORM: Prisma (Native TypeScript type safety, mature Migration support), rather than TypeORM (weaker type inference with decorator-style approach)
- Authentication: JWT Access+Refresh Token (Stateless, suitable for frontend-backend separation)

Step 3: Schema Fragment
users: id(UUID PK) | email(VARCHAR UNIQUE) | password_hash(VARCHAR) | created_at | updated_at
products: id(UUID PK) | title(VARCHAR) | price(DECIMAL(10,2)) | stock(INT) | category_id(UUID FK→categories)
```

### Don't

```
Error: Designed React component tree and state management for a pure backend API project
Reason: Pure backend projects should focus on DB Schema + API contracts + layered architecture

Error: Only said "recommend PostgreSQL" without explaining why
Reason: All selections must include rationale to facilitate team decision retrospection
```
