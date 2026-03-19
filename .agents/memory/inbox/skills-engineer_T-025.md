---
oms:status: DONE
---

# [Skills Engineer] T-025: 落地 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`

> **优先级:** P0
> **前置:** T-024 ✅, T-023c ✅
> **分发时间:** 2026-03-19

---

## 任务目标

本任务要把 `T-024` 已定义好的社区健康文件产品方案，和 `T-023c / T-023d` 已锁定的 `Gate A` 门禁要求，落实为仓库根目录可直接被公开访客发现的基础健康文件。  
本次范围只包含 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 三个文件，不包含 `CONTRIBUTING.md`、Issue / PR 模板和 README 重构。  
`LICENSE` 已由主理人明确拍板为 **MIT License**，你需要按这一决策落地标准 `MIT` 文本，并保证三份文件都能回答陌生访客关于合法性、安全和社区行为规范的核心问题。  
你需要尽量用清晰、可信、可直接公开发布的文案完成交付，同时保持后续 `T-026`、`T-027`、`T-031` 能直接消费这些产物。

## 已有代码（勿修改，只读参考）

### `docs/1_prd/prd_feature_open-source-launch.md`
- `T-024` 已定义社区健康文件方案、README 首访入口约束，以及 `T-025` / `T-026` / `T-027` 的 handoff 边界；本任务必须沿用这套产品要求，不要自改产品目标。

### `.agents/memory/logs/T-024_pm_20260319.md`
- PM 已明确 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 的产品目的与一级可发现性要求，且后续任务将直接依赖本次交付。

### `docs/specs/system_interfaces.md`
- `T-023c` 与 `T-023d` 已明确 `Gate A` 的通过条件：社区健康文件必须存在且可一级发现；你需要按此门禁交付可验证产物。

### `docs/research/open-source-launch-checklist.md`
- 调研已明确 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 属于公开发布前必须补齐的基础门槛，可作为文案边界参考。

### 仓库当前状态
- 当前仓库根目录尚未存在 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`，本任务需要新建这些文件。

### `.agents/profiles/skills-engineer.md`
- 角色常规边界主要聚焦 `skills/`、`community/`、`rules/`、`templates/`，但**本任务特批**你仅可在仓库根目录新增 / 修改以下文件：`LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`。

## 后端 API / 接口约定

不适用。  
本任务不涉及外部 HTTP API，而是实现公开仓库的静态文档资产，至少满足以下约束视图：

### `Gate A Compliance`
- `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 必须存在于仓库根目录，并满足公开访客一眼可发现。

### `MIT License Decision`
- `LICENSE` 必须采用 **MIT License** 标准文本，不得自行替换为其他 license。

### `Downstream Readiness`
- 产物必须可被 `T-026`、`T-027`、`T-031` 直接引用、链接和验证。

## 需要创建 / 修改的文件

### `LICENSE`（新建）
- 使用标准 **MIT License** 文本。
- 版权信息应与当前项目 / 作者信息保持一致，不要编造额外法律条款。

### `SECURITY.md`（新建）
- 明确安全问题的报告方式、期望响应方式、公开披露边界与不应公开提交敏感问题的提示。
- 文案应适合当前个人 / 小团队维护状态，不要承诺无法兑现的 SLA。

### `CODE_OF_CONDUCT.md`（新建）
- 提供公开协作的行为规范基础，明确期望行为、不可接受行为、执行边界与联系路径。
- 优先采用成熟、公开常见的结构化模板思路，但要与当前仓库规模相匹配。

## 测试要求

- 文件存在性检查：确认根目录新增 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 共 `3` 个文件。
- 内容完整性检查：
  - `LICENSE` 明确为 `MIT License`
  - `SECURITY.md` 至少覆盖报告方式、处理预期、保密提示 `3` 个核心部分
  - `CODE_OF_CONDUCT.md` 至少覆盖期望行为、不可接受行为、执行 / 联系方式 `3` 个核心部分
- 入口可发现性检查：文件名和位置必须满足根目录一级可见，便于后续 README / 模板任务直接链接。
- 基本验证检查：执行一次仓库现有验证脚本中可运行的最小检查，至少确认新增文档未引入明显结构错误。

## 遵循规范 (Guidelines)

开始执行前，请**务必调用你的工具自行阅读**以下规约：

- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/prd_feature_open-source-launch.md`

## 验收标准 (AC)

- [ ] 仓库根目录新增 `LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md` 共 `3` 个文件
- [ ] `LICENSE` 使用标准 **MIT License** 文本，与主理人已拍板决策一致
- [ ] `SECURITY.md` 明确给出安全问题的报告方式、处理预期与保密提示，且文案不做无法兑现的过度承诺
- [ ] `CODE_OF_CONDUCT.md` 明确给出期望行为、不可接受行为与执行 / 联系方式，能够作为公开协作底线
- [ ] 三个文件都满足 `Gate A` 的一级可发现要求，并可供 `T-026`、`T-027`、`T-031` 直接引用
- [ ] 修改范围仅限本任务授权的根目录文件，不越权改动其他实现或技术文档
- [ ] Git 提交遵循 Conventional Commits 格式

## 注意事项

1. **主理人已拍板：`LICENSE` 必须使用 `MIT`**，本任务不得改成其他 license。
2. 本任务是对 `Skills Engineer` 常规边界的**一次性特批**，仅允许你修改：`LICENSE`、`SECURITY.md`、`CODE_OF_CONDUCT.md`。
3. **不要修改** `CONTRIBUTING.md`、`.github/` 模板、README、`docs/specs/`、`docs/2_architecture/` 或任何脚本文件；这些属于其他任务。
4. `SECURITY.md` 和 `CODE_OF_CONDUCT.md` 的文案要务实，适配当前仓库维护能力，不要抄入无法兑现的企业级承诺。
