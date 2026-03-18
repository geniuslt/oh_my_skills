---
oms:status: DONE
---

# [Architect] T-023b: 锁定 Install / Validation / Eval 系统契约

> **优先级:** P0
> **前置:** T-023a ✅
> **分发时间:** 2026-03-18

---

## 任务目标

本任务要把 `T-023a` 已锁定的模块边界，进一步收敛成 `oh_my_skills` 仓库内部可执行的系统契约，重点覆盖 `Install Pipeline`、分层 `Validation` 与 `Skill Quality Eval` 的输入输出、工件边界和职责归属。  
你需要在现有 `docs/specs/system_interfaces.md` Draft 基础上增量完善，而不是另起平行契约文档。  
本任务需要补齐 `Level 1` 安装 / 仓库级验证层，并把 `Release Gate` 定义为发布总验收的契约壳层与证据汇聚接口。  
注意：`T-023b` 负责锁定「系统契约是什么」，但**不负责**拍板 `Gate A-E` 的最终门禁策略与变更类型映射；这些属于后续 `T-023c` 的主责任范围。

## 已有代码（勿修改，只读参考）

### `docs/2_architecture/architecture.md`
- `T-023a` 已定义 `6` 层模块拓扑、目录职责、模块间流向，以及 `T-023b` / `T-023c` / `T-023d` 的承接边界；本任务必须沿用这套口径，不要回写模块边界。

### `docs/specs/system_interfaces.md`
- 当前已有 `Install Pipeline`、`Static Validation`、`Skill Quality Eval`、`Release Gate` 与变更类型映射草稿，但仍缺少 `Level 1 Validation` 的正式定义，且 `Release Gate` 与 `T-023c` 的职责边界需要收敛。

### `docs/1_prd/prd_feature_open-source-launch.md`
- `FR-004` 已明确要求建立 `install.ps1` / `install.sh` 与 Quick Start 的可复现验证路径；本任务需要把这些产品约束转成技术契约，而不是回写 PRD。

### `.agents/memory/logs/T-023_pm_20260318.md`
- PM 已确认当前无产品阻塞，若出现产品与技术边界冲突，应在契约文档中显式记录并交给后续 handoff，而不是擅自修改 `docs/1_prd/`。

### `.agents/memory/logs/T-023a_architect_20260318.md`
- `T-023a` 已完成模块边界收敛，并明确指出本任务应承接 `Install / Static Validation / Skill Eval` 三条链路的契约细化。

### `.agents/profiles/architect.md`
- 当前角色允许修改 `docs/2_architecture/`、`docs/specs/` 和最小必要的 `TASK_BOARD` 技术任务文案；禁止编写实现代码或改写已定稿 PRD。

## 后端 API / 接口约定

不适用外部 HTTP API。  
本任务需要锁定的是仓库内部系统契约，至少覆盖以下接口视图：

### `Install Pipeline Contract`
- 定义输入源目录、生成工件、用户全局目录写入边界、重复执行语义、跨平台一致性要求。

### `Validation Levels Contract`
- 明确 `Level 0`、`Level 1`、`Level 2` 的职责范围、输入输出、产物、失败信号与彼此边界。

### `Release Gate Shell Contract`
- 仅定义发布总验收接口的输入证据、输出状态、blocker / warning 归类和下游 handoff，不在本任务内定稿 `Gate A-E` 细则。

## 需要创建 / 修改的文件

### `docs/specs/system_interfaces.md`（修改）
- 在现有 Draft 基础上补强以下内容：
  - `Install Pipeline` 契约的输入、输出、幂等 / 增量语义、平台边界与禁止覆盖项
  - `Level 0 Validation`、`Level 1 Validation`、`Level 2 Validation` 的正式定义
  - 每个验证层的触发条件、证据工件、退出信号与不负责事项
  - `Release Gate` 作为总验收壳层的输入 / 输出接口与职责边界
  - 与 `T-023c`、`T-023d` 的 handoff 输入说明

### `docs/master/TASK_BOARD.md`（按需最小修改）
- 如你在契约收敛后发现 `T-023b` / `T-023c` / `T-023d` 的技术描述仍有歧义，可做最小必要的 AC 文案补充。
- 不要改写 `PM` 任务，也不要提前把 `QA` / `Skills Engineer` 的实现方案写进任务表。

## 测试要求

- 文档结构完整性自检：`system_interfaces.md` 至少覆盖 `5` 个核心契约部分，标题层级清晰且无平行冲突章节。
- 契约完整性检查：至少为 `Install Pipeline`、`Level 0`、`Level 1`、`Level 2`、`Release Gate Shell` 各写清 `输入`、`输出`、`职责/边界` 与 `失败/状态信号`。
- 边界一致性检查：至少交叉核对 `3` 份文档，分别是 `prd_feature_open-source-launch.md`、`architecture.md`、`system_interfaces.md`，不得出现产品目标、架构边界与契约定义互相冲突。
- 下游可承接性检查：明确点名 `T-023c` 与 `T-023d` 的输入项，保证后续任务能直接沿用本次契约结果。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/agile-management/discovery-architecture/SKILL.md`
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/architect.md`

## 验收标准 (AC)

- [ ] `docs/specs/system_interfaces.md` 完成增量更新，并保留文档元信息与 `Draft` 状态标记
- [ ] 文档至少明确 `Install Pipeline`、`Level 0 Validation`、`Level 1 Validation`、`Level 2 Validation`、`Release Gate Shell` 共 `5` 个核心契约部分
- [ ] 上述 `5` 个契约部分均明确写出 `输入`、`输出`、`职责边界` 与 `失败 / 状态信号`
- [ ] 文档明确声明 `T-023b` 只锁定系统契约，不在本任务中定稿 `Gate A-E` 门禁策略与变更类型验证映射；这两部分交由 `T-023c` 继续承接
- [ ] 至少完成 `T-023c`、`T-023d` 两个下游任务与当前契约结果的 handoff 说明
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 优先增量完善现有 `docs/specs/system_interfaces.md`，不要新建平行契约文档。
2. **不要修改** `docs/1_prd/` 的已定稿 PRD；若发现歧义，只记录待对齐点并在 handoff 中显式说明。
3. **不要编写或修改** `install.ps1`、`install.sh`、`test.ps1`、`test.sh`、`scripts/`、`bin/` 等实现文件。
4. `Release Gate` 在本任务中只定义总验收接口壳层，不要提前把 `Gate A-E` 的最终判定规则写死。
