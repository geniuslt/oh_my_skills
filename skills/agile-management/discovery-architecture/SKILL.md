---
name: oms-discovery-architecture
description: 承接 PRD 需求，与 Architect 角色合作，产出系统架构设计、数据库表结构 (Schema) 及核心 API 接口契约说明 (Specs)。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt"]
---

# Skill: oms-discovery-architecture（敲定技术架构）

在 PM 完成 PRD (Product Requirements Document) 后，负责接力进行技术侧的顶层设计。由 Architect（架构师）主导，输出前后端共同遵守的数据结构、API 协议与架构部署图。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：架构规划类的底层原则。

- **框架/库版本**: 中立，但需在生成的文档中绑定当前系统真实依赖的精细版本。
- **强制要求**:
  1. API 契约必须清晰定义方法、路径、Request 与 Response 格式。
  2. 数据库设计必须体现表之间的主外键关联。
  3. 修改 TASK_BOARD 时，必须拆解出具备前后端依赖关系的颗粒度技术任务。

---

## ⚙️ 执行模式

> **本 Skill 是交互式流程，不是一次性输出。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `🔒 CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行

---

## 执行步骤

### Step 1: 加载产品上下文

1. 检查是否存在 `architect` 角色配置。若无，提示先走 `oms-scaffold-add-role architect`。
2. 完整阅读 `docs/1_prd/` 目录下的最新产品需求文档。
3. 浏览当前的 `docs/master/TASK_BOARD.md` 看看 PM 给出的粗略 WBS 结构。

### Step 2: 探测现有代码库与技术选型

如果当前是在已有项目上做架构设计（即非空仓库），你必须先**主动阅读源码和配置**：
1. 分析根目录下的依赖清单（如 `package.json`, `go.mod`, `pom.xml`, `requirements.txt` 等），推断已有的技术栈。
2. 抽样阅读现有的接口和数据模型目录结构，了解团队的代码风格和基础设施。
3. 根据 PRD 需求与现有基柱，向用户确认**核心技术栈决策**：
   - **核心生态**: 如依然沿用已有的 React/Node.js 或引入新的微服务？
   - **数据库**: 是复用现有的 MySQL 还是需要新的 Redis/MongoDB 库？
   - **基础设施**: 需不需要新增消息队列或其他中间件？

**🔒 CHECKPOINT — 总结你探测到的现有技术底座以及对新架构的选型建议，等待用户确认无误后再继续。**

### Step 3: 设计数据核心 (Database Schema)

根据 PRD 中的领域模型，设计底层的数据库表。
- 陈列每个表的字段名称、类型、必填项与业务含义。
- 标明核心表之间的 1对多、多对多 关联关系。

**🔒 CHECKPOINT — 展示初步的 Schema 设计，确保没有遗漏核心的业务实体字段，等待用户核对。**

### Step 4: 制定接口契约 (API Specifications)

梳理出前端和后端需要进行交互的核心接口。
为每个接口提供类似 Swagger/OpenAPI 的轻量化描述：

```markdown
### [POST] /api/v1/auth/login
**功能**: 用户凭据验证登录
**Request Body**:
{
  "email": "string",
  "passwordHash": "string"
}
**Response 200 OK**:
{
  "token": "string",
  "user": { "id": 1, "role": "admin" }
}
```

**🔒 CHECKPOINT — 展示核心的 API 列表与接口结构定义，等待前后端视角的确认。**

### Step 5: 归档技术文档与拆解技术任务

当设计全部敲定后，执行最终的文件罗列修改：

#### 1. 保存架构与数据库规范
写入到 `docs/2_architecture/architecture.md` 及 `docs/2_architecture/database.md`。

#### 2. 保存接口规范
写入到 `docs/specs/api_specs.md`。

#### 3. 细化与更新 TASK_BOARD 任务依赖

将技术层面的微观任务注入到 `docs/master/TASK_BOARD.md` 中。
- **补充前置基建任务**: 如“搭建 PostgreSQL 容器”、“初始化 API 路由网关”等技术债任务。
- **精细化依赖关系**: 确保前端的页面渲染任务，强制 `Dependencies` (依赖于) 后端相应的 API 开发任务，锁死执行拓扑。

### Step 6: 移交开发权

向用户打印竣工词：
```
✅ 架构与技术契约已落盘定谳。
📄 查阅路径: docs/2_architecture/ 与 docs/specs/
📌 下一步：现在您可以高枕无忧地呼叫 orchestrator：
`oms-orch-dispatch backend {后端第一项的TaskID}` 开始进行绝对安全的契约编程了！
```
