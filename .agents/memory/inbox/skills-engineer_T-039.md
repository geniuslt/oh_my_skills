---
oms:status: DONE
---

# [Skills Engineer] T-039: 落地 `ROADMAP.md` / `CHANGELOG.md` 入口

> **优先级:** P1
> **前置:** T-038 ✅
> **分发时间:** 2026-03-20

---

## 任务目标
本任务要把 `T-038` 已定义好的版本叙事结构真正落成仓库入口资产，让外部访客和回访用户能看见项目未来方向与已发生变化，而不必只依赖 README 首访说明。你需要创建 `ROADMAP.md` 与 `CHANGELOG.md`，并在 `README.md` 中增加清晰但不过载的入口链接。当前重点是“落地公开入口文件”，不是重新做产品规划，也不是提前生成正式 `Release notes`。

## 已有代码（勿修改，只读参考）
### `docs/1_prd/release-narrative-structure.md`
- `T-038` 已明确 `Roadmap`、`Changelog`、`Release notes` 三者的职责边界、链接关系和最小结构。
- 本任务应直接承接其 `T-039 Handoff`，不要重新发明结构。

### `.agents/memory/logs/T-038_pm_20260320.md`
- PM 已记录本次规划的关键结论：`README` 需要暴露 `Roadmap` / `Changelog` 入口；当前阶段优先落地 `ROADMAP.md` 与 `CHANGELOG.md`；`Release notes` 先保留结构规划。

### `README.md`
- 当前已有 `License`、`Security`、`Contributing`、`Support`、`Example` 等首访入口，但还没有 `Roadmap` / `Changelog` 入口。
- 本任务只能做最小入口增强，不能把版本治理说明塞进首屏主路径里。

### `docs/testing/release-smoke-checklist.md`
- 当前发布 blocker 仍是 Windows `T-040` 补验证据缺失。
- 本任务的文案不得制造“Windows blocker 已解除”或“仓库已完全 READY 发布”的错误信号。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `ROADMAP.md`（新建）
- 按 `T-038` 的方案落地项目方向入口。
- 建议采用 `Now / Next / Later` 或等价三段式。
- 至少包含：项目方向、当前阶段、后续增强、非承诺声明、反馈/贡献关联。

### `CHANGELOG.md`（新建）
- 按 `T-038` 的方案落地对外可见变化入口。
- 至少包含：记录原则、当前阶段/最新版本、按 `Added / Changed / Fixed / Docs` 或等价分类的变更条目。
- 只能记录对外可感知的关键公开变化，不要把内部任务流转逐条照搬成流水账。

### `README.md`（最小修改）
- 在合适位置新增 `Roadmap` / `Changelog` 可见入口。
- 保持 `README -> Quick Start -> Example -> Support` 主链路不被稀释。
- 不要增加过长版本治理说明。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成后将 `T-039` 状态回写为 `DONE` 并追加 handoff 记录；不得调整其他任务定义。

## 测试要求
- 至少完成以下 6 组检查，并在完成报告中记录：
- 静态检查 `README.md` -> `ROADMAP.md` 链接可达。
- 静态检查 `README.md` -> `CHANGELOG.md` 链接可达。
- 文档边界检查：`ROADMAP.md` 讲未来方向，`CHANGELOG.md` 讲已发生变化，两者不互相重叠。
- 文案口径检查：未制造“Windows blocker 已解除”或“当前已 READY 发布”的错误信号。
- `CHANGELOG.md` 内容检查：不把内部任务流转逐条搬成对外 changelog。
- 如对 `Release notes` 有预留，只能是结构或命名约定，不能伪造正式发布说明。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/release-narrative-structure.md`
- `.agents/memory/logs/T-038_pm_20260320.md`
- `README.md`
- `docs/testing/release-smoke-checklist.md`

## 验收标准 (AC)
- [ ] 已创建 `ROADMAP.md` 与 `CHANGELOG.md`。
- [ ] `README.md` 中已新增清晰可见的 `Roadmap` / `Changelog` 入口。
- [ ] `ROADMAP.md` 与 `CHANGELOG.md` 职责不重叠，分别承接未来方向与历史变化。
- [ ] 文案未制造“Windows blocker 已解除”或“已完全 READY 发布”的错误信号。
- [ ] 如预留 `Release notes`，仅是结构约定，不是正式发布说明。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是文档入口落地任务，不要回退到产品规划层重新定义职责边界。
2. 你不是一个人在代码库里工作，不要回滚他人的改动；如发现并行变更，请基于当前状态兼容处理。
3. 不要修改 `docs/specs/system_interfaces.md`、`docs/testing/*`、脚本或 CI 配置。
4. 当前 `T-040` 仍是 Windows 补验 blocker；不要在 `ROADMAP.md`、`CHANGELOG.md` 或 `README.md` 中暗示 blocker 已被解除。
