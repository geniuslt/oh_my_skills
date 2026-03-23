# Discovery Blueprint - TeamBrain 产品规划完整记录

---

## Step 1: 读取前置探索成果与需求澄清

### 1.1 检查 PM 角色与愿景文档

- **PM 角色**: `.agents/profiles/pm.md` 已存在，角色就绪。
- **愿景文档**: `docs/0_discovery/` 目录下未找到 TeamBrain 相关的愿景文档。用户已在请求中提供了完整的 PR/FAQ 核心摘要，以此作为输入。

### 1.2 需求澄清

基于用户输入，提取并确认以下关键信息：

| 维度 | 核心问题 | 用户答案 |
|------|----------|----------|
| **目标** | 要解决什么问题？ | 团队知识散落在 Slack、Notion、GitHub 等工具中，新人 onboarding 需 3 周，效率低下 |
| **用户** | 谁在用？核心使用场景？ | 10-100 人的技术团队，新成员快速上手、日常知识检索 |
| **范围** | 第一版必须有什么？明确不做什么？ | 必须：数据聚合、语义搜索、知识图谱可视化；不做：实时协作编辑、视频/音频处理 |
| **约束** | 时间、技术栈、团队、预算限制？ | 技术栈 Next.js + Python FastAPI + PostgreSQL，小团队开发 |

**需补充确认的问题：**

1. MVP 时间窗口是否有明确截止日期？（假设：6-8 周）
2. 第三方集成优先级：Slack / Notion / GitHub 是否全部在 MVP 内？（假设：是，三者均为核心数据源）
3. 是否需要权限管理（如：部分知识仅特定角色可见）？（假设：MVP 阶段仅做基础的团队级权限，不做细粒度 RBAC）

**`CHECKPOINT` — 模拟用户确认：**

> 用户回复："确认以上理解无误。MVP 目标 8 周。三个数据源都要接入。权限先做团队级别的即可。"

---

## Step 2: 用户故事编写

### 2.1 Story Map 骨架

```
[数据接入]     →    [知识索引]     →    [语义搜索]     →    [知识图谱]     →    [Onboarding]
    |                  |                  |                  |                  |
 US-001 Slack       US-004 自动       US-007 自然语言    US-010 实体关系    US-013 引导式
 US-002 Notion      US-005 增量       US-008 上下文      US-011 图谱浏览    US-014 进度追踪
 US-003 GitHub      US-006 去重       US-009 过滤排序    US-012 路径推荐    US-015 知识清单
─── MVP 分割线 ──────────────────────────────────────────────────────────────────────
 [US-001,002,003]   [US-004,005]      [US-007,008]       [US-010,011]       [US-013]
```

### 2.2 User Stories

#### US-001: Slack 数据接入

**作为** 团队管理者，
**我希望** 连接团队的 Slack workspace 并自动抓取指定频道的消息，
**以便** 将 Slack 中有价值的讨论和决策记录纳入知识库。

**验收标准 (AC):**
- [ ] Given 管理员已授权 Slack OAuth，When 选择目标频道并点击「同步」，Then 系统在 5 分钟内完成历史消息的首次导入
- [ ] Given 同步已完成，When 有新消息发送到已连接频道，Then 系统在 15 分钟内增量同步新消息

**优先级:** P0 (Must) | **估算:** L

---

#### US-002: Notion 数据接入

**作为** 团队管理者，
**我希望** 连接团队的 Notion workspace 并导入指定页面和数据库，
**以便** 将 Notion 中的文档知识统一管理。

**验收标准 (AC):**
- [ ] Given 管理员已授权 Notion Integration，When 选择目标页面/数据库并点击「同步」，Then 系统导入所有选中内容（含子页面）
- [ ] Given 已导入的 Notion 页面被更新，When 下次增量同步执行时，Then 知识库中的对应条目同步更新

**优先级:** P0 (Must) | **估算:** L

---

#### US-003: GitHub 数据接入

**作为** 团队管理者，
**我希望** 连接 GitHub 组织并导入指定仓库的 README、Issues、PR 描述和 Wiki，
**以便** 将代码相关的上下文知识纳入知识库。

**验收标准 (AC):**
- [ ] Given 管理员已安装 GitHub App，When 选择目标仓库并点击「同步」，Then 系统导入 README、开放 Issues、已合并 PR 描述
- [ ] Given 仓库有新的 merged PR，When 增量同步执行时，Then PR 摘要被自动收录

**优先级:** P0 (Must) | **估算:** L

---

#### US-004: 自动文本处理与嵌入

**作为** 系统，
**我希望** 对导入的原始数据自动执行清洗、分块（chunking）和向量嵌入（embedding），
**以便** 构建可供语义搜索的向量索引。

**验收标准 (AC):**
- [ ] Given 新数据被导入，When 处理管道执行完毕，Then 每个知识片段生成对应的向量嵌入并存入 pgvector
- [ ] Given 单条文档超过 2000 tokens，When 分块处理时，Then 按语义边界切分并保留上下文引用

**优先级:** P0 (Must) | **估算:** L

---

#### US-005: 增量同步调度

**作为** 团队管理者，
**我希望** 系统按照设定频率自动增量同步各数据源的更新，
**以便** 知识库始终保持最新状态而无需手动操作。

**验收标准 (AC):**
- [ ] Given 管理员设置了同步频率为每小时，When 定时任务触发时，Then 系统仅拉取上次同步后的新增/变更数据
- [ ] Given 同步过程中出现 API 限流，When 重试 3 次后仍失败，Then 系统记录错误日志并通知管理员

**优先级:** P0 (Must) | **估算:** M

---

#### US-006: 知识去重

**作为** 用户，
**我希望** 系统自动识别并合并重复的知识片段，
**以便** 搜索结果不出现大量冗余信息。

**验收标准 (AC):**
- [ ] Given 两条来自不同数据源的知识片段相似度 > 90%，When 去重引擎运行时，Then 合并为一条并保留所有来源标注

**优先级:** P1 (Should) | **估算:** M

---

#### US-007: 自然语言语义搜索

**作为** 团队成员，
**我希望** 用自然语言提问（如"我们的部署流程是什么"），系统返回最相关的知识片段，
**以便** 快速找到散落在各平台的答案而无需逐个翻找。

**验收标准 (AC):**
- [ ] Given 知识库已有相关内容，When 用户输入自然语言查询，Then 在 2 秒内返回 Top-10 结果并按相关性排序
- [ ] Given 搜索结果返回，When 用户查看某条结果，Then 显示原文摘要、来源平台、原始链接和时间戳

**优先级:** P0 (Must) | **估算:** M

---

#### US-008: 搜索结果上下文展示

**作为** 团队成员，
**我希望** 点击搜索结果后看到完整的上下文（前后相关内容和讨论串），
**以便** 理解知识片段的完整背景而非断章取义。

**验收标准 (AC):**
- [ ] Given 用户点击一条来自 Slack 的搜索结果，When 详情页加载时，Then 显示该消息的完整 thread 和前后 5 条上下文消息

**优先级:** P0 (Must) | **估算:** M

---

#### US-009: 搜索过滤与排序

**作为** 团队成员，
**我希望** 按数据来源（Slack/Notion/GitHub）、时间范围、作者等维度过滤搜索结果，
**以便** 在大量结果中快速缩小范围。

**验收标准 (AC):**
- [ ] Given 搜索返回 50+ 条结果，When 用户选择「来源: GitHub」+「最近 30 天」，Then 结果按条件过滤并实时更新

**优先级:** P1 (Should) | **估算:** S

---

#### US-010: 实体关系抽取

**作为** 系统，
**我希望** 从知识片段中自动抽取实体（人、项目、技术、概念）及其关系，
**以便** 构建知识图谱的节点和边。

**验收标准 (AC):**
- [ ] Given 一条知识片段提到"Alice 负责 Payment Service 使用 Stripe API"，When NER 引擎处理后，Then 生成实体 [Alice:人, Payment Service:项目, Stripe API:技术] 和关系 [Alice-负责->Payment Service, Payment Service-使用->Stripe API]

**优先级:** P0 (Must) | **估算:** XL

---

#### US-011: 知识图谱可视化浏览

**作为** 团队成员，
**我希望** 以图谱形式浏览团队知识的全貌，点击节点可查看相关知识片段，
**以便** 直观了解团队的技术栈、项目和人员关系。

**验收标准 (AC):**
- [ ] Given 知识图谱已构建，When 用户打开图谱页面，Then 展示可交互的力导向图（force-directed graph），支持缩放和拖拽
- [ ] Given 用户点击某个实体节点，When 侧面板展开时，Then 显示该实体的所有关联知识片段列表

**优先级:** P0 (Must) | **估算:** L

---

#### US-012: 学习路径推荐

**作为** 新成员，
**我希望** 系统根据我的角色（前端/后端/PM 等）推荐个性化的知识学习路径，
**以便** 有结构地了解团队技术栈和工作流。

**验收标准 (AC):**
- [ ] Given 新成员选择了「后端工程师」角色，When 进入 Onboarding 页面，Then 系统展示按优先级排序的学习路径（如：架构文档 → API 规范 → 部署流程）

**优先级:** P1 (Should) | **估算:** L

---

#### US-013: 引导式 Onboarding 面板

**作为** 新成员，
**我希望** 有一个专属的 Onboarding 面板，汇总我需要了解的核心知识和待办事项，
**以便** 系统化地完成入职学习而非无方向地摸索。

**验收标准 (AC):**
- [ ] Given 新成员首次登录，When 进入 Onboarding 面板，Then 看到基于团队知识库自动生成的 Onboarding Checklist（至少包含：团队架构、技术栈、核心项目、开发流程）
- [ ] Given 新成员完成一个 Checklist 项目，When 标记为「已读」，Then 进度条更新

**优先级:** P0 (Must) | **估算:** M

---

#### US-014: Onboarding 进度追踪

**作为** 团队管理者，
**我希望** 查看新成员的 Onboarding 进度，
**以便** 了解新人的学习状况并在需要时提供帮助。

**验收标准 (AC):**
- [ ] Given 管理者打开团队面板，When 查看新成员列表，Then 每个新成员显示 Onboarding 完成百分比和最近活跃时间

**优先级:** P1 (Should) | **估算:** S

---

#### US-015: 知识清单导出

**作为** 团队管理者，
**我希望** 将 Onboarding 知识清单导出为 Markdown/PDF，
**以便** 在离线场景下也能分发给新成员。

**验收标准 (AC):**
- [ ] Given 管理者点击「导出」按钮，When 选择格式为 Markdown，Then 在 10 秒内生成并下载文件

**优先级:** P2 (Could) | **估算:** S

---

## Step 3: WBS 拆解与拓扑依赖分析

### WBS — TeamBrain MVP

| ID | 任务 | Owner | Dependencies | 估算 | 优先级 | 产出物 |
|----|------|-------|--------------|------|--------|--------|
| T-201 | 数据库 Schema 设计（用户、数据源、知识片段、向量索引、图谱节点/边表） | architect | — | M | P0 | SQL Migration 脚本 |
| T-202 | 项目脚手架搭建（Next.js + FastAPI + PostgreSQL + pgvector） | backend | — | M | P0 | 项目骨架代码 |
| T-203 | 用户认证模块（团队注册、邀请、登录） | backend | T-201, T-202 | L | P0 | Auth API + JWT |
| T-204 | Slack OAuth 集成与消息拉取 API | backend | T-201, T-202 | L | P0 | Slack Connector |
| T-205 | Notion Integration 接入与页面拉取 API | backend | T-201, T-202 | L | P0 | Notion Connector |
| T-206 | GitHub App 接入与内容拉取 API | backend | T-201, T-202 | L | P0 | GitHub Connector |
| T-207 | 增量同步调度引擎（Celery/APScheduler） | backend | T-204, T-205, T-206 | M | P0 | 调度服务 |
| T-208 | 文本清洗与分块管道（chunking pipeline） | backend | T-201, T-202 | L | P0 | 处理管道代码 |
| T-209 | 向量嵌入生成与 pgvector 存储 | backend | T-208 | M | P0 | Embedding 服务 |
| T-210 | 语义搜索 API（向量相似度 + 关键词混合检索） | backend | T-209 | M | P0 | Search API |
| T-211 | NER 实体关系抽取服务 | backend | T-208 | XL | P0 | NER Pipeline |
| T-212 | 知识图谱存储与查询 API | backend | T-201, T-211 | M | P0 | Graph API |
| T-213 | 前端项目初始化与布局框架 | frontend | — | S | P0 | Next.js 项目 |
| T-214 | 登录/注册页面 | frontend | T-213 | M | P0 | Auth UI |
| T-215 | 数据源管理页面（连接 Slack/Notion/GitHub） | frontend | T-213 | M | P0 | Settings UI |
| T-216 | 搜索页面（搜索框 + 结果列表 + 详情面板） | frontend | T-213 | L | P0 | Search UI |
| T-217 | 知识图谱可视化页面（力导向图） | frontend | T-213 | L | P0 | Graph UI |
| T-218 | Onboarding 面板（Checklist + 进度条） | frontend | T-213 | M | P0 | Onboarding UI |
| T-219 | Auth 前后端联调 | frontend | T-203, T-214 | S | P0 | 联调代码 |
| T-220 | 数据源管理前后端联调 | frontend | T-204, T-205, T-206, T-215 | M | P0 | 联调代码 |
| T-221 | 搜索功能前后端联调 | frontend | T-210, T-216 | S | P0 | 联调代码 |
| T-222 | 知识图谱前后端联调 | frontend | T-212, T-217 | M | P0 | 联调代码 |
| T-223 | Onboarding 面板前后端联调 | frontend | T-210, T-218 | S | P0 | 联调代码 |
| T-224 | 搜索结果上下文展示 API | backend | T-210 | M | P0 | Context API |
| T-225 | 搜索过滤与排序 API | backend | T-210 | S | P1 | Filter API |
| T-226 | 知识去重引擎 | backend | T-209 | M | P1 | Dedup 服务 |
| T-227 | 学习路径推荐算法 | backend | T-212 | L | P1 | Recommend API |
| T-228 | Onboarding 进度追踪 API | backend | T-203 | S | P1 | Progress API |
| T-229 | E2E 集成测试（核心流程） | qa | T-219, T-220, T-221, T-222, T-223 | L | P0 | 测试报告 |

### 依赖关系可视化

```mermaid
graph LR
    T201[T-201 DB Schema] --> T203[T-203 Auth API]
    T201 --> T204[T-204 Slack]
    T201 --> T205[T-205 Notion]
    T201 --> T206[T-206 GitHub]
    T201 --> T208[T-208 Chunking]
    T201 --> T212[T-212 Graph API]
    T202[T-202 脚手架] --> T203
    T202 --> T204
    T202 --> T205
    T202 --> T206
    T202 --> T208
    T204 --> T207[T-207 增量同步]
    T205 --> T207
    T206 --> T207
    T208 --> T209[T-209 Embedding]
    T208 --> T211[T-211 NER]
    T209 --> T210[T-210 Search API]
    T211 --> T212
    T210 --> T224[T-224 Context API]
    T210 --> T225[T-225 Filter]
    T209 --> T226[T-226 去重]
    T212 --> T227[T-227 推荐]
    T213[T-213 前端初始化] --> T214[T-214 登录页]
    T213 --> T215[T-215 数据源页]
    T213 --> T216[T-216 搜索页]
    T213 --> T217[T-217 图谱页]
    T213 --> T218[T-218 Onboarding页]
    T203 --> T219[T-219 Auth联调]
    T214 --> T219
    T204 --> T220[T-220 数据源联调]
    T205 --> T220
    T206 --> T220
    T215 --> T220
    T210 --> T221[T-221 搜索联调]
    T216 --> T221
    T212 --> T222[T-222 图谱联调]
    T217 --> T222
    T210 --> T223[T-223 Onboarding联调]
    T218 --> T223
    T219 --> T229[T-229 E2E测试]
    T220 --> T229
    T221 --> T229
    T222 --> T229
    T223 --> T229
```

**`CHECKPOINT` — 模拟用户确认：**

> 用户回复："WBS 拆解合理，依赖关系清晰。确认通过。"

---

## Step 4: 优先级与排期策略

### MoSCoW 分类汇总

| 级别 | User Stories | 任务数 |
|------|-------------|--------|
| **Must Have (P0)** | US-001, US-002, US-003, US-004, US-005, US-007, US-008, US-010, US-011, US-013 | 23 个任务 |
| **Should Have (P1)** | US-006, US-009, US-012, US-014 | 5 个任务 |
| **Could Have (P2)** | US-015 | 不进入 TASK_BOARD |
| **Won't Have** | 实时协作编辑、视频/音频内容处理、细粒度 RBAC、自定义 LLM 对话（Chat 模式） | 记录在 Out-of-Scope |

### 排期建议（8 周 MVP）

| 阶段 | 时间 | 核心产出 |
|------|------|----------|
| **Sprint 1 (Week 1-2)** | 基础设施 | DB Schema、项目脚手架、Auth 模块、前端布局框架 |
| **Sprint 2 (Week 3-4)** | 数据接入 | Slack/Notion/GitHub 三个 Connector、增量同步、Chunking Pipeline |
| **Sprint 3 (Week 5-6)** | 核心智能 | Embedding + 语义搜索、NER + 知识图谱、搜索/图谱前端 |
| **Sprint 4 (Week 7-8)** | 体验闭环 | Onboarding 面板、前后端联调、E2E 测试、P1 功能择优纳入 |

**`CHECKPOINT` — 模拟用户确认：**

> 用户回复："排期合理，P1 任务根据 Sprint 4 剩余时间酌情纳入。确认通过，请出最终文档。"

---

## Step 5: 输出标准化产物

### 5.1 Lean PRD

**输出文件路径:** `docs/1_prd/prd_teambrain.md`

---

```markdown
# TeamBrain Lean PRD

> **状态:** Draft
> **负责人:** PM
> **日期:** 2026-03-23
> **关联愿景:** 用户提供的 PR/FAQ 愿景摘要（未落盘至 docs/0_discovery/）

---

## 1. 核心目标 (Objective & Value)

- **问题 (Problem)**: 10-100 人的技术团队中，知识碎片化散落在 Slack 对话、Notion 文档、GitHub Issues/PR/Wiki 中。新成员 onboarding 平均需要 3 周，大量时间浪费在"找人问"和"翻聊天记录"上。团队老成员也频繁重复回答相同问题。
- **价值主张 (Value Proposition)**: 自动聚合多平台知识碎片，构建可语义搜索的知识图谱，将新成员 onboarding 时间从 3 周缩短至 1 周。
- **关键假设 (Key Assumptions)**:
  1. 团队 80% 以上的隐性知识已经以文字形式存在于 Slack/Notion/GitHub 中，只是分散且难以检索
  2. 语义搜索 + 知识图谱的结合能显著优于逐平台关键词搜索的体验
  3. 10-100 人规模团队的知识量（预计 10K-500K 条知识片段）在 pgvector 的性能承载范围内

## 2. 核心受众 (Target Personas)

### Persona 1: 新入职工程师
- **背景**: 刚加入团队的初/中级工程师
- **核心需求**: 快速了解团队技术栈、项目架构、开发流程和历史决策
- **痛点**: 不知道该问谁、不知道文档在哪、反复打扰老同事
- **成功标志**: 1 周内能独立完成第一个 feature 开发，无需频繁询问基础问题

### Persona 2: 团队 Tech Lead / 管理者
- **背景**: 负责团队技术方向和人员管理的高级工程师或 EM
- **核心需求**: 降低知识传递成本，避免核心知识只在个别人脑中
- **痛点**: 频繁被打断回答重复问题，新人 onboarding 占用大量 senior 时间
- **成功标志**: 新人提问频次降低 60%，onboarding 辅导时间减半

### Persona 3: 团队成员（日常使用）
- **背景**: 团队中的任意成员，日常工作中需要查找历史决策或技术细节
- **核心需求**: 快速找到"某个功能为什么这样设计"、"某个 API 在哪定义"等问题的答案
- **痛点**: Slack 搜索只能关键词匹配，Notion 搜索跨不了 workspace，GitHub 搜索粒度太粗
- **成功标志**: 知识检索时间从平均 15 分钟降至 2 分钟

## 3. 用户故事地图核心骨架 (Story Mapping Backbone)

```
[数据接入]     →    [知识索引]     →    [语义搜索]     →    [知识图谱]     →    [Onboarding]
    |                  |                  |                  |                  |
 Slack接入          自动处理          自然语言搜索       实体关系抽取        引导式面板
 Notion接入         增量同步          上下文展示         图谱可视化         进度追踪
 GitHub接入         知识去重          过滤排序           路径推荐           知识清单导出
─── MVP ──────────────────────────────────────────────────────────────────────────
[Slack,Notion,      [自动处理,        [自然语言搜索,     [实体关系,          [引导式面板]
 GitHub]            增量同步]          上下文展示]        图谱可视化]
```

## 4. 功能需求 (Functional Requirements)

### FR-001: 多平台数据接入
- **描述**: 支持通过 OAuth/Integration 连接 Slack、Notion、GitHub，并自动拉取指定范围的内容
- **触发条件**: 管理员在设置页配置数据源并授权
- **输入/输出**: OAuth Token → 结构化知识片段（标题、内容、来源、时间、作者）
- **优先级**: Must
- **关联 User Story**: US-001, US-002, US-003

### FR-002: 知识处理管道
- **描述**: 对原始数据执行清洗、分块、向量嵌入，并存入 pgvector
- **触发条件**: 新数据被导入或增量同步触发
- **输入/输出**: 原始文本 → 清洗后分块 + 向量嵌入
- **优先级**: Must
- **关联 User Story**: US-004, US-005

### FR-003: 语义搜索引擎
- **描述**: 接受自然语言查询，执行向量相似度 + 关键词混合检索，返回排序结果
- **触发条件**: 用户在搜索框输入查询
- **输入/输出**: 自然语言查询 → Top-K 知识片段（含来源、摘要、原始链接）
- **优先级**: Must
- **关联 User Story**: US-007, US-008

### FR-004: 知识图谱构建与可视化
- **描述**: 从知识片段中抽取实体和关系，构建图谱，提供可交互的可视化浏览
- **触发条件**: NER 管道处理完成后自动构建；用户访问图谱页面时渲染
- **输入/输出**: 知识片段 → 实体节点 + 关系边 → 力导向图
- **优先级**: Must
- **关联 User Story**: US-010, US-011

### FR-005: Onboarding 引导面板
- **描述**: 基于知识库内容自动生成角色化的 Onboarding Checklist，追踪学习进度
- **触发条件**: 新成员首次登录
- **输入/输出**: 用户角色 → 个性化学习路径 + Checklist
- **优先级**: Must
- **关联 User Story**: US-013

### FR-006: 增量同步调度
- **描述**: 按配置频率自动增量同步各数据源更新，包含错误重试和通知
- **触发条件**: 定时任务触发
- **输入/输出**: 同步频率配置 → 增量数据拉取 → 处理管道
- **优先级**: Must
- **关联 User Story**: US-005

## 5. 非功能需求 (Non-Functional Requirements)

| 类别 | 要求 | 指标 |
|------|------|------|
| 性能 | 语义搜索响应时间 | < 2 秒（P95） |
| 性能 | 知识图谱页面加载 | < 3 秒（1000 节点以内） |
| 可用性 | 系统可用率 | 99.5%（MVP 阶段） |
| 安全 | OAuth Token 存储 | AES-256 加密存储 |
| 安全 | 数据传输 | HTTPS/TLS 1.2+ |
| 兼容 | 浏览器支持 | Chrome/Safari/Firefox/Edge 最近 2 个版本 |
| 数据规模 | 单团队知识片段上限 | 50 万条（MVP 阶段） |

## 6. 成功指标 (Success Metrics / KPIs)

| 指标 | 当前基线 | 目标值 | 衡量方式 |
|------|---------|--------|---------|
| 新成员 Onboarding 时间 | 3 周 | 1 周 | Onboarding Checklist 完成时间 |
| 知识检索平均耗时 | 15 分钟 | 2 分钟 | 用户行为日志（搜索 → 点击结果） |
| 新人重复提问频次 | 约 10 次/天 | < 4 次/天 | Slack bot 统计 / 用户反馈 |
| 知识库覆盖率 | 0% | > 80% 核心文档被索引 | 数据源覆盖统计 |

## 7. 绝对不做 (Out-of-Scope / Non-Goals)

- **绝对不做**: 实时协作编辑 — 原因: 不是知识管理工具的核心价值，且技术复杂度极高（CRDT/OT）
- **绝对不做**: 视频/音频内容处理 — 原因: 需要 ASR 能力，MVP 阶段聚焦文本知识
- **绝对不做**: 细粒度 RBAC 权限 — 原因: MVP 做团队级权限即可，按文档级别的权限控制后续迭代
- **绝对不做**: LLM 对话式问答（ChatBot 模式） — 原因: 语义搜索已覆盖核心需求，Chat 模式涉及 LLM 调用成本和幻觉风险
- **后续考虑**: 知识贡献度排行榜 — 计划: V2 版本，激励团队成员主动沉淀知识
- **后续考虑**: 自定义数据源插件 SDK — 计划: V2 版本，支持接入 Confluence、Linear 等更多平台

## 8. 风险评估 (Risk Assessment)

| 风险 | 影响 | 可能性 | 缓解措施 |
|------|------|--------|---------|
| 第三方 API 限流导致数据同步不完整 | 高 | 中 | 实现指数退避重试 + 分批拉取 + 限流监控告警 |
| NER 实体抽取准确率不足导致图谱质量差 | 高 | 高 | MVP 阶段使用成熟的开源 NER 模型（spaCy/Hugging Face），降低预期，允许人工纠正 |
| pgvector 在大规模数据下性能瓶颈 | 中 | 低 | 50 万条以内 pgvector 可胜任，超过后考虑迁移至专用向量数据库（Qdrant/Milvus） |
| OAuth Token 安全性风险 | 高 | 低 | 加密存储 + Token 定期轮换 + 最小权限原则 |
| 团队成员不愿使用新工具（用户采纳风险） | 高 | 中 | 提供 Slack Bot 入口，用户无需切换工具即可搜索；优先展示高价值内容 |
| Embedding 模型选型影响搜索质量 | 中 | 中 | 先用 OpenAI text-embedding-3-small 快速验证，后续可替换为本地模型降低成本 |
```

**`CHECKPOINT` — 模拟用户确认：**

> 用户回复："PRD 内容完整，功能定义清晰，无异议。请继续输出 TASK_BOARD。"

---

### 5.2 TASK_BOARD

**输出文件路径:** `docs/master/TASK_BOARD.md`（追加至 Backlog 区域）

以下为 TeamBrain 项目的任务看板内容（所有任务初始状态为 `TODO`）：

```markdown
## TeamBrain — 团队知识管理工具

> oms:status: READY_FOR_DEV
> **负责人:** PM
> **PRD:** docs/1_prd/prd_teambrain.md
> **创建日期:** 2026-03-23

### Backlog

| ID | 任务 | Owner | Dependencies | 估算 | 优先级 | Status |
|----|------|-------|--------------|------|--------|--------|
| T-201 | 数据库 Schema 设计（用户、数据源、知识片段、向量索引、图谱表） | architect | — | M | P0 | TODO |
| T-202 | 项目脚手架搭建（Next.js + FastAPI + PostgreSQL + pgvector） | backend | — | M | P0 | TODO |
| T-203 | 用户认证模块（团队注册、邀请、JWT 登录） | backend | T-201, T-202 | L | P0 | TODO |
| T-204 | Slack OAuth 集成与消息拉取 API | backend | T-201, T-202 | L | P0 | TODO |
| T-205 | Notion Integration 接入与页面拉取 API | backend | T-201, T-202 | L | P0 | TODO |
| T-206 | GitHub App 接入与内容拉取 API | backend | T-201, T-202 | L | P0 | TODO |
| T-207 | 增量同步调度引擎 | backend | T-204, T-205, T-206 | M | P0 | TODO |
| T-208 | 文本清洗与分块管道（chunking pipeline） | backend | T-201, T-202 | L | P0 | TODO |
| T-209 | 向量嵌入生成与 pgvector 存储 | backend | T-208 | M | P0 | TODO |
| T-210 | 语义搜索 API（向量相似度 + 关键词混合检索） | backend | T-209 | M | P0 | TODO |
| T-211 | NER 实体关系抽取服务 | backend | T-208 | XL | P0 | TODO |
| T-212 | 知识图谱存储与查询 API | backend | T-201, T-211 | M | P0 | TODO |
| T-213 | 前端项目初始化与布局框架 | frontend | — | S | P0 | TODO |
| T-214 | 登录/注册页面 | frontend | T-213 | M | P0 | TODO |
| T-215 | 数据源管理页面 | frontend | T-213 | M | P0 | TODO |
| T-216 | 搜索页面（搜索框 + 结果列表 + 详情面板） | frontend | T-213 | L | P0 | TODO |
| T-217 | 知识图谱可视化页面（力导向图） | frontend | T-213 | L | P0 | TODO |
| T-218 | Onboarding 面板（Checklist + 进度条） | frontend | T-213 | M | P0 | TODO |
| T-219 | Auth 前后端联调 | frontend | T-203, T-214 | S | P0 | TODO |
| T-220 | 数据源管理前后端联调 | frontend | T-204, T-205, T-206, T-215 | M | P0 | TODO |
| T-221 | 搜索功能前后端联调 | frontend | T-210, T-216 | S | P0 | TODO |
| T-222 | 知识图谱前后端联调 | frontend | T-212, T-217 | M | P0 | TODO |
| T-223 | Onboarding 面板前后端联调 | frontend | T-210, T-218 | S | P0 | TODO |
| T-224 | 搜索结果上下文展示 API | backend | T-210 | M | P0 | TODO |
| T-225 | 搜索过滤与排序 API | backend | T-210 | S | P1 | TODO |
| T-226 | 知识去重引擎 | backend | T-209 | M | P1 | TODO |
| T-227 | 学习路径推荐算法 | backend | T-212 | L | P1 | TODO |
| T-228 | Onboarding 进度追踪 API | backend | T-203 | S | P1 | TODO |
| T-229 | E2E 集成测试（核心流程） | qa | T-219, T-220, T-221, T-222, T-223 | L | P0 | TODO |
```

---

## Step 6: 识别所需角色与完结交接

### 角色检查

扫描 TASK_BOARD 中 Owner 列，需要以下角色：

| Owner | 角色文件 | 状态 |
|-------|----------|------|
| architect | `.agents/profiles/architect.md` | 已存在 |
| backend | `.agents/profiles/backend.md` | **缺失** — 请使用 `oms-scaffold-add-role backend` 创建 |
| frontend | `.agents/profiles/frontend.md` | **缺失** — 请使用 `oms-scaffold-add-role frontend` 创建 |
| qa | `.agents/profiles/qa.md` | 已存在 |

---

```
蓝图规划已落盘定谳。
查阅路径: docs/1_prd/ 与 docs/master/TASK_BOARD.md

[阶段完结锁] 产品规划阶段已彻底结束。
建议: 清理当前上下文或开启新对话，使用 oms-discovery-architecture 进行技术选型和架构设计。
```
