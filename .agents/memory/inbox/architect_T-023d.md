---
oms:status: DONE
---

# [Architect] T-023d: 将技术契约映射到 QA / CI / docs 落地任务

> **优先级:** P0
> **前置:** T-023c ✅
> **分发时间:** 2026-03-19

---

## 任务目标

本任务要把 `T-023c` 已定稿的发布门禁、决策状态与变更类型验证策略，翻译成后续团队可以直接执行的 QA、CI 与 docs 落地任务清单。  
重点不是再次修改 `Gate A-E` 的策略本身，而是明确「哪些门禁信号由谁负责、落到哪个任务、依赖什么前置、产出什么证据」。  
你需要在现有技术文档基础上增量补齐实施映射，使 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036` 等任务都能直接承接，不再各自重新解释门禁。  
本任务只负责任务映射与依赖拆解，不编写实现代码，也不越权改写产品需求。

## 已有代码（勿修改，只读参考）

### `docs/specs/system_interfaces.md`
- `T-023b` 与 `T-023c` 已完成 `Install Pipeline`、`Level 0 / Level 1 / Level 2 Validation`、`Gate A-E`、`READY / NOT_READY / BLOCKED` 与 `4` 类变更类型映射；本任务需要基于这些既定策略继续落地任务映射。

### `.agents/memory/logs/T-023c_architect_20260318.md`
- 上一跳已明确 `T-023d` 的主职责是把门禁结果转成 QA、CI 与 docs 的执行任务，而不是再定稿策略。

### `docs/2_architecture/architecture.md`
- `T-023a` 已锁定 `Governance & Handoff Layer` 和 `Release Gate` 在仓库里的职责边界；本任务需要沿用这条边界，不要回到架构层重写模块拓扑。

### `docs/1_prd/prd_feature_open-source-launch.md`
- `FR-001` ~ `FR-006`、MVP / Should / Could 边界和首访路径，是映射 QA、docs 和发布准备任务时必须保护的产品基线。

### `docs/master/TASK_BOARD.md`
- 当前 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036` 已存在，但仍缺少统一的技术契约到执行任务的依赖说明。

### `.agents/profiles/architect.md`
- 当前角色允许修改 `docs/specs/` 和最小必要的 `TASK_BOARD` 技术任务文案；禁止编写实现代码或改写已定稿 PRD。

## 后端 API / 接口约定

不适用外部 HTTP API。  
本任务需要锁定的内部交接接口至少包括：

### `Gate-to-Task Mapping Contract`
- 把 `Gate A-E` 与 `READY / NOT_READY / BLOCKED` 映射成具体任务、责任角色、前置依赖和交付证据。

### `Evidence Ownership Contract`
- 明确 QA、CI、docs、社区健康文件、README / 示例等证据由哪个任务提供、在哪个阶段产生。

### `Execution Sequence Contract`
- 定义从 `T-023d` 往后到 `T-036` 的最小执行顺序、并行边界和阻塞关系。

## 需要创建 / 修改的文件

### `docs/specs/system_interfaces.md`（修改）
- 在现有 Draft 基础上补强以下内容：
  - 新增从 `Gate A-E` 到具体执行任务的映射说明
  - 明确 `READY / NOT_READY / BLOCKED` 对下游任务流转的影响
  - 说明哪些证据归属 `PM`、`Skills Engineer`、`QA` 或后续 `CI` 任务
  - 补齐 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036` 的消费边界与依赖说明

### `docs/master/TASK_BOARD.md`（按需最小修改）
- 如门禁到任务映射收敛后发现 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036` 的技术 AC 或依赖表述仍有歧义，可做最小必要补充。
- 不要改写 `PM` 的任务定义，也不要提前加入未在当前 Sprint 中确认的实现任务。

## 测试要求

- 文档结构完整性自检：`system_interfaces.md` 中新增的落地映射内容至少覆盖 `任务映射`、`证据归属`、`执行顺序 / 阻塞关系` 共 `3` 个清晰部分。
- 映射完整性检查：至少点名并解释 `7` 个下游任务，即 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036`，说明它们分别承接哪个 Gate 或决策输出。
- 依赖一致性检查：至少交叉核对 `prd_feature_open-source-launch.md`、`architecture.md`、`system_interfaces.md` 与 `TASK_BOARD.md` 共 `4` 份文档，确保任务依赖与产品 / 架构边界不冲突。
- 可执行性检查：至少明确 `2` 组可并行任务与 `2` 条必须串行的阻塞链路，保证后续分发时可直接使用。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/agile-management/discovery-architecture/SKILL.md`
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/architect.md`

## 验收标准 (AC)

- [ ] `docs/specs/system_interfaces.md` 完成增量更新，并保留文档元信息与 `Draft` 状态标记
- [ ] 文档明确给出 `Gate A-E` 到至少 `7` 个下游执行任务的映射关系
- [ ] 文档明确写出 `READY`、`NOT_READY`、`BLOCKED` 对后续任务流转与阻塞处理的影响
- [ ] 至少明确 `T-025`、`T-026`、`T-027`、`T-030`、`T-031`、`T-032`、`T-036` 的责任边界、输入证据与输出产物
- [ ] 至少定义 `2` 组可并行任务和 `2` 条必须串行的执行链路，供后续分发直接使用
- [ ] 如 `TASK_BOARD` 需要增量补充，修改必须保持最小必要且不越权改写产品任务
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 优先增量完善现有 `docs/specs/system_interfaces.md`，不要新建平行的执行映射文档。
2. **不要修改** `docs/1_prd/` 的已定稿 PRD；若发现冲突，只记录待对齐点并在 handoff 中显式说明。
3. **不要编写或修改** `install.ps1`、`install.sh`、`test.ps1`、`test.sh`、`scripts/`、`.github/`、`README.md` 或任何实现文件。
4. 本任务只做任务映射与依赖拆解，不直接产出 QA checklist、CI 配置或 docs 内容正文；这些交由下游任务继续承接。
