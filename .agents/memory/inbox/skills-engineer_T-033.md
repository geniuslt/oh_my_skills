---
oms:status: DONE
---

# [Skills Engineer] T-033: 补强多工具支持说明与推荐路径

> **优先级:** P1
> **前置:** T-027 ✅, T-023a ✅
> **分发时间:** 2026-03-21

---

## 任务目标
本任务要补强仓库当前的多工具支持说明，让首次访问者和准备试用的用户不仅知道“支持哪些工具”，还知道“该从哪条推荐路径开始”。你需要在不打断 README 首访主链路的前提下，增强工具支持矩阵、推荐使用路径与边界说明，帮助用户更快判断 Claude Code、Copilot、Cursor、Gemini CLI、Antigravity、Roo/Codex 等环境的接入方式。重点是把“支持状态”提升为“可决策的说明”，而不是简单堆更多名词。

## 已有代码（勿修改，只读参考）
### `README.md`
- 当前已具备 `Tool Support` 表格，但内容仍偏静态，缺少“什么时候优先用哪个工具、不同用户从哪条路径开始”的推荐说明。
- README 的首访主链路已是 `Quick Start -> Example -> Support`，本任务不能让工具说明盖过这条主线。

### `docs/2_architecture/architecture.md`
- `Docs & Publishing Layer` 已把 README 和 docs 视为发布体验层的一部分，本任务的增强应保持与既有架构边界一致。

### `docs/1_prd/prd_feature_open-source-launch.md`
- FR-005 已要求“补强多工具支持说明与推荐路径”，并明确这属于 `Should Have / P1` 增强项。

### `ROADMAP.md`
- 当前路线图已经把“继续补强多工具支持说明”列入 `Next`，本任务需要与该方向保持一致。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `README.md`（修改）
- 在现有 `Tool Support` 与相邻阅读路径中，增加：
  - 推荐起步路径
  - 不同工具/用户场景的简短适用说明
  - 必要的边界提醒（例如哪些是用户级技能目录，哪些更偏项目内使用）
- 保持改动克制，不改写 README 的核心首屏叙事。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成后将 `T-033` 状态回写为 `DONE` 并追加 handoff 记录；不得调整其他任务定义。

## 测试要求
- 至少完成以下 5 组检查，并在完成报告中记录：
- README 中多工具说明已从“支持列表”提升为“支持 + 推荐路径”。
- 工具说明与 `Quick Start -> Example -> Support` 主链路不冲突。
- 至少覆盖 Claude Code、Copilot、Cursor、Gemini CLI、Antigravity、Roo/Codex 六类工具。
- 文案能帮助用户回答“我先用哪个、怎么开始”。
- 未引入与现有安装脚本、路径或支持状态相矛盾的描述。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `README.md`
- `docs/1_prd/prd_feature_open-source-launch.md`
- `docs/2_architecture/architecture.md`
- `ROADMAP.md`

## 验收标准 (AC)
- [ ] `README.md` 已补强多工具支持说明，不再只是静态支持矩阵。
- [ ] README 中已明确推荐路径或场景导向说明，帮助用户判断从哪个工具开始。
- [ ] 至少覆盖 Claude Code、Copilot、Cursor、Gemini CLI、Antigravity、Roo/Codex 六类工具。
- [ ] 改动未稀释 `Quick Start -> Example -> Support` 主链路。
- [ ] 文案与当前安装/支持现状一致，没有编造未实现能力。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是 README 增强任务，不要扩散到脚本、CI 或系统契约文档。
2. 你不是一个人在代码库里工作，不要回滚他人的改动；如发现并行变更，请基于当前状态兼容处理。
3. 不要把“推荐路径”写成强制唯一用法，应保留工具无关、按场景选择的基调。
