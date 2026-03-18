---
oms:status: DONE
---

# [Architect] T-023c: 定义发布门禁与变更类型验证策略

> **优先级:** P0
> **前置:** T-023b ✅
> **分发时间:** 2026-03-18

---

## 任务目标

本任务要把 `T-023b` 已经整理好的 `Release Gate Shell` 输入信号，进一步收敛为可执行的发布门禁策略，明确什么情况下仓库可以进入公开发布准备，什么情况下必须阻断。  
你需要定义 `Gate A-E` 的最终判定口径，并把 `docs_only`、`install_pipeline`、`skill_content`、`release_candidate` 等变更类型映射到最小必要的验证组合。  
本任务的目标不是实现 CI、编写脚本或修复文档，而是把发布决策规则设计清楚，让后续 `T-023d`、`T-025`、`T-026`、`T-027`、`T-030`、`T-036` 等任务都能直接承接。  
请优先在现有 `docs/specs/system_interfaces.md` Draft 基础上增量完善，并在需要时对 `TASK_BOARD` 做最小必要的技术文案补充。

## 已有代码（勿修改，只读参考）

### `docs/specs/system_interfaces.md`
- `T-023b` 已补齐 `Install Pipeline`、`Level 0 / Level 1 / Level 2 Validation` 与 `Release Gate Shell`，并显式把 `Gate A-E` 与变更类型策略留给本任务继续定稿。

### `.agents/memory/logs/T-023b_architect_20260318.md`
- 上一跳已确认 `READY_FOR_T-023c` 是本任务的主要输入信号；你需要把证据包索引转成最终 `READY / NOT_READY / BLOCKED` 类判定口径。

### `docs/2_architecture/architecture.md`
- `T-023a` 已明确发布门禁属于独立的 `Release Gate` 层，且只允许在架构边界内定义策略，不要扩展到实现文件或产品文案。

### `docs/1_prd/prd_feature_open-source-launch.md`
- `FR-001` ~ `FR-006`、MVP / Should / Could 边界、首访路径与风险评估，是发布门禁必须保护的产品基线来源。

### `.agents/profiles/architect.md`
- 当前角色允许修改 `docs/specs/` 与最小必要的 `TASK_BOARD` 技术任务文案；禁止编写实现代码或改写已定稿 PRD。

## 后端 API / 接口约定

不适用外部 HTTP API。  
本任务需要定稿的系统策略接口至少包括：

### `Release Gate A-E Policy`
- 明确每个 Gate 的目标、输入证据、通过条件、阻断条件与允许的 warning。

### `Change Type Validation Mapping`
- 定义不同变更类型对应的最小必跑验证集合、可选增强验证与升级为 `release_candidate` 的条件。

### `Decision Output Contract`
- 定义发布决策输出状态，例如 `READY`、`NOT_READY`、`BLOCKED`，以及 blocker / warning 的归档口径。

## 需要创建 / 修改的文件

### `docs/specs/system_interfaces.md`（修改）
- 在现有 Draft 基础上补强以下内容：
  - 把 `Release Gate Shell` 收敛为最终 `Gate A-E` 门禁策略
  - 为每个 Gate 明确 `输入证据`、`通过条件`、`阻断条件`、`warning` 处理方式
  - 完整定义 `docs_only`、`install_pipeline`、`skill_content`、`release_candidate` 的验证映射
  - 明确 `READY / NOT_READY / BLOCKED` 等最终决策状态与归因规则
  - 说明哪些门禁输出交由 `T-023d` 落到 QA、CI、docs 和后续执行任务

### `docs/master/TASK_BOARD.md`（按需最小修改）
- 如门禁与验证映射收敛后发现 `T-023d`、`T-025`、`T-026`、`T-027`、`T-030`、`T-036` 的技术 AC 表述需要更精确，可做最小必要补充。
- 不要改写 `PM` 任务，也不要提前写入实现细节或具体修复方案。

## 测试要求

- 文档结构完整性自检：`system_interfaces.md` 中发布门禁章节至少覆盖 `Gate A` ~ `Gate E`、决策输出与变更类型映射，共不少于 `7` 个清晰小节。
- 门禁完整性检查：每个 Gate 都必须写清 `目标`、`输入证据`、`通过条件`、`阻断条件`、`warning 处理`，不得只写标题。
- 映射一致性检查：至少覆盖 `4` 类变更类型，并明确每类变更的最小必跑验证、可选增强验证和升级为正式发布候选的条件。
- 下游可承接性检查：至少点名 `T-023d`、`T-025`、`T-026`、`T-027`、`T-030`、`T-036` 中的 `4` 个任务，说明它们如何消费本次门禁结果。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/agile-management/discovery-architecture/SKILL.md`
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/architect.md`

## 验收标准 (AC)

- [ ] `docs/specs/system_interfaces.md` 完成增量更新，并保留文档元信息与 `Draft` 状态标记
- [ ] 文档明确给出 `Gate A`、`Gate B`、`Gate C`、`Gate D`、`Gate E` 共 `5` 个最终发布门禁的定义
- [ ] 上述 `5` 个 Gate 均明确写出 `输入证据`、`通过条件`、`阻断条件` 与 `warning` 处理规则
- [ ] 文档完整定义 `docs_only`、`install_pipeline`、`skill_content`、`release_candidate` 共 `4` 类变更类型的验证映射
- [ ] 文档明确给出最终决策状态（至少包含 `READY`、`NOT_READY`、`BLOCKED`）及其判定归因规则
- [ ] 至少完成 `T-023d` 与其他下游执行任务的 handoff 说明，使后续任务能直接沿用门禁策略
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 优先增量完善现有 `docs/specs/system_interfaces.md`，不要新建平行门禁文档。
2. **不要修改** `docs/1_prd/` 的已定稿 PRD；如果发现产品与门禁存在冲突，只记录待对齐点并在 handoff 中显式说明。
3. **不要编写或修改** `install.ps1`、`install.sh`、`test.ps1`、`test.sh`、`scripts/`、`.github/` 或其他发布实现文件。
4. 本任务只定义策略与映射，不负责把策略落成 QA 清单、CI 配置或具体 docs 改动；这些交由 `T-023d` 及其下游任务继续承接。
