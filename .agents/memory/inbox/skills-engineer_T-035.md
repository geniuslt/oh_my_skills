---
oms:status: DONE
---

# [Skills Engineer] T-035: 落地 docs 入口页与导航文档

> **优先级:** P1
> **前置:** T-034 ✅
> **分发时间:** 2026-03-21

---

## 任务目标
本任务要把 `T-034` 已经定义好的 docs 信息架构真正落成仓库中的 docs 单一入口页，让用户在完成 README 首访后，可以明确地选择“开始使用 / 深入理解 / 贡献 / 维护”四条路径中的任意一条继续阅读。你需要优先落地 `docs/index.md` 作为 docs landing page，并在必要时做最小入口补充，让 docs 层真正可导航。重点是导航页和阅读路径，不是重复 README 首屏或重写已有文档。

## 已有代码（勿修改，只读参考）
### `docs/1_prd/docs-navigation-ia.md`
- `T-034` 已明确推荐 `docs/index.md` 作为 docs 单一入口，并定义四类路径：`开始使用`、`深入理解`、`贡献`、`维护`。
- 本任务应直接承接其 IA 方案与 `T-035 Handoff`，不要重新发明结构。

### `.agents/memory/logs/T-034_pm_20260321.md`
- 已记录本次 IA 的关键结论：`docs/index.md` 只负责导航，不与 README 首访层重复；每条路径至少应有明确推荐文档。

### `README.md`
- 当前 README 已具备首访解释层，并已暴露 Quick Start、Example、Support、Roadmap、Changelog 等入口。
- 如需要新增 docs 入口，只允许做最小补充，不能稀释既有主链路。

### `docs/examples/reading-list-walkthrough.md`
- 该文档属于“开始使用 / 深入理解”的交界处，是 docs 导航中应明确推荐的现有内容之一。

### `ROADMAP.md` / `CHANGELOG.md`
- 这两个入口属于“维护”路径，应在 docs 导航中被清楚归类，但不应被误写成发布判定结论。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `docs/index.md`（新建）
- 新建 docs landing page，作为 `docs/` 的单一入口。
- 至少包含四类路径：
  - `开始使用`
  - `深入理解`
  - `贡献`
  - `维护`
- 每类路径至少包含：
  - 一句话说明这个分区解决什么问题
  - 2-4 个推荐文档入口
  - 一个“下一步看哪里”的明确跳转

### `README.md`（仅在必要时最小修改）
- 如需要补一条通往 `docs/index.md` 的入口，可做最小增量更新。
- 默认不改首屏，不扩写产品叙事。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成后将 `T-035` 状态回写为 `DONE` 并追加 handoff 记录；不得调整其他任务定义。

## 测试要求
- 至少完成以下 6 组检查，并在完成报告中记录：
- `docs/index.md` 已存在并可作为 docs 单一入口页。
- 用户从 docs 入口可明确选择“开始使用 / 深入理解 / 贡献 / 维护”四条路径之一。
- 每条路径至少有 2 个推荐文档可点。
- `docs/index.md` 不与 README、Example、Roadmap、Changelog、Contributing 重复职责。
- 如修改 `README.md`，入口补充保持最小，不稀释 `Quick Start -> Example -> Support` 主链路。
- 未改写当前 Windows `T-040` blocker 的既有事实。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/docs-navigation-ia.md`
- `.agents/memory/logs/T-034_pm_20260321.md`
- `README.md`
- `docs/examples/reading-list-walkthrough.md`
- `ROADMAP.md`
- `CHANGELOG.md`

## 验收标准 (AC)
- [ ] 已创建 `docs/index.md`，并作为 docs 单一入口页落地。
- [ ] 文档已覆盖“开始使用 / 深入理解 / 贡献 / 维护”四条路径。
- [ ] 每条路径至少提供 2 个推荐文档入口。
- [ ] `docs/index.md` 没有重复 README 首访层职责，而是承担 docs 递进导航层。
- [ ] 如对 README 有修改，改动保持最小且不稀释现有首访主链路。
- [ ] 文案未制造“Windows blocker 已解除”或“仓库已完全 READY 发布”的错误信号。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是 docs 导航落地任务，不要回退到 IA 规划层重新定义结构。
2. 你不是一个人在代码库里工作，不要回滚他人的改动；如发现并行变更，请基于当前状态兼容处理。
3. 不要修改脚本、CI、系统契约或测试文档。
4. `docs/index.md` 应优先做成清晰、轻量、可导航的 landing page，而不是内容聚合大杂烩。
