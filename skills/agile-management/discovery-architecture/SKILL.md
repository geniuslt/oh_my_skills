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
  1. 设计输出必须吻合项目真实选型的技术栈规范（如不向纯 Unity 客户端工程强加后端 REST API 的要求）。
  2. 修改 TASK_BOARD 时，必须拆解出具备前后端依赖、或子系统依赖流转的颗粒度技术任务。

---

## ⚙️ 执行模式

> **本 Skill 是交互式架构设计流程，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `🔒 CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出《架构规范》与《技术契约》完毕，必须立刻停止工作，**绝对禁止**自动继续发散去编写具体的业务代码，等待用户的明确指令。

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
   - **Web 服务端/全栈**: 如依然沿用已有的 React/Node.js？数据库是 MySQL 还是 MongoDB？
   - **游戏引擎 (Unity/UE 等)**: 采用何种架构模式 (MVC, MVP, 或是 ECS)？数据持久化方案？
   - **移动端 (iOS/Android/Flutter)**: 状态管理与视图架构选型 (MVVM/Bloc)？本地数据库隔离方案？

**🔒 CHECKPOINT — 总结你探测到的现有技术底座以及对新架构的选型建议，等待用户确认无误后再继续。**

### Step 3: 设计核心模块与数据流转 (Domain & Data Design)

基于探测到的技术栈与 PRD 领域模型，输出**针对特定技术栈**的设计方案，切忌套用固定模板：

- **针对 Web 服务端项目**：
  - 设计底层数据库表 (Database Schema)，陈列字段名、类型、约束及 1对多/多对多 主外键关系。
  - 制定核心 API 接口契约 (如 OpenAPI)，列举方法、路由、请求响应体结构。
- **针对 Unity / 游戏客户端项目**：
  - 划分子系统模块 (如：战斗系统、背包系统、网络同步模块)。
  - 定义数据存储与配表方案 (如 ScriptableObject 数据结构，或是 JSON 配置文件定义)。
  - 预制体 (Prefab) 嵌套层级与依赖规范的约定。
- **针对客户端 App 项目**：
  - 梳理状态管理架构 (State Management Tree)。
  - 本地缓存方案及核心数据实体 (Entities)。

**🔒 CHECKPOINT — 向用户展示出你基于该技术栈设计出的【核心架构骨架】与【数据结构设计】，确保思路无误且不出现“张冠李戴”（如给纯客户端要求写建表 SQL），等待用户核对。**

### Step 4: 细化接口与内部契约细节 (Detailed Specifications)

根据上一步敲定的数据结构和模块，进一步输出代码层面的通讯契约或类字典：

- 如果存在前后端分离：精确列出接口路由、入参/出参的 JSON 例子。
- 如果是客户端内部结构：精确写出核心管理类 (Manager/Controller) 的公共方法与事件分发信号 (Event/Delegate)。

**🔒 CHECKPOINT — 展示详尽的契约细节，等待视角的最终确认。**

### Step 5: 归档技术文档与拆解技术任务

当设计全部敲定后，执行最终的文件罗列修改：

#### 1. 保存架构与模块规范
根据技术栈性质，写入到 `docs/2_architecture/architecture.md` 以及对应的数据结构文件如 `docs/2_architecture/data_models.md`。**增量规则**：如果这些设计源文件已存在，必须以**追加/合并**（追加新的表字段或模块）的方式修改，不可全盘覆盖或删除项目原有的基建内容。

#### 2. 保存接口/契约规范
写入到 `docs/specs/api_specs.md` 或 `docs/specs/system_interfaces.md`。**增量规则**：必须将新设计的接口**追加 (Append)** 到文件的对应归类下，绝对禁止删除仍在使用的其他老接口文档。

#### 3. 细化与更新 TASK_BOARD 任务依赖

将技术层面的微观任务注入到 `docs/master/TASK_BOARD.md` 中。
- **补充前置基建任务**: 如“搭建框架”、“初始化路由/注入通用组件”等技术基石任务。
- **精细化依赖关系**: 确保业务层任务强制 `Dependencies` (依赖于) 底层的基础方法实现，紧密锁死执行拓扑。

### Step 6: 移交开发权 (Hard Stop)

输出完成后，**必须立即终止执行**，向用户打印竣工词和锁定警告：

```
✅ 架构与技术契约已落盘定谳。
📄 查阅路径: docs/2_architecture/ 与 docs/specs/

🛑 **[环境硬管控/阶段完结锁]** 技术设计阶段已彻底结束。上下文缓存已满荷。
为避免在后续真正敲打代码时产生记忆污染或幻觉，强烈禁止 AI 自动越权开始编写业务代码。控制权交回人类主理人。

📌 下一步：请强烈建议用户**新开干净的 AI 对话 (Clear Context)**，然后在全新的沙盘中直接呼叫 orchestrator：
`oms-orch-dispatch {首选角色类别} {第一项的TaskID}` 开始进行绝对安全的契约编程！
```
