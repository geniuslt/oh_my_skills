---
name: oms-discovery-architecture
description: 承接 PRD 需求进行系统架构设计的入口与协调器。自动探测项目技术栈，为单栈项目路由到对应领域 Skill（Web 后端 → oms-discovery-architecture-web、游戏客户端 → oms-discovery-architecture-game、移动端 App → oms-discovery-architecture-mobile），为多栈项目设计整体系统拓扑后分别调用各领域 Skill 深入设计。当用户提到架构设计、技术选型、数据库建模、API 设计、系统模块划分、接口契约、技术方案评审，或在完成 PRD 后需要进入技术设计阶段时，应当使用此 Skill。
globs: ["docs/1_prd/*.md", "docs/master/TASK_BOARD.md", "docs/specs/*", "docs/2_architecture/*", "package.json", "go.mod", "Cargo.toml", "requirements.txt", "pom.xml", "build.gradle", "pubspec.yaml", "Podfile", "*.csproj", "*.sln", "ProjectSettings/**", "project.godot", "*.uproject"]
---

# Skill: oms-discovery-architecture（系统架构设计 — 路由与协调）

本 Skill 是架构设计的**统一入口**。它负责探测技术栈、设计系统整体拓扑，并将具体的领域架构设计委托给专门的领域 Skill。

- **单栈项目**（如纯 Web 后端）→ 快速路由到对应领域 Skill
- **多栈项目**（如后端 + 移动端 + 管理后台）→ 先设计整体系统拓扑，再逐一调用各领域 Skill

---

## 执行模式

> 标注 `CHECKPOINT` 的地方必须暂停等待用户确认。
> 本 Skill 只做系统拓扑和协调，不直接输出具体领域的架构细节。

---

## 执行步骤

### Step 1: 加载产品上下文

**角色上下文（可选）**: 如果 `.agents/profiles/architect.md` 存在则读取，不存在则直接以 Architect 视角开始。

1. 完整阅读 `docs/1_prd/` 下的最新 PRD，提取：
   - 系统涉及的端/服务（如 Web 后端、移动 App、游戏客户端、管理后台）
   - 各端之间的数据流向与通信方式
   - 非功能性需求（跨端一致性、部署拓扑、安全边界）
2. 浏览 `docs/master/TASK_BOARD.md`，了解 PM 的粗略 WBS

### Step 2: 探测技术栈并分类

扫描项目信号文件，识别**所有**涉及的技术栈：

| 信号文件 | 技术栈类别 | 对应领域 Skill |
|----------|-----------|---------------|
| `package.json` + `tsconfig.json` | Web 后端 / Node.js | `oms-discovery-architecture-web` |
| `go.mod` | Go 后端 | `oms-discovery-architecture-web` |
| `pom.xml` / `build.gradle` | Java 后端 | `oms-discovery-architecture-web` |
| `requirements.txt` / `pyproject.toml` | Python 后端 | `oms-discovery-architecture-web` |
| `pubspec.yaml` | Flutter 移动端 | `oms-discovery-architecture-mobile` |
| `Podfile` / `Package.swift` | iOS 原生 | `oms-discovery-architecture-mobile` |
| `build.gradle.kts` + `android/` | Android 原生 | `oms-discovery-architecture-mobile` |
| `*.csproj` + `ProjectSettings/` | Unity 游戏 | `oms-discovery-architecture-game` |
| `*.uproject` | Unreal 游戏 | `oms-discovery-architecture-game` |
| `project.godot` | Godot 游戏 | `oms-discovery-architecture-game` |

判定项目类型：
- **单栈** → 只检测到 1 个技术栈类别
- **多栈** → 检测到 2+ 个技术栈类别

**`CHECKPOINT` — 展示探测结果、项目分类（单栈/多栈）、即将调用的领域 Skill 清单，等待用户确认。**

### Step 3: 路由执行

#### 3A. 单栈项目 → 直接路由

告知用户将由对应领域 Skill 接管，然后调用该 Skill 从 Step 1 开始执行。

示例输出：
```
本项目为纯 Web 后端（Go + Gin），将由 oms-discovery-architecture-web 接管架构设计。
```

#### 3B. 多栈项目 → 系统拓扑设计 + 逐一调用

先设计跨端的系统拓扑，再逐一调用各领域 Skill。

##### 3B.1 系统拓扑设计

输出整体系统架构图，覆盖：

```
## 系统拓扑

### 端/服务清单
| 端 | 技术栈 | 职责 | 领域 Skill |
|----|--------|------|-----------|
| API Server | Go + Gin | 核心业务逻辑、数据持久化 | architecture-web |
| Mobile App | Flutter | 用户端交互、离线缓存 | architecture-mobile |
| Admin Panel | Next.js | 运营后台 | architecture-web |

### 端间通信契约
| 通信对 | 协议 | 格式 | 认证方式 |
|--------|------|------|----------|
| Mobile ↔ API | HTTPS REST | JSON | JWT Bearer |
| Admin ↔ API | HTTPS REST | JSON | JWT Bearer + RBAC |
| Game ↔ API | WebSocket | Protobuf | Session Token |

### 共享约定
- 统一用户 ID 格式: UUID v4
- 统一时间格式: ISO 8601 (UTC)
- 统一错误码体系: {code, message, details}
- API 版本策略: URL path versioning (/api/v1/)

### 部署拓扑
{简要描述部署方式和网络边界}
```

**`CHECKPOINT` — 展示系统拓扑设计，等待用户确认后再逐一调用领域 Skill。**

##### 3B.2 逐一调用领域 Skill

按依赖顺序调用各领域 Skill（通常先后端再前端/客户端）。每个领域 Skill 独立走完自己的 Step 1–6 流程。

调用时传递系统拓扑上下文，确保各领域设计一致（如 API 契约的请求/响应与移动端的数据实体对齐）。

### Step 4: 汇总与归档

所有领域 Skill 完成后：

1. 将系统拓扑写入 `docs/2_architecture/system_topology.md`
2. 确认各领域的 `architecture.md` 和 `data_models.md` 已生成
3. 更新 `docs/master/TASK_BOARD.md`，补充跨端集成任务和联调里程碑

### Step 5: 移交开发权 (Hard Stop)

```
系统架构与各领域技术契约已全部落盘定谳。
查阅路径: docs/2_architecture/ 与 docs/specs/

[阶段完结锁] 技术设计阶段已结束。禁止自动开始编写业务代码。
下一步：新开 AI 对话，呼叫 oms-orch-dispatch 开始契约编程。
```

---

## Few-Shot 范例

### Do — 多栈项目

```
Step 2: 探测结果
- 后端: Go + Gin (go.mod)
- 移动端: Flutter (pubspec.yaml)
- 项目类型: 多栈 (2 个技术栈)
- 将调用: oms-discovery-architecture-web + oms-discovery-architecture-mobile

Step 3B.1: 系统拓扑
  Mobile App (Flutter) ←REST/JSON→ API Server (Go + Gin) ←→ PostgreSQL
  共享约定: UUID v4 用户 ID, ISO 8601 时间, 统一错误码
```

### Do — 单栈项目

```
Step 2: 探测结果
- 后端: Node.js + Nest (package.json)
- 项目类型: 单栈
- 将调用: oms-discovery-architecture-web

Step 3A: 路由
  本项目为纯 Web 后端，由 oms-discovery-architecture-web 接管。
```

### Don't

```
错误: 检测到多栈项目后，直接在 router 里输出完整的 DB Schema 和 API 契约
原因: router 只做系统拓扑设计，具体领域架构由对应领域 Skill 输出

错误: 检测到单栈项目后，仍然输出系统拓扑图
原因: 单栈项目直接路由到领域 Skill，不需要系统拓扑
```
