---
name: oms-discovery-blueprint
description: 将前期愿景文档和模糊需求严谨地转化为 Lean PRD（精益产品需求文档）和 TASK_BOARD（项目任务看板）。运用 User Story Mapping（用户故事地图）组织需求，通过 MoSCoW 优先级划分 MVP 边界，并进行 WBS（工作分解结构）拆解为可执行任务。当用户需要编写 PRD、规划产品需求、拆解任务、创建项目计划、整理用户故事、制定排期方案、划分 MVP 范围，或在完成 Conceive 阶段后进入产品规划时激活。
globs: ["docs/planning/*.md", "docs/0_discovery/*.md", "docs/master/TASK_BOARD.md", "architecture.md"]
---

# Skill: oms-discovery-blueprint（敲定产品蓝图）

帮助 Agent（通常是 PM 角色）将早期模糊的需求或前期的愿景文档，严谨地转化为清晰、可执行且带依赖锁的产品需求文档 (PRD) 及初始项目计划任务看板 (WBS)。

---

## Technical Stack & Constraints (技术栈与约束)

- **框架/库版本**: 无特定语言依赖，适用于所有全栈工程。
- **强制要求**:
  1. 规划书必须要有风险点（Risk Assessment）的单独分栏。
  2. 不可一上来就生成代码，必须先用文字+Mermaid（可选）达成共识。
  3. 必须包含 YAML 状态机标记（如 `oms:status: READY_FOR_DEV`）。
  4. 生成给任务的 TASK_BOARD 状态均必须初始化为 `TODO`。

---

## 执行模式

> **本 Skill 是交互式规划流程，绝不允许越俎代庖。**
>
> - 每个 Step 执行后**必须暂停**，等待用户确认或补充后再进入下一步
> - 标注 `CHECKPOINT` 的地方，**禁止**在用户回复之前继续执行
> - **严格防越权的红线**：一旦输出 PRD 与 TASK BOARD 完毕，必须立刻停止工作，**绝对禁止**自动继续执行后续的技术架构设计或深入代码开发

---

## 进阶参考速查

以下详细模板和示例请参阅 `references/` 目录。在执行对应步骤时，按需读取。

| 主题 | 参考文件 | 何时读取 |
|------|----------|----------|
| Lean PRD 完整模板与编写指南 | `references/lean-prd-template.md` | Step 5 输出 PRD 文档时 |
| User Story Mapping 与 WBS 拆解指南 | `references/user-story-mapping.md` | Step 2 编写用户故事和 Step 3 拆解任务时 |

---

## 执行步骤

### Step 1: 读取前置探索成果与需求澄清

1. **检查 PM 角色与愿景文档**：
   - 检查 `.agents/profiles/pm.md` 是否存在，不存在提示使用 `oms-scaffold-add-role pm`
   - 扫描 `docs/0_discovery/` 目录下是否存在愿景分析文档。如有，充分阅读并提取核心目标、用户场景和项目约束

2. **需求澄清**：使用以下问题框架向用户确认关键信息：

| 维度 | 核心问题 | 示例 |
|------|----------|------|
| **目标** | 要解决什么问题？ | 降低客服响应时间 |
| **用户** | 谁在用？核心使用场景？ | 电商客服人员，在线聊天场景 |
| **范围** | 第一版必须有什么？明确不做什么？ | 必须：自动回复；不做：语音识别 |
| **约束** | 时间、技术栈、团队、预算限制？ | 2 周内上线，用 Vue + Node |

**`CHECKPOINT` — 等待用户回复后再继续。**

---

### Step 2: 用户故事编写

阅读 `references/user-story-mapping.md` 获取 User Story Mapping 方法和 INVEST 原则指导。

将需求转化为标准的用户故事（User Story）：

1. **构建 Story Map 骨架**：沿横轴列出用户完成核心任务的 Activity
2. **填充 User Stories**：在每个 Activity 下按优先级填入具体故事
3. **划定 MVP 切片**：用水平线切割，确保每个 Activity 至少有一个 Story 在 MVP 内

用户故事格式：
```markdown
### US-{编号}: {简短标题}
**作为** {角色}，**我希望** {功能描述}，**以便** {业务价值}。
**AC:** Given/When/Then 格式
**优先级:** P0/P1/P2 | **估算:** S/M/L/XL
```

---

### Step 3: WBS 拆解与拓扑依赖分析

阅读 `references/user-story-mapping.md` 中的 WBS 拆解规范。

将用户故事拆解为具体开发任务，重点梳理**依赖关系**：

1. **粒度可控**：单个任务不超过 1 天工作量
2. **明确下游角色**：指派给具体的执行 Owner
3. **建立拓扑依赖锁**：前端联调依赖后端接口 → Dependencies 必须设置

```markdown
| ID | 任务 | Owner | Dependencies | 估算 | 产出物 |
|----|------|-------|--------------|------|--------|
| T-101 | 设计数据库架构 | architect | — | M | SQL 脚本 |
| T-102 | 开发 Login API | backend | T-101 | M | API 代码 |
| T-103 | 开发登录页面 | frontend | — | S | 静态 UI |
| T-104 | 联调 Login | frontend | T-102, T-103 | S | 联调代码 |
```

**`CHECKPOINT` — 将 WBS 和依赖拓扑展示给用户，等待确认。**

---

### Step 4: 优先级与排期策略

使用 **MoSCoW** 方法进行最终优先级划分（详见 `references/user-story-mapping.md` 中的评估矩阵）：

- **Must Have (P0)** — 没有它产品不可用，必须进入 Sprint
- **Should Have (P1)** — 重要但有替代方案，酌情进入
- **Could Have (P2)** — 锦上添花，进入 Backlog
- **Won't Have** — 明确排除，记录在 Out-of-Scope

**`CHECKPOINT` — 展示排期与边界结果，等待用户确认后再出最终文档。**

---

### Step 5: 输出标准化产物（PRD 与看板）

阅读 `references/lean-prd-template.md` 获取完整的 Lean PRD 模板。

#### 5.1 输出 Lean PRD

生成/更新 `docs/1_prd/prd_[feature_]{名称}.md`，保持精简、聚焦，只关注「为什么做」以及「做的价值」。

**`CHECKPOINT` — PRD 输出完成后必须暂停，等待用户对功能定义无异议。**

#### 5.2 更新 TASK_BOARD

将 Must Have + Should Have 的任务写入 `docs/master/TASK_BOARD.md`：

- **新项目**：创建 TASK_BOARD，在 Backlog 区域写入
- **已有项目**：在底部 Backlog 区域**追加**新增任务行。**绝对禁止覆盖或删除历史任务**

---

### Step 6: 识别所需角色与完结交接 (Hard Stop)

扫描 TASK_BOARD 中各任务的 Owner 列，检查 `.agents/profiles/{role}.md` 是否存在。如缺失角色，列出提示创建。

输出完成后，**必须立即终止执行**，打印竣工词：

```
蓝图规划已落盘定谳。
查阅路径: docs/1_prd/ 与 docs/master/TASK_BOARD.md

[阶段完结锁] 产品规划阶段已彻底结束。
建议: 清理当前上下文或开启新对话，使用 oms-discovery-architecture 进行技术选型和架构设计。
```

---

## Few-Shot 范例

### 正向范例 (Do)

**场景**: 电商订单管理系统的产品蓝图规划

```
Step 1 输出:
- 愿景文档: docs/0_discovery/vision_order_mgmt.md 已读取
- 核心问题: 商家依赖 Excel 管理订单，日均 100+ 单时频繁出错
- 目标用户: 中小电商店主，日均 50-500 单

Step 2 User Story Map:
[登录] → [查看订单] → [处理订单] → [发货] → [售后]
  |          |            |           |         |
US-001    US-003      US-005      US-007    US-009
US-002    US-004      US-006      US-008
─── MVP ───────────────────────────────────────────
US-001    US-003,004  US-005,006  US-007

Step 3 WBS:
| T-101 | DB Schema | architect | — | M |
| T-102 | 订单 CRUD API | backend | T-101 | L |
| T-103 | 订单列表页 | frontend | — | M |
| T-104 | 订单列表联调 | frontend | T-102, T-103 | S |
```

### 反向范例 (Don't)

```
错误: 跳过 Step 1 需求澄清，直接开始写 PRD
原因: 未确认用户真实需求，容易产出脱离实际的规划

错误: WBS 中所有任务都标注 Dependencies = 无
原因: 忽略依赖关系会导致 Orchestrator 并发分发互相冲突的任务

错误: PRD 输出完毕后自动开始写代码或设计数据库
原因: 违反阶段完结锁，产品规划和技术实现必须在不同上下文中执行
```
