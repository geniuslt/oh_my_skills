---
name: oms-discovery-architecture-web
description: 承接 PRD 进行 Web 后端/全栈项目的架构设计，产出数据库 Schema、RESTful API 接口契约、分层架构规范与技术任务拆解。适用于 Node.js/Express/Nest、Go/Gin、Java/Spring Boot、Python/FastAPI/Django 等后端技术栈，搭配 PostgreSQL/MySQL/MongoDB 等数据库。当用户提到后端架构设计、数据库建模、API 设计、接口契约、后端技术选型，或项目中存在 package.json/go.mod/pom.xml/requirements.txt 等后端信号文件时，应当使用此 Skill。即使用户只说"帮我设计架构"，只要项目是 Web 后端或全栈项目，也应激活。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/2_architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt", "pom.xml", "build.gradle", "tsconfig.json"]
---

# Skill: oms-discovery-architecture-web（Web 后端架构设计）

在 PM 完成 PRD 后，由 Architect 主导 Web 后端/全栈项目的技术架构设计。产出数据库 Schema、API 接口契约、分层架构规范与技术任务拆解。

所有设计决策必须附带理由（为什么选 A 而非 B），便于团队回溯。不向纯后端项目强加前端 UI 架构。

---

## 执行模式

> 本 Skill 是交互式流程。标注 `CHECKPOINT` 的地方必须暂停等待用户确认。
> 架构规范输出完毕后必须立刻停止，绝对禁止自动开始编写业务代码。

---

## 执行步骤

### Step 1: 加载产品上下文

**角色上下文（可选）**: 如果 `.agents/profiles/architect.md` 存在则读取，不存在则直接以 Architect 视角开始。

1. 完整阅读 `docs/1_prd/` 下的最新 PRD，提取：
   - 核心业务实体与关系
   - 数据流向（用户故事中隐含的读写路径）
   - 非功能性需求（性能、安全、可扩展性约束）
2. 浏览 `docs/master/TASK_BOARD.md`，了解 PM 的粗略 WBS

### Step 2: 探测技术栈与选型确认

扫描项目信号文件，识别技术底座：

| 信号文件 | 技术栈 | 进一步确认 |
|----------|--------|-----------|
| `package.json` + `tsconfig.json` | Node.js 后端 | 检查框架（Express/Nest/Fastify） |
| `go.mod` | Go 后端 | 检查 router（Gin/Echo/Fiber） |
| `pom.xml` / `build.gradle` | Java 后端 | 检查 Spring Boot 版本 |
| `requirements.txt` / `pyproject.toml` | Python 后端 | 检查 Django/FastAPI/Flask |

基于探测结果，提出**有依据的选型建议**（而非开放式提问）：

- **数据库**: 关系型 vs 文档型，附理由（如"电商订单的强关联关系适合 PostgreSQL"）
- **ORM / 数据层**: 推荐具体方案并说明与备选的比较
- **认证方案**: JWT / Session / OAuth，附适用场景分析
- **缓存策略**: 是否需要 Redis，何种场景用缓存

**`CHECKPOINT` — 展示技术底座探测结果和选型建议，等待用户确认。**

### Step 3: 数据库 Schema 与核心架构设计

#### 3.1 数据库 Schema 设计

每张表按以下格式输出，精度要求可直接编写 Migration：

```
## 表: {table_name} — {一句话用途}

| 字段 | 类型 | 约束 | 说明 |
|------|------|------|------|
| id | UUID / BIGINT | PK | 主键 |
| {field} | {type} | {约束} | {业务含义} |
| created_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 创建时间 |
| updated_at | TIMESTAMP | NOT NULL, DEFAULT NOW() | 更新时间 |

### 关系
- {table_a}.{fk} → {table_b}.id (多对一)

### 索引策略
- idx_{table}_{field}: 基于 {查询场景} 优化
```

**Schema 设计原则：**
- 每张表必须有 `created_at` 和 `updated_at` 时间戳
- 主键策略团队统一（UUID 分布式友好 / 自增整数性能优先）
- 软删除用 `deleted_at`（nullable），配合查询过滤
- 枚举字段列出所有有效值
- JSON 字段仅用于真正非结构化数据，结构化数据应拆表

#### 3.2 分层架构设计

```
Controller (路由/入参校验)
    ↓ DTO
Service (业务逻辑/事务)
    ↓ Entity
Repository (数据访问/ORM)
    ↓ Query
Database
```

| 层 | 职责 | 禁忌 |
|---|------|------|
| Controller | 入参校验、响应格式化、HTTP 状态码 | 不包含业务逻辑 |
| Service | 业务规则、事务管理、跨 Repository 编排 | 不直接操作 HTTP 请求/响应 |
| Repository | 数据 CRUD、查询构建 | 不包含业务规则 |

**通用中间件清单**（按需标注）：认证中间件、请求日志、全局异常捕获、请求限流（Rate Limiting）、CORS 配置

**`CHECKPOINT` — 展示 Schema 设计和架构骨架，等待用户确认。**

### Step 4: API 接口契约

每个接口按以下格式输出：

```
### [METHOD] /api/v{version}/{resource}
用途: {一句话描述}
认证: 需要 / 不需要

Request:
- Path Params: { id: string }
- Query Params: { page?: number, limit?: number, sort?: string }
- Body: { "field": "type — 说明" }

Response 200:
{ "data": { ... }, "meta": { "page": 1, "limit": 20, "total": 156 } }

Error 4xx/5xx:
{ "error": { "code": "VALIDATION_ERROR", "message": "...", "details": [...] } }
```

**API 设计原则：**
- 资源命名用复数名词（`/users`、`/orders`），避免动词
- URL 路径含版本号 `/api/v1/`
- 列表接口必须支持分页，默认 `limit=20`
- 过滤排序用 query params（`?status=active&sort=-created_at`）
- 全局统一错误结构：`code`（机器可读）+ `message`（人类可读）
- PUT/DELETE 必须幂等

**`CHECKPOINT` — 展示完整 API 契约，等待用户确认。**

### Step 5: 归档与任务拆解

1. **保存架构文档** → `docs/2_architecture/architecture.md` + `docs/2_architecture/data_models.md`
2. **保存 API 契约** → `docs/specs/api_specs.md`
3. **细化 TASK_BOARD** → 补充基建任务（Migration、框架初始化）、精细化依赖关系、标注技术风险

增量规则：已有文件以追加/合并方式修改，禁止全盘覆盖。

### Step 6: 移交开发权 (Hard Stop)

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## Few-Shot 范例

### Do

```
Step 2: 选型建议
- 数据库: PostgreSQL 14+（订单-商品-用户强关联，需事务 ACID）
- ORM: Prisma（TypeScript 原生类型安全，Migration 成熟），而非 TypeORM（装饰器风格类型推导较弱）
- 认证: JWT Access+Refresh Token（无状态，适合前后端分离）

Step 3: Schema 片段
users: id(UUID PK) | email(VARCHAR UNIQUE) | password_hash(VARCHAR) | created_at | updated_at
products: id(UUID PK) | title(VARCHAR) | price(DECIMAL(10,2)) | stock(INT) | category_id(UUID FK→categories)
```

### Don't

```
错误: 给纯后端 API 项目设计了 React 组件树和状态管理方案
原因: 纯后端项目应聚焦 DB Schema + API 契约 + 分层架构

错误: 只说"建议用 PostgreSQL"但不说为什么
原因: 所有选型必须附带理由，便于团队回溯决策
```
