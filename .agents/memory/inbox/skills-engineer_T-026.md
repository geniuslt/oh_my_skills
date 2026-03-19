---
oms:status: DONE
---

# [Skills Engineer] T-026: 落地 `CONTRIBUTING.md`、Issue 模板、PR 模板

> **优先级:** P0
> **前置:** T-024 ✅, T-023c ✅
> **分发时间:** 2026-03-19

---

## 任务目标

本任务要把 `T-024` 已定义的公开协作入口产品方案，以及 `T-023c / T-023d` 已锁定的 `Gate A`、`Gate B` 门禁要求，落实为贡献者可直接使用的 `CONTRIBUTING.md`、Issue 模板和 PR 模板。  
重点不是扩写 README 或补更多社区运营能力，而是把首次贡献路径、提交流程、问题反馈入口和 PR 提交结构落成最小可用协作底座。  
你需要让陌生贡献者在不求助维护者的情况下，知道去哪里提问题、怎么提、如何发起 PR，以及仓库期待什么样的提交信息与协作方式。  
本次交付应能被后续 `T-027`、`T-031` 和发布前 walkthrough 直接引用与验证。

## 已有代码（勿修改，只读参考）

### `docs/1_prd/prd_feature_open-source-launch.md`
- `T-024` 已明确 `CONTRIBUTING.md`、Issue 模板、PR 模板的产品目的、一级可发现性要求，以及 `T-026` 的 handoff 边界；本任务必须沿用这些产品要求。

### `.agents/memory/logs/T-024_pm_20260319.md`
- PM 已确认 `T-026` 的目标是让首次贡献者快速找到参与路径和提交流程，而不是定义技术实现策略。

### `docs/specs/system_interfaces.md`
- `T-023c` 与 `T-023d` 已明确 `Gate A` / `Gate B` 的通过条件，以及 `T-026` 对下游验证与首访闭环的支撑关系。

### `.agents/memory/logs/T-025_skills-engineer_20260319.md`
- `T-025` 已补齐 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`，为本任务提供了社区健康文件基础；本任务要在此基础上补齐贡献入口和模板。

### 仓库当前状态
- 当前仓库尚未存在 `CONTRIBUTING.md` 与 `.github/` 下的 Issue / PR 模板，本任务需要新建这些文件与目录。

### `.agents/profiles/skills-engineer.md`
- 角色常规边界主要聚焦 `skills/` 等目录，但**本任务特批**你可新增 / 修改：`CONTRIBUTING.md`、`.github/ISSUE_TEMPLATE/`、`.github/PULL_REQUEST_TEMPLATE.md`。

## 后端 API / 接口约定

不适用。  
本任务不涉及外部 HTTP API，而是实现公开仓库的协作文档与模板资产，至少满足以下约束视图：

### `Gate A Entry Readiness`
- `CONTRIBUTING.md` 与相关模板应补齐贡献入口的可发现性和最小使用路径。

### `Gate B First-Visit Support`
- 首次访问用户应能从贡献入口迅速理解「我如何提问 / 报告问题 / 发起贡献」。

### `Downstream Validation`
- 产物必须可被 `T-027`、`T-031` 直接链接、引用和验证。

## 需要创建 / 修改的文件

### `CONTRIBUTING.md`（新建）
- 说明项目欢迎何种贡献、贡献前建议阅读什么、如何提 Issue、如何发起 PR、提交时需要满足哪些最小要求。
- 文案应适合当前个人 / 小团队维护状态，不要承诺无法兑现的复杂审核 SLA。

### `.github/ISSUE_TEMPLATE/bug_report.md`（新建）
- 提供 Bug 报告模板，至少引导用户填写问题现象、复现步骤、预期结果、环境信息。

### `.github/ISSUE_TEMPLATE/feature_request.md`（新建）
- 提供功能建议模板，至少引导用户填写问题背景、想要的改进、预期价值。

### `.github/PULL_REQUEST_TEMPLATE.md`（新建）
- 提供 PR 模板，至少引导提交者说明变更内容、验证方式、影响范围与关联任务 / Issue。

## 测试要求

- 文件存在性检查：确认新增 `CONTRIBUTING.md`、`.github/ISSUE_TEMPLATE/bug_report.md`、`.github/ISSUE_TEMPLATE/feature_request.md`、`.github/PULL_REQUEST_TEMPLATE.md` 共 `4` 个文件。
- 内容完整性检查：
  - `CONTRIBUTING.md` 至少覆盖参与路径、Issue 提交、PR 提交、最小协作要求 `4` 个核心部分
  - Bug 模板至少覆盖问题现象、复现步骤、预期结果、环境信息
  - Feature 模板至少覆盖问题背景、建议方案、用户价值
  - PR 模板至少覆盖变更摘要、验证方式、影响范围
- 入口可发现性检查：文件路径与命名应满足 GitHub 默认识别习惯，便于后续公开仓库直接启用。
- 基本验证检查：执行一次仓库现有验证脚本中可运行的最小检查，至少确认新增文档与模板未引入明显结构错误。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/prd_feature_open-source-launch.md`

## 验收标准 (AC)

- [ ] 新增 `CONTRIBUTING.md`、Bug Issue 模板、Feature Request 模板、PR 模板共 `4` 个文件
- [ ] `CONTRIBUTING.md` 明确贡献入口、Issue / PR 路径与最小协作要求，适合当前项目维护能力
- [ ] Issue / PR 模板能够引导用户提供最小必要上下文，降低无效反馈和无结构提交
- [ ] 新增文件路径与命名符合 GitHub 社区健康文件 / 模板的常见识别方式
- [ ] 产物满足 `Gate A` / `Gate B` 的贡献入口要求，并可供 `T-027`、`T-031` 直接引用
- [ ] 修改范围仅限本任务授权的 `CONTRIBUTING.md` 与 `.github/` 模板文件，不越权改动其他实现或技术文档
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. 本任务是对 `Skills Engineer` 常规边界的**一次性特批**，仅允许你新增 / 修改：`CONTRIBUTING.md`、`.github/ISSUE_TEMPLATE/bug_report.md`、`.github/ISSUE_TEMPLATE/feature_request.md`、`.github/PULL_REQUEST_TEMPLATE.md`。
2. **不要修改** `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`、README、`docs/specs/`、`docs/2_architecture/` 或任何脚本文件；这些属于其他任务。
3. 文案要务实，适配当前维护能力，不要引入复杂的企业级 triage 机制或无法兑现的响应承诺。
4. 本任务只实现贡献入口和模板，不负责 README 首访叙事重构；README 改动属于 `T-027`。
