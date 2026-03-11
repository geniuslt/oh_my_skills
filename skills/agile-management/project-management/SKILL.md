---
name: "oms:project-management"
description: 作为项目经理，负责管理需求梳理、任务拆解（Backlog）、进度追踪以及文档更新等宏观管理工作。
globs: ["docs/master/TASK_BOARD.md", "task.md", "README.md"]
---
需要进行任务分配、进度核对或生成 Sprint 计划时激活：
“/skill project-management 帮我将当前的待办事项转化为具体的子任务，并更新 TASK_BOARD.md”

# Skill: Project Management（全局项目管理）

负责多 Agent 协作项目的中后期全景概览与生命周期切换。本 Skill 包含 2 个子命令，帮助用户以“上帝视角”把控大局和阶段流转。

---

## 子命令一览

| 命令 | 用途 | 常见发生期 | 示例 |
|------|------|------------|------|
| `oms:status` | 快速查看项目当前进度报表 | 任何想查岗时 | oms:status |
| `oms:sprint-start [名称]` | 归档结转上个迭代，启动新 Sprint | 阶段切换时 | oms:sprint-start "Phase 3" |

---

## Technical Stack & Constraints (技术栈与约束)

> 💡 **提示**：项目管理技能的格式刚性约束。

- **框架/库版本**: 全局文档标准 (Markdown)
- **强制要求**:
  1. 必须优先读取项目根目录或指定 docs 目录下的看板文件。
  2. 任务状态更新（如 TODO -> IN_PROGRESS）必须写盘，不允许仅仅是在对话中口述。

---

## 一、oms:Status（进度查看）

快速穿透读取项目当前的运作网，输出格式化、带指标性的体检报告。当用户使用 `oms:status` 或询问“项目当前进度如何”时触发。

### 执行步骤

#### Step 1: 读取数据源

并行读取并收集：
1. `docs/master/TASK_BOARD.md` — 提取全部任务行状态及其上下文分布。
2. `.agents/memory/logs/` — 最近 3-5 个执行过的日志文件（捕获最新发生的阻塞或报错）。
3. `.agents/profiles/` — 列出当前招募了哪些角色的能力卡。

#### Step 2: 统计并绘图 (输出报表)

```
## 项目状态全景报告 — {今天日期}

### 当前周期: Phase {N} — {Sprint目标或名称}
**进度流出:** {DONE数}/{总打表数} ({完成百分比}%)

### 任务细分池 📊
| 状态门槛 | 任务池数量 | 对应编号 / 清单 |
|----------|------------|-----------------|
| ✅ DONE       | {N} | {任务ID列表} |
| 🔄 IN_PROGRESS | {N} | {任务ID列表} |
| ⛔ BLOCKED    | {N} | {任务ID列表} |
| 📋 TODO       | {N} | {任务ID列表} |

### 当前招募角色库 (已上阵的 Agent)
{列出 .agents/profiles/ 下所有发现的职位并用一句话归纳，如 "frontend: 负责 Web 视图"}

### ⚠️ 系统警报 (Risk/Blockers)
- {列出卡住整个项目的阻塞项，或最近反馈无法接续的报错}

### 建议的第一行动 (Next oms:Dispatch)
1. 💡 优先级最高: 执行 `oms:dispatch {角色} {排期靠最前、且依赖全满足的TODO}` — {对应的任务名称}
```

> **特殊分支预判**：
> - 如果找不到 `TASK_BOARD.md` → 引导用户使用 `init-agent-project` 并用 `project-discovery` 打底。
> - 如果所有记录均已经是 DONE 且无 TODO → 告知大圆满，强烈建议运行 `oms:sprint-start` 进行归档封号。
> - 如果目前任务池里什么执行任务都没有（可能在非常靠前的构思阶段） → 提示当前处于构思空窗期，可以用 `oms:conceive` 或 `oms:blueprint` 生成看板。

---

## 二、Sprint Start（启动新 Sprint）

初始化一个全新的短跑循环 (Sprint)，把过去陈旧的记忆进行安全冻结并归档，创建新任务的空白区块迎接长远规划。当一期的 TODO 全部或绝大部分已经清空（DONE）的时候，由用户调用或 Agent 建议触发。

### 执行步骤

#### Step 1: 读取现期态势

读取 `docs/master/TASK_BOARD.md`，统计当前旧跑道残缺没完成的（如有）遗留任务数。

#### Step 2: 收集新一轮蓝图主轴

交互询问人类主管：
- 本个新 Sprint 的总目标（通常用一句话浓缩）？
- 本次攻坚的核心策略或关注技术卡点是什么？
- 本期想要打下的需求 / 任务集？
- 是否做出了关键架构变更的决策？

#### Step 3: 进行历史安全冻结并封存工作区 (Archive)

1. 将 TASK_BOARD.md 里目前的现役 Sprint 标题拦腰划掉：改为 `~~{原名称}~~ ✅ DONE — {日期}`，同时在下方添加一段“本期丰碑摘要”用来记载产出。
2. **强制记忆清理法则 (Memory Sweeping)**：
   将 `.agents/memory/inbox/` 所有的派单与 `.agents/memory/logs/` 所有执行留存的文件，移交到新建文件夹 `.agents/memory/archive/sprint_{N}_{日期}/` 中。
   这会立刻腾空现在的工作区，防止新工作被旧日志长下文污染幻觉！

#### Step 4: 安装新起跑区块

在 TASK_BOARD 最顶部的活跃区域插入新 Sprint 声明区，将 Step 2 的答卷汇总并转移遗留任务过去，重新开始编排 TODO。

#### Step 5: 吹哨并输出确认函

```
## 🎉 大版本 Sprint {N} 现已启动引擎！

**远期目标:** {Sprint目标}
**待作战包:** {N} 个（其中包含 {遗留数} 个从上期转移的陈年战果）
**记忆宫殿刷新:** 旧有的 `inbox/` 和 `logs/` 杂草已被铲除，妥善保存在了 `archive/`。当前上下文极端干净！

**即将起飞的航线:** 使用 oms:dispatch {推荐角色} {刚洗出的首个P0任务ID}。
```


