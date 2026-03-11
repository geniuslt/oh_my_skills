---
name: oms-discovery-blueprint
description: 落实规划需求，编写 PRD 产生 User Stories，拆解 WBS，并生成 TASK_BOARD。基于愿景文档，与 PM 角色合作产出。
globs: ["docs/planning/*.md", "docs/0_discovery/*.md", "docs/master/TASK_BOARD.md", "architecture.md"]
---

# Skill: oms-discovery-blueprint（敲定产品蓝图）

帮助 Agent（通常是 PM 角色）将早期模糊的需求或前期的愿景文档，严谨地转化为清晰、可执行且带依赖锁的产品需求文档 (PRD) 及初始项目计划任务看板 (WBS)。当用户运行 `oms-discovery-blueprint` 时触发。

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：架构规划类的底层原则。

- **框架/库版本**: 无特定语言依赖，适用于所有全栈工程。
- **强制要求**:
  1. 规划书必须要有风险点（Risk Assessment）的单独分栏。
  2. 不可一上来就生成代码，必须先用文字+Mermaid（可选）达成共识。
  3. 必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）。
  4. 生成给任务的 TASK_BOARD 状态均必须初始化为 `TODO`。

---

## ⚙️ 执行模式

> **本 Skill 是交互式规划流程，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `🔒 CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出《PRD》与《TASK BOARD》完毕，必须立刻停止工作，**绝对禁止**自动继续执行后续的技术架构设计或深入代码开发，等待用户的明确指令。

---

## 执行步骤

### Step 1: 读取前置探索成果与需求澄清

> ⚠️ **强制要求：必须先确认前置输入，或者向用户提问。**

**1. 检查 PM 角色与愿景文档**：
- 检查 `.agents/profiles/pm.md` 是否存在，不存在提示使用 `oms-scaffold-add-role pm`。
- 扫描 `docs/0_discovery/` 目录下是否存在愿景分析文档（Vision Document）。如果有，你需要充分阅读它并提取核心目标、用户场景和项目约束。

**2. 需求澄清**：如果尚未进行探索阶段（缺少愿景文档），或愿景中的某些细节仍不够明确，使用以下问题框架向用户确认关键信息：

| 维度 | 核心问题 | 示例 |
|------|----------|------|
| **目标** | 这个项目/功能要解决什么问题？ | 降低客服响应时间 |
| **用户** | 谁在用？核心使用场景？ | 电商客服人员，在线聊天场景 |
| **范围** | 第一版必须有什么？明确不做什么？ | 必须：自动回复；不做：语音识别 |
| **约束** | 时间、技术栈、团队、预算限制？ | 2 周内上线，用 Vue + Node |

**🔒 CHECKPOINT — 等待用户回复后再继续。将存在的信息总结反问用户以求确认，缺失的信息向用户提问。绝不猜测用户意图。**

---

### Step 2: 用户故事编写

将需求转化为标准的用户故事（User Story），使用 **INVEST** 原则确保质量。

#### 用户故事模板

```markdown
### US-{编号}: {简短标题}

**作为** {角色}，
**我希望** {功能描述}，
**以便** {业务价值}。

**验收标准 (AC):**
- [ ] {具体、可测试的条件 1}
- [ ] {具体、可测试的条件 2}

**优先级:** P0 / P1 / P2
**估算:** {S / M / L / XL}
```

---

### Step 3: WBS 拆解与拓扑依赖分析

将用户故事拆解为具体开发任务。这步最关键的是梳理**依赖关系 (Dependencies)**，因为 Orchestrator 的事件驱动派发取决于此。

1. **粒度可控**：单个任务不超过 1 天工作量（最大为 L）
2. **明确下游角色**：指派给具体的执行 Owner（如: Backend, Frontend, iOS）
3. **建立拓扑依赖锁**：这是最重要的步骤！如果前端联调依赖后端接口，必须将前端任务的 Dependency 设置为后端任务 ID。切勿全标无依赖，导致下游并发大乱斗。

#### 任务拆解模板

```markdown
## WBS — {项目/功能名称}

| ID | 任务 | Owner | Dependencies | 估算 | 产出物 |
|----|------|-------|--------------|------|--------|
| T-101 | 设计数据库架构 | architect | — | M | SQL 脚本 |
| T-102 | 开发 Login API | backend | T-101 | M | API 代码 |
| T-103 | 开发登录静态页 | frontend | — | S | 静态 UI |
| T-104 | 联调 Login API | frontend | T-102, T-103 | S | 联调代码 |
```

**🔒 CHECKPOINT — 将 WBS 和依赖拓扑图展示给用户，等待确认后再继续。**

---

### Step 4: 优先级与排期策略

使用 **MoSCoW** 方法对需求和任务进行最终优先级划分。特别是划分 P0(Must) 和 P1(Should) 的边界。

**🔒 CHECKPOINT — 展示排期与边界结果，等待用户确认后再出最终文档。**

---

### Step 5: 输出标准化产物（PRD 与 看板）

将以上分析的成果落地。**必须严格遵守格式，包含状态机标记，机器要解析！**

#### 1. PRD 产出 (`docs/1_prd/{功能标识}.md`)

要求头部**必须**包含 YAML Frontmatter 标记：

```markdown
---
id: PRD-{简写标识}
oms:status: READY_FOR_DEV
dependencies: []
---

# PRD: {产品/功能名称}

> **版本:** v1.0
> **作者:** PM
> **日期:** {今天日期}

## 1. 概述与目标
{前置步骤梳理出的背景、目标、核心指标}

## 2. 功能需求
{Step 2 产出的 User Stories}

## 3. 任务拆解与依赖
{Step 3 产出的 WBS 表格}

## 4. 非功能性与开放问题
{质量要求、风险或待决问题}
```

#### 2. TASK_BOARD 填充 (`docs/master/TASK_BOARD.md`)

基于规划，把梳理出的 WBS 注入到任务看板中。

要求：
1. **oms:Status 全部为 TODO**
2. **Owner 和 Dependencies 必须对齐**

格式示例：
```markdown
| ID | Task | Owner | oms:Status | Priority | Dependencies | AC / Notes |
|----|------|-------|--------|----------|--------------|------------|
| T-101 | 设计技术规范 | architect | TODO | P0 | — | AC1, AC2... |
| T-102 | 开发 Login API | backend | TODO | P0 | T-101 | 详见US描述 |
```

---

### Step 6: 识别所需角色与完结交接 (Hard Stop)

扫描 TASK_BOARD 中各任务行的 Owner 列，检查对应的 `.agents/profiles/{role}.md` 是否存在。如缺失角色，将其列出。

输出完成后，**必须立即终止执行**，打印以下竣工词和警告框，将控制权绝对交还给用户：

```
✅ 蓝图规划已落盘定谳。
📄 查阅路径: docs/1_prd/ 与 docs/master/TASK_BOARD.md

🛑 **[环境硬管控/阶段完结锁]** 产品规划阶段已彻底结束。上下文缓存已满荷。
为避免随后在深入代码开发时产生“宏观需求幻觉”和内存污染，强烈禁止 AI 继续盲目执行。控制权交回人类主理人。

📌 建议的下一步操作：
1. **优先：** 清理当前大模型对话上下文 (Clear Context)，或者开启一个全新对话！
2. **然后：** 在新对话中使用 `oms-discovery-architecture` 呼唤架构师进行技术选型和架构设计。
```
