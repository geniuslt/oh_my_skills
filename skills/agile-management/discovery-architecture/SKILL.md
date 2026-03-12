---
name: oms-discovery-architecture
description: 承接 PRD 需求进行系统架构设计，产出数据库 Schema、API 接口契约、模块拓扑与技术任务拆解。适用于 Web 后端（Node.js/Go/Java/Python + SQL/NoSQL）、游戏客户端（Unity/Unreal 子系统划分与数据配表）、移动端 App（Flutter/SwiftUI/Kotlin 状态管理与本地存储）等各类技术栈。当用户提到架构设计、技术选型、数据库建模、API 设计、系统模块划分、接口契约、技术方案评审，或在完成 PRD 后需要进入技术设计阶段时，应当使用此 Skill。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/architecture/*", "docs/2_architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt", "pom.xml", "build.gradle", "pubspec.yaml", "Podfile", "*.csproj", "*.sln", "ProjectSettings/ProjectSettings.asset"]
---

# Skill: oms-discovery-architecture（敲定技术架构）

在 PM 完成 PRD 后，由 Architect（架构师）主导技术侧顶层设计。根据项目实际技术栈，输出针对性的架构方案、数据结构、接口契约与技术任务拆解。

本 Skill 的核心价值在于**因地制宜** — Web 后端项目产出 DB Schema 和 API 契约，游戏项目产出子系统模块和配表方案，移动端项目产出状态管理架构和本地存储方案。绝不张冠李戴。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 技术栈中立，但输出文档必须绑定项目实际依赖的精确版本号。
- **强制要求**:
  1. 设计输出必须与项目真实技术栈对齐 — 不向纯客户端工程强加 REST API，不向纯后端服务要求 UI 架构。
  2. 修改 TASK_BOARD 时，任务粒度必须体现前后端依赖或子系统依赖流转关系。
  3. 所有设计决策必须附带理由（为什么选 A 而非 B），便于团队回溯。

---

## 执行模式

> **本 Skill 是交互式架构设计流程，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出架构规范与技术契约完毕，必须立刻停止工作，**绝对禁止**自动继续发散去编写具体的业务代码，等待用户的明确指令。

---

## 执行步骤

### Step 1: 加载产品上下文

1. 检查 `.agents/profiles/architect.md` 是否存在。若无，提示先走 `oms-scaffold-add-role architect`。
2. 完整阅读 `docs/1_prd/` 目录下的最新产品需求文档，提取：
   - 核心业务实体与它们之间的关系
   - 用户故事中隐含的数据流向
   - 非功能性需求（性能、安全、可扩展性约束）
3. 浏览 `docs/master/TASK_BOARD.md`，了解 PM 给出的粗略 WBS 结构。

### Step 2: 探测现有代码库与技术选型

如果当前是在已有项目上做架构设计（即非空仓库），必须先**主动阅读源码和配置**来确定技术底座。

#### 2.1 技术栈识别

按以下优先级扫描，识别出项目所属的技术栈类别：

| 信号文件 | 技术栈类别 | 进一步确认 |
|----------|-----------|-----------|
| `package.json` + `tsconfig.json` | Web 全栈 / Node.js 后端 | 检查 `dependencies` 中的框架（Express/Nest/Next） |
| `go.mod` | Go 后端 | 检查 router 框架（Gin/Echo/Fiber） |
| `pom.xml` / `build.gradle` | Java 后端 | 检查 Spring Boot 版本和模块结构 |
| `requirements.txt` / `pyproject.toml` | Python 后端 | 检查 Django/FastAPI/Flask |
| `pubspec.yaml` | Flutter 移动端 | 检查状态管理（Riverpod/Bloc/Provider） |
| `*.xcodeproj` / `Package.swift` | iOS 原生 | 检查 SwiftUI vs UIKit |
| `*.csproj` / `*.sln` + `ProjectSettings/` | Unity 游戏 | 检查渲染管线（URP/HDRP）和已有架构模式 |
| `*.uproject` | Unreal 游戏 | 检查模块和插件结构 |

#### 2.2 现有架构分析

1. 抽样阅读现有的接口、数据模型、目录结构，了解团队的代码风格和已有的基础设施。
2. 识别已存在的架构模式（如分层架构、Clean Architecture、ECS 等）。
3. 记录已有的技术债务或需要重构的区域（如有）。

#### 2.3 向用户确认核心技术栈决策

根据识别到的技术栈类别，提出**有依据的选型建议**（而非开放式提问），让用户确认或纠正：

**Web 后端 / 全栈项目**需确认：
- 数据库选型及理由（关系型 vs 文档型 vs 混合）
- ORM / 数据层方案
- 认证与授权方案
- 缓存策略（如有需要）

**游戏客户端项目**需确认：
- 架构模式（MVC / MVP / ECS / 自定义 Manager 模式）
- 数据持久化方案（PlayerPrefs / ScriptableObject / JSON / SQLite）
- 网络通信方案（如涉及联机：WebSocket / Mirror / Photon）
- 资源管理方案（Addressables / AssetBundle / Resources）

**移动端 App 项目**需确认：
- 状态管理架构（Flutter: Riverpod/Bloc; iOS: TCA/MVVM; Android: MVI）
- 本地数据库（Hive / Drift / Core Data / Room）
- 网络层封装（Dio / Alamofire / Retrofit）
- 导航方案

**`CHECKPOINT` — 总结探测到的技术底座，给出选型建议并附理由，等待用户确认无误后再继续。**

---

### Step 3: 设计核心模块与数据流转

基于确认的技术栈，阅读对应的参考指南后输出针对性的设计方案。参考指南位于 `references/` 目录：

- **Web 后端项目** → 阅读 `references/web-backend.md`
- **游戏客户端项目** → 阅读 `references/game-client.md`
- **移动端 App 项目** → 阅读 `references/mobile-app.md`

只阅读与当前项目匹配的参考文件，无需全部加载。

以下是各技术栈的设计核心要点（详细模板和示例见参考文件）：

#### Web 后端项目

1. **数据库 Schema 设计** — 包含表名、字段、类型、约束、关系、索引策略
2. **API 接口契约** — RESTful 路由清单，含方法、路径、请求/响应体结构、状态码、错误格式
3. **分层架构图** — Controller → Service → Repository 的职责边界

#### 游戏客户端项目

1. **子系统模块划分** — 按功能域划分（如战斗、背包、UI、网络），标注模块间通信方式
2. **数据配表方案** — ScriptableObject / JSON 配置结构定义，含字段说明
3. **场景管理与资源加载流** — 场景切换策略与资源生命周期管理

#### 移动端 App 项目

1. **状态管理架构树** — 全局状态 vs 页面级状态的划分与依赖关系
2. **数据实体与本地缓存** — Entity 定义、序列化方案、缓存失效策略
3. **分层架构** — UI → ViewModel/Bloc → Repository → DataSource 的职责边界

**`CHECKPOINT` — 展示基于该技术栈设计的核心架构骨架与数据结构设计。确保不出现张冠李戴（如给纯客户端写建表 SQL，或给后端项目设计 Widget 树），等待用户核对。**

---

### Step 4: 细化接口与内部契约细节

根据上一步敲定的架构和数据结构，进一步输出代码层面的通讯契约：

#### 前后端分离项目

精确列出每个接口的完整规格：

```
[METHOD] /api/v1/{resource}
- 用途: {一句话说明}
- Headers: Authorization: Bearer {token}
- Request Body:
  {
    "field": "type — 说明"
  }
- Response 200:
  {
    "data": { ... },
    "meta": { "page": 1, "total": 100 }
  }
- Error 4xx:
  {
    "error": { "code": "RESOURCE_NOT_FOUND", "message": "..." }
  }
```

#### 客户端内部结构

精确定义核心管理类的公共接口：

```
[ClassName] — {职责一句话}
- Public Methods:
  - MethodName(params): ReturnType — 说明
- Events / Signals:
  - OnEventName(args) — 触发时机
- Dependencies:
  - 依赖的其他 Manager / Service
```

#### 跨端 / 混合项目

同时输出前后端各自的契约，并标注它们的对接点（如 WebSocket 消息格式、gRPC proto 定义）。

**`CHECKPOINT` — 展示详尽的契约细节，等待用户最终确认。**

---

### Step 5: 归档技术文档与拆解技术任务

当设计全部敲定后，执行最终的文件落地：

#### 5.1 保存架构与模块规范

写入 `docs/2_architecture/architecture.md` 和 `docs/2_architecture/data_models.md`。

**增量规则**：如果文件已存在，以**追加/合并**方式修改，不可全盘覆盖或删除原有内容。

#### 5.2 保存接口/契约规范

写入 `docs/specs/api_specs.md`（前后端接口）或 `docs/specs/system_interfaces.md`（内部契约）。

**增量规则**：新接口**追加**到对应分类下，绝对禁止删除仍在使用的老接口文档。

#### 5.3 细化与更新 TASK_BOARD 任务依赖

将技术层面的微观任务注入 `docs/master/TASK_BOARD.md`：

1. **补充前置基建任务** — 如数据库 Migration 脚本、框架初始化、通用组件搭建
2. **精细化依赖关系** — 确保上层业务任务 `Dependencies` 锁定底层基础设施任务 ID
3. **标注技术风险项** — 对高复杂度任务添加备注说明

---

### Step 6: 移交开发权 (Hard Stop)

输出完成后，**必须立即终止执行**，向用户打印竣工词和锁定警告：

```
架构与技术契约已落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[环境硬管控/阶段完结锁] 技术设计阶段已彻底结束。上下文缓存已满荷。
为避免在后续真正敲打代码时产生记忆污染或幻觉，强烈禁止 AI 自动越权开始编写业务代码。控制权交回人类主理人。

下一步：请强烈建议用户新开干净的 AI 对话 (Clear Context)，然后在全新的沙盘中直接呼叫 orchestrator：
oms-orch-dispatch {首选角色类别} {第一项的TaskID} 开始进行绝对安全的契约编程！
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: Flutter 电商 App 的架构设计

```
Step 2 输出示例:
- 技术底座: Flutter 3.24 + Dart 3.5, 已有 Riverpod 状态管理
- 选型建议: 本地数据库选 Drift (原 Moor)，因为需要复杂查询且团队有 SQL 经验
- 网络层: 沿用项目已有的 Dio 封装，补充 Interceptor 统一错误处理

Step 3 输出示例:
状态管理架构树:
  AppState (全局)
    ├── AuthState — 登录态、Token 管理
    ├── CartState — 购物车（跨页面共享）
    └── UserProfileState — 用户信息缓存

  页面级 State (随页面销毁):
    ├── ProductListState — 商品列表分页
    └── OrderDetailState — 单个订单详情

数据实体 (Drift 表定义):
  users: id(int PK) | name(text) | email(text UNIQUE) | avatar_url(text?) | created_at(dateTime)
  products: id(int PK) | title(text) | price(real) | stock(int) | category_id(int FK->categories)
```

### 反向范例 (Don't)

```
错误: 给 Flutter App 项目写了 PostgreSQL 建表 SQL 和 Express 路由定义
原因: 该项目是纯客户端 App，没有自建后端服务，应设计本地存储方案

错误: 只输出"建议使用 MVVM 架构"一句话，没有具体的模块划分和数据流转图
原因: 架构设计输出必须具体到可执行的层面，包含类/模块/接口的清晰定义
```
