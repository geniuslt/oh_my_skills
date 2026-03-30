# `oh_my_skills` 开源发布准备架构方案

> **状态:** Draft
> **负责人:** Architect
> **日期:** 2026-03-18
> **关联 PRD:** `docs/1_prd/prd_feature_open-source-launch.md`

---

## 1. 架构定位

`oh_my_skills` 不属于典型的 Web 服务、移动端 App 或游戏客户端工程。  
它的真实技术定位是：

**一个以 `Skill` 为核心资产、以 `Markdown + PowerShell + Bash` 为主要实现形态、以多工具分发与 `Skill-Creator Eval` 为质量闭环的文档与脚本驱动型 monorepo。**

因此，本阶段的技术设计重点不是数据库 Schema 或 HTTP API，而是：

- 目录职责边界
- 安装与分发链路
- 静态结构验证与 `Skill-Creator Eval` 的分层验证体系
- 发布前总验收门禁

本任务只锁定仓库的模块边界与目录职责，不提前定稿 `docs/specs/system_interfaces.md` 的正式契约细节；后续 `T-023b` 将在本架构边界内继续细化安装、验证与评估契约。

## 2. 顶层模块拓扑

```mermaid
graph TD
    A[Source Assets Layer\nrules/ skills/ templates/] --> B[Build & Install Layer\ninstall.ps1 install.sh scripts/ bin/]
    A --> C[Static Validation Layer\ntest.ps1 test.sh]
    A --> D[Skill Quality Eval Layer\nSkill-Creator Eval / benchmark / feedback]
    B --> E[Distribution Artifacts\nuser global dirs]
    C --> F[Release Gate]
    D --> F
    B --> F
    G[Docs & Publishing Layer\nREADME docs/ .github/ LICENSE etc.] --> F
    H[Governance & Handoff Layer\nTASK_BOARD / inbox / logs] --> F
    F --> I[Open Source Release Readiness]
```

## 3. 模块职责边界

### 3.1 Source Assets Layer

**目录**
- `rules/`
- `skills/`
- `templates/`

**职责**
- 保存仓库的原始内容资产
- 定义全局规则、正式 Skill 与模板骨架
- 为安装、验证、发布层提供唯一可信输入

**不负责**
- 安装执行
- 发布门禁裁决
- 对外分发产物的生成

**数据 / 工件流向**
- 向 `Build & Install Layer` 提供安装输入
- 向 `Static Validation Layer` 提供结构检查对象
- 向 `Skill Quality Eval Layer` 提供评估对象与内容基线

### 3.2 Build & Install Layer

**文件**
- `install.ps1`
- `install.sh`
- `scripts/` 中与构建、索引生成相关的脚本
- `bin/` 产物目录

**职责**
- 从源资产生成各工具适配产物
- 将内容以合并策略投递到用户本机的全局工具目录
- 保持 Windows 与 Unix-like 平台语义一致

**不负责**
- 判定 Skill 内容质量
- 对 README / docs 进行质量评估

**数据 / 工件流向**
- 从 `Source Assets Layer` 消费源内容
- 向用户本机全局目录输出合并结果
- 向 `Release Gate` 反馈安装 smoke 的前置工件与执行摘要

### 3.3 Static Validation Layer

**文件**
- `test.ps1`
- `test.sh`

**职责**
- 快速验证仓库内 Skill 的结构完整性
- 发现 YAML frontmatter、章节结构、`TEST_SCENARIOS.md` 等静态问题
- 作为最便宜的第一道质量门

**不负责**
- 判断 Skill 改动是否真正变好
- 替代安装验证与人工评审

**数据 / 工件流向**
- 从 `Source Assets Layer` 读取 `SKILL.md`、`TEST_SCENARIOS.md` 与目录结构
- 向 `Release Gate` 输出 PASS / WARN / ERROR 统计与退出码
- 为 `T-023c` 提供最小验证基线信号

### 3.4 Skill Quality Eval Layer

**外部依赖**
- `~/.claude/skills/skill-creator/SKILL.md`
- `~/.claude/skills/skill-creator/scripts/`
- `~/.claude/skills/skill-creator/eval-viewer/`

**职责**
- 用 `with-skill vs baseline / old-skill` 方式验证 Skill 改动质量
- 评估 assertions、trigger 准确率、benchmark 与人工反馈
- 形成 `Skill` 内容迭代的正式闭环

**定位**
- 正式定义为 **Level 2 Validation**

**不负责**
- 安装脚本 smoke test
- 社区健康文件存在性检查
- 发布门禁的最终裁决

**数据 / 工件流向**
- 读取 `Source Assets Layer` 的 Skill 内容与测试场景
- 写出 `benchmark.*`、`feedback.json`、`eval_assessment.md` 等评估工件
- 向 `Release Gate` 提供质量证据，供 `T-023c` 决定是否可进入发布候选

### 3.5 Docs & Publishing Layer

**目录 / 文件**
- `README.md`
- `docs/`
- `.github/`（后续）
- `LICENSE`
- `SECURITY.md`
- `CONTRIBUTING.md`
- `CODE_OF_CONDUCT.md`

**职责**
- 构成开源首访路径
- 对外表达项目定位、使用方式、贡献方式与信任底座
- 为发布门禁提供可见入口和发布材料

**不负责**
- 定义 `install.*` 的执行细节
- 定义 `Skill-Creator Eval` 的评估算法
- 替代 `docs/specs/system_interfaces.md` 的系统契约内容

**数据 / 工件流向**
- 消费 PRD 已确定的首访路径与范围边界
- 向 `Release Gate` 提供 README、社区健康文件和 docs 导航状态
- 向外部访客输出使用入口、贡献入口与信任入口

### 3.6 Governance & Handoff Layer

**目录 / 文件**
- `docs/master/TASK_BOARD.md`
- `.agents/memory/inbox/`
- `.agents/memory/logs/`
- `.agents/profiles/`

**职责**
- 维护任务状态、职责分发与交接记录
- 记录本次架构决策、后续任务依赖与验收状态
- 为 `T-023b`、`T-023c`、`T-023d` 提供可追踪的承接上下文

**不负责**
- 产出业务实现
- 改写产品 PRD
- 替代正式系统契约与发布门禁本身

**数据 / 工件流向**
- 从架构层接收模块边界、风险项与 handoff 输入
- 向 `TASK_BOARD` 写入最小必要的技术任务信息
- 向 `inbox` / `logs` 写入任务状态与执行证据

## 4. 核心架构决策

### 决策 A: 保持 `PowerShell + Bash` 双脚本体系

**选择**
- 继续维护 `install.ps1` / `install.sh`
- 继续维护 `test.ps1` / `test.sh`

**理由**
- 当前仓库本身已具备双脚本基础
- 不额外引入 Node.js / Python 作为仓库基础依赖，能降低首次接入门槛
- 更符合开源准备阶段对「轻依赖、强可复现」的要求

### 决策 B: 将 `Skill-Creator Eval` 正式纳入验证架构

**选择**
- `Skill-Creator Eval` 不再被视为临时外部流程，而是正式质量子系统

**理由**
- 当前仓库的核心资产是 Skill，而不是运行时服务
- 结构正确不等于内容有效，必须有第二层验证
- 仓库历史任务已经多次以 `pass_rate`、`trigger eval` 和 benchmark 为核心验收信号

### 决策 C: 验证采用分层门禁，而非单一测试

**选择**
- Level 0: 静态结构验证
- Level 1: 安装 / 仓库级验证
- Level 2: Skill 内容质量验证
- Release Gate: 发布前总验收

**理由**
- README、安装脚本、Skill 内容、社区健康文件属于不同风险面
- 单一验证手段无法覆盖所有发布风险

### 决策 D: 契约文档采用 `system_interfaces.md`

**选择**
- 本项目优先产出内部系统契约，而非外部 API 契约

**理由**
- 当前项目没有需要公开设计的仓库级 HTTP API
- 更重要的是定义目录、脚本、工件、验证和发布门禁之间的协作关系

### 决策 E: 用治理层承接任务流转，而不是把状态塞进实现层

**选择**
- `TASK_BOARD`、`inbox`、`logs` 作为任务治理与交接的唯一写入口

**理由**
- 架构边界与任务状态是两类不同信息，混写会让实现目录承担额外认知负担
- 本仓库的交付节奏高度依赖阶段化 handoff，治理层必须独立可追踪
- 这样后续 `T-023b` ~ `T-023d` 可以直接复用当前边界，不需要回头重定层级

## 5. 模块间流向

1. `Source Assets Layer` 产出 Skill 原始内容，供安装、静态验证和评估三条链路复用。
2. `Build & Install Layer` 将源资产转成用户本机可用的分发结果，并把 smoke 结果交给 `Release Gate`。
3. `Static Validation Layer` 先拦截结构类问题，减少无效安装和无效评估成本。
4. `Skill Quality Eval Layer` 只处理内容质量与效果证据，不直接裁决发布。
5. `Docs & Publishing Layer` 提供首访、信任与协作入口，补齐外部用户的理解路径。
6. `Governance & Handoff Layer` 固化任务状态、风险项和决策上下文，保证 `T-023b`、`T-023c`、`T-023d` 能沿同一口径继续推进。

## 6. 下游 handoff

### `T-023b` 的输入边界
- 继承本次定义的 6 层模块拓扑与目录职责
- 在 `Install / Static Validation / Skill Eval` 三条链路上补齐契约语义
- 只落到 `docs/specs/system_interfaces.md` 的草拟契约，不回写模块边界

### `T-023c` 的输入边界
- 基于 `T-023b` 的契约结果，定义 Release Gate 的判定条件
- 将 `docs/`、社区健康文件、安装验证和 Skill 质量证据映射到发布门禁
- 只补发布门禁策略，不扩展业务实现范围

### `T-023d` 的输入边界
- 将 `T-023c` 的门禁口径映射成 QA、CI 与 docs 落地任务
- 明确哪些验证必须在人工 walkthrough、脚本 smoke 或 CI 中体现
- 只做任务映射与依赖拆解，不回到架构重新定义

## 7. 技术风险与缓解

| 风险 | 影响 | 可能性 | 缓解措施 |
|------|------|--------|---------|
| Windows 与 Unix-like 脚本行为漂移 | 高 | 中 | 关键路径保持双端等价语义，并为安装与验证建立共同 smoke checklist |
| `Skill-Creator Eval` 依赖本机外部目录，CI 不易完整复现 | 高 | 高 | 将其拆分为本地完整模式与仓库内可自动化模式，分别定义最小要求 |
| README、示例、验证策略缺乏统一主线 | 高 | 中 | 由 PRD 统一定义目标用户与主路径，由架构文档锁定门禁与依赖关系 |
| 开源发布前过早引入过多增强项 | 中 | 中 | 严格按 `P0 / P1 / P2` 分阶段推进，先做 release gate 所需最小集合 |
| 治理信息与实现信息边界混淆 | 中 | 中 | 通过独立的 Governance & Handoff Layer 固化 `TASK_BOARD` / `inbox` / `logs` 的写入边界 |

## 8. 边界对齐点

- 与 PRD 一致：本架构只服务开源发布准备与首访闭环，不把仓库定位成 HTTP 服务或 App 工程。
- 与 `system_interfaces.md` 一致：当前只定义模块边界、输入输出与流向，不在本任务中定稿正式契约。
- 暂无发现需要回写 PRD 的冲突点；若后续契约细化发现歧义，应由 `T-023b` 在系统契约层处理，而不是回到本文件改写产品边界。

---

## 9. 文档分层架构 (Doc Tiered Architecture)

> **日期:** 2026-03-27
> **关联 PRD:** `docs/1_prd/prd_feature_doc-tiered-architecture.md`
> **关联愿景:** `docs/0_discovery/vision_feature_doc-tiered-architecture.md`
> **影响模块:** Governance & Handoff Layer (3.6)

### 9.1 问题背景

Governance & Handoff Layer 的 `TASK_BOARD.md` 随迭代持续膨胀（当前 324 行），其中 ~80% 是已归档的历史信息。该层原有设计未考虑信息的时效性分层，导致人类和 Agent 每次都必须加载全量内容。

### 9.2 架构改造：冷热二层分离

在 `docs/master/` 下引入 `archive/` 子目录，将 Governance & Handoff Layer 的存储从单文件扩展为分层结构：

```
docs/master/
├── TASK_BOARD.md              ← 热区（当前 Sprint + Backlog）
└── archive/
    ├── INDEX.md               ← 轻量索引（每 Phase 一行）
    └── phase_{N}.md           ← 各 Phase 完整归档（自包含）
```

**热区 (Hot):** `TASK_BOARD.md` 仅保留当前 Sprint 任务、Backlog、当前 Handoff History，以及一行归档摘要指向索引。目标稳定在 ~100 行以内。

**冷区 (Cold):** `archive/phase_{N}.md` 各自包含对应 Phase 的完整任务表、关键决策、Handoff History，可独立阅读。通过 `INDEX.md` 索引导航。

### 9.3 对 Governance & Handoff Layer 的影响

原有描述（3.6 节）中的数据/工件流向新增一条：

- 向 `archive/` 归档已完成 Phase 的完整历史，并维护索引

**不变的部分：**
- `TASK_BOARD.md` 仍是任务状态的 SSOT
- `.agents/memory/inbox/` 和 `.agents/memory/logs/` 本次不变
- `.agents/profiles/` 本次不变

### 9.4 对 Orch Skill 体系的影响

| Skill | 影响 | 改动性质 |
|-------|------|---------|
| `orch-sprint-start` | 新增 Step 2.5 归档外迁逻辑 | 主改造 |
| `orch-dispatch` | 无影响 — 操作对象始终在热区 | 无需改动 |
| `orch-verify` | 无影响 — 验收对象始终在热区 | 无需改动 |
| `orch-status` | 统计范围限定热区；历史对比需按需加载归档 | 小幅适配 |

### 9.5 核心架构决策

#### 决策 F: 冷热二层而非三层

**选择:** MVP 仅设 Hot/Cold 二层，不设 Warm 层。

**理由:**
- 当前 Phase 归档粒度足够粗（整个 Phase 一次性归档），不存在"部分热、部分冷"的中间态
- 二层已能将热区从 324 行降至 ~100 行，满足 50%+ token 下降目标
- 后续若需要温区，可在 Cold 层内进一步细分，不影响热区设计

#### 决策 G: 归档以 Phase 为单位而非逐任务

**选择:** 按完整 Phase 归档，不支持单任务级别的归档。

**理由:**
- Phase 是自然的阶段边界，与 Sprint 轮转时机对齐
- 逐任务归档会导致归档文件碎片化，增加索引复杂度
- 一个 Phase 内的任务、决策、Handoff 天然关联，拆开反而丢失上下文

#### 决策 H: Handoff History 随 Phase 归档而非独立存储

**选择:** Handoff History 按日期切割后归入对应 Phase 的归档文件。

**理由:**
- Handoff 记录与任务执行紧密关联，放在一起才有完整上下文
- 独立存储 Handoff 会创建另一个持续膨胀的文件
- 跨 Phase 的切割日期段落允许冗余复制到两个归档文件，保证各自完整性

### 9.6 下游 handoff

- **T-041** 承接本节设计，产出归档目录规范、归档文件模板、热区 TASK_BOARD 模板的定稿文件
- **T-042** 基于 T-041 的模板执行首次迁移
- **T-043** 将 Step 2.5 归档逻辑固化到 `orch-sprint-start` 的 SKILL.md 和 references/
