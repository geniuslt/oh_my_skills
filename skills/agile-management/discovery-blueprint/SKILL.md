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

#### Step 2: 输出精益产品规划 (Lean PRD)

在收集齐必备要素后，基于 JTBD 和已发想的愿景，根据项目情况生成/更新 `docs/1_prd/prd_[feature_]{名称}.md`。

**Lean PRD 必须始终保持精简、聚焦，只关注“为什么做”以及“做的价值”。**

#### Lean PRD 结构模板：

```markdown
# [产品/功能名称] Lean PRD

> **状态:** Draft / In Review / Approved
> **负责人:** {Product Manager}
> **日期:** {今天日期}

## 1. 核心目标 (Objective & Value)
*回顾 Conceive 阶段：用户雇佣我们完成什么 Job？这能为公司带来什么价值？*
- **问题 (Problem)**: {要解决的核心痛点}
- **价值主张 (Value Proposition)**: {一句话描述核心价值}

## 2. 核心受众 (Target Personas)
*谁会用这个功能？什么情境下？*
- **Persona 1**: 
- **Persona 2**: 

## 3. 用户故事地图核心骨架 (Story Mapping Backbone)
*用户完整走过产品，或完成这个 Feature 的粗略核心路径 (Activities)。*
- [Activity 1] -> [Activity 2] -> [Activity 3]

## 4. 成功指标 (Success Metrics / KPIs)
*我们怎么知道这个功能做成功了？必须是可量化的真实依据。*
- 核心指标 1: 
- 核心指标 2: 

## 5. 绝对不做 (Out-of-Scope / Non-Goals)
*明确为了保障本次 MVP，有哪些看似相关但这次绝对不碰的事情。这是防止蔓延的底线！*
- ❌ 绝对不做：{功能A} 
- ❌ 绝对不做：{范围B} 
```

**🔒 CHECKPOINT — PRD 输出完成后必须暂停，等待用户对功能定义无异议。不允许自动进入步骤 3。**

---

### Step 3: 进行任务规划与 MoSCoW 优先级排序 (WBS)

获得 PRD 确认后，运用 **User Story Mapping (用户故事地图)** 和 **MoSCoW (必须有/应该有/可以有/绝没有)** 进行史诗级任务大拆解。

**规则**：
1. **Epic (大目标)** -> 下分 **User Activity (用户动线/子目标)** -> 下分 **User Story (用户故事/具体工单)**
2. Story 必须严格按照标准敏捷范式书写：`作为 [角色]，我想要 [功能]，以便于 [商业价值/收益]`
3. 必须对所有的 Story 执行冷血的 MoSCoW 评估。**本次排期进 `TASK_BOARD.md` 的，只允许有 `Must have` (MVP必需品)和少数最核心的 `Should have`。其余的直接丢进 Backlog 沉睡。**

#### 步骤 3 的执行与更新 `TASK_BOARD.md`

将提炼出的高优 (Must Have / Should Have) User Story，转化为粗粒度的开发任务行，**更新至** `docs/master/TASK_BOARD.md` 的 **Backlog (待办/积压)** 区域。

**写入规则 (追加模式)**：
1. **如果是新项目**：创建 `TASK_BOARD.md`，并在 Backlog 区域写入。
2. **如果是已有项目追加新特性**：打开现有的 `TASK_BOARD.md`，在底部的 Backlog 或对应 Epic 区域**追加(Append)**新增的任务行。**绝对禁止覆盖或删除任何其它历史任务、进行中任务或栏目流转。**

**任务行结构示例**:
```markdown
- [ ] [Feature] T-XXX: {名称} - {粗略验收标准/需求描述} | oms:Status=TODO | oms:Priority=P0_Must_Have | oms:Dependencies=[]
```
*注：这里的 T-XXX 是你要为新任务分配的流水号。优先向后顺延。*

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
