---
oms:status: DONE
---

# [Architect] T-023a: 锁定仓库模块边界与目录职责

> **优先级:** P0
> **前置:** T-023 ✅
> **分发时间:** 2026-03-18

---

## 任务目标

本任务要把 `T-023` 已经定义好的开源发布产品边界，转成 `oh_my_skills` 仓库在技术层面的模块边界与目录职责说明。  
重点不是补更多产品需求，而是明确这个仓库作为「文档与脚本驱动型 monorepo」时，哪些层负责什么、哪些层不负责什么，以及它们如何共同支撑开源发布最小可发布基线。  
你需要在现有架构草稿基础上做增量收敛，确保后续 `T-023b`、`T-023c`、`T-023d` 能把系统契约、release gate 和落地任务继续接上，而不是重新定义边界。  
本任务只锁定模块边界与目录职责，不要越权把 `docs/specs/` 的系统契约在本任务里一次写完。

## 已有代码（勿修改，只读参考）

### `docs/1_prd/prd_feature_open-source-launch.md`
- `T-023` 产出的产品主线与边界定义，已经明确 Persona、首访路径、`MVP / 非范围 / 后续增强` 以及 `T-023a` ~ `T-023d` 的下游 handoff 关系。

### `.agents/memory/logs/T-023_pm_20260318.md`
- `PM` 对 `T-023` 的执行日志，说明了哪些边界已经锁定，哪些冲突需要由 `Architect` 继续承接。

### `docs/2_architecture/architecture.md`
- 当前已有架构草稿，已经包含定位、初始模块拓扑、分层思路和若干技术风险。请优先在这份草稿上增量完善，而不是新建平行文档。

### `docs/specs/system_interfaces.md`
- 这是后续 `T-023b` 的系统契约草稿，可用于理解下一跳承接方向，但在本任务中应作为只读参考。

### `.agents/profiles/architect.md`
- 当前角色权限边界与标准作业流，必须严格遵守。

### `docs/master/TASK_BOARD.md`
- 当前 Sprint 任务链已经切到 Phase 5，`T-023a` 是开源发布准备主线的第一个 `P0` 技术任务。

## 后端 API / 接口约定

不适用。  
本任务不设计外部 HTTP API，而是锁定仓库内部的模块拓扑、目录职责和后续系统契约的输入边界。

## 需要创建 / 修改的文件

### `docs/2_architecture/architecture.md`（修改）
- 在现有 Draft 基础上补强以下内容：
  - 仓库的技术定位与顶层模块拓扑
  - 至少 `5` 个模块 / layer 的职责与非职责边界
  - 每个模块关联的核心目录 / 文件范围
  - 模块之间的数据 / 工件 / 验证流向
  - 与开源发布主线的关系，以及对 `T-023b` / `T-023c` / `T-023d` 的 handoff 输入

### `docs/master/TASK_BOARD.md`（按需增量修改）
- 如你在收敛架构边界时发现 `T-023b`、`T-023c`、`T-023d` 的任务表述需要更精确，可做最小必要的技术文案补充。
- 不要重写 `PM` 任务，也不要提前改写 `T-024` 之后的产品或执行细节。

## 测试要求

- 文档结构完整性自检：`architecture.md` 至少覆盖 `6` 个核心章节，标题层级清晰。
- 拓扑完整性检查：至少定义 `5` 个模块 / layer，且每个模块都同时写清 `职责` 与 `不负责`。
- 边界一致性检查：至少核对 `T-023` PRD、`architecture.md` 与 `system_interfaces.md` 三者的边界口径，不允许出现产品说法与架构定位冲突。
- 下游可承接性检查：至少点名 `T-023b`、`T-023c`、`T-023d` 的输入边界，确保后续任务能直接沿用。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/agile-management/discovery-architecture/SKILL.md`
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/architect.md`

## 验收标准 (AC)

- [ ] `docs/2_architecture/architecture.md` 完成更新，并保留文档元信息与 Draft 状态标记
- [ ] 架构文档至少包含 `架构定位`、`顶层模块拓扑`、`模块职责边界`、`核心架构决策`、`技术风险`、`下游 handoff` 共 `6` 个核心部分
- [ ] 至少定义 `5` 个模块 / layer，且每个模块都明确写出对应目录 / 文件范围、职责与不负责事项
- [ ] 文档明确说明 `T-023a` 只锁定模块边界，不在本任务内拍板 `system_interfaces` 细节；`T-023b`、`T-023c`、`T-023d` 的承接输入可被后续直接使用
- [ ] 至少完成 `3` 个下游任务（`T-023b`、`T-023c`、`T-023d`）与当前架构边界的映射说明
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 优先增量完善现有 `docs/2_architecture/architecture.md`，不要新建平行架构文档。
2. **不要修改** `docs/1_prd/` 的已定稿 PRD；若发现冲突，只记录待对齐点并在文档中显式交接。
3. **不要提前修改** `docs/specs/system_interfaces.md` 的正式契约内容；那是 `T-023b` 的主责任范围。
4. **不要修改** `skills/`、`scripts/`、`bin/` 或其他发布实现目录。
