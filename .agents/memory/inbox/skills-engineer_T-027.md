---
oms:status: DONE
---

# [Skills Engineer] T-027: 重构 README 首访闭环与核心叙事

> **优先级:** P0
> **前置:** T-023a ✅, T-023c ✅, T-024 ✅, T-026 ✅
> **分发时间:** 2026-03-19

---

## 任务目标
本任务要把仓库首页的 `README.md` 重构成公开开源场景下的「首访第一解释层」，让陌生访客在第一次进入仓库时，就能完成定位、合法性判断、开始路径识别和示例入口识别。你需要基于 `T-024` 的产品约束，以及 `T-023a` / `T-023c` 已锁定的边界，重写 README 的核心叙事、首屏结构和一级导航。交付物必须支持后续 `T-029`、`T-031`、`T-033`、`T-034` 直接引用，而不是只做文案润色。

## 已有代码（勿修改，只读参考）
### `README.md`
- 当前 README 仍偏向「Skill 列表 + 安装说明」，缺少首访主路径、合法性入口、支持入口和示例入口的单页闭环。

### `docs/1_prd/prd_feature_open-source-launch.md`
- `T-024` 已在 `5.2 README 首访入口约束` 和 `5.3 下游 Handoff 约束` 中明确：首屏必须直接暴露一句话定位、目标用户、许可信息、Quick Start、`License` / `Security` / `Contributing` / `Support` / `Example` 入口。

### `.agents/memory/logs/T-024_pm_20260319.md`
- PM 已明确 `T-027` 的产品边界：把合法性、支持入口、贡献入口、Quick Start 和示例入口串成单页可理解路径。

### `docs/2_architecture/architecture.md`
- `T-023a` 已锁定仓库模块边界与目录职责；README 叙事不能越权虚构不存在的模块、流程或目录。

### `docs/specs/system_interfaces.md`
- `T-023c` 已锁定 `Gate A-E` 和变更类型边界；README 必须满足公开发布前的一级可发现性与验证映射口径，不能与 Gate 约束冲突。

### `.agents/memory/logs/T-026_skills-engineer_20260319.md`
- 贡献入口和模板已经落地；README 应直接消费这些入口，而不是重复定义另一套贡献规则。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `README.md`（修改）
- 重构仓库首页叙事，至少覆盖：一句话定位、目标用户、价值主张、`MIT License` 与社区健康文件入口、Quick Start、示例入口、支持 / 贡献入口、项目结构或推荐阅读路径。
- 首屏或一级可见区域必须直接暴露 `License`、`Security`、`Contributing`、`Support`、`Example` 入口，避免被长篇背景说明淹没。
- 保留仓库已经真实存在的工具支持、路径、脚本与目录，不要编造尚未落地的功能或示例。

### `docs/master/TASK_BOARD.md`（仅在必要时最小补充）
- 仅允许在交付完成时按标准流程把 `T-027` 状态回写为 `DONE` 并补充 handoff 记录；不得改写其他任务内容。

## 测试要求
- 完成后执行一次 README 首访路径自检，至少逐条核对以下 `6` 项：
- 一句话定位是否在首屏可见。
- 目标用户与价值主张是否在一级阅读路径可见。
- `License`、`Security`、`Contributing`、`Support`、`Example` 是否都有直接入口。
- Quick Start 是否保留最短复现路径，并且不与当前脚本 / 目录现状冲突。
- README 是否能把用户导向 `T-029` 将承接的示例，而不是把示例入口省略。
- README 是否与 `T-024` 和 `Gate B` 口径一致，没有越权承诺。
- 如无额外阻塞，请运行一次 `test.ps1` 做最小仓库验证，并在完成报告中记录结果。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/prd_feature_open-source-launch.md`
- `docs/2_architecture/architecture.md`
- `docs/specs/system_interfaces.md`

## 验收标准 (AC)
- [ ] `README.md` 已完成重构，形成面向陌生访客的首访闭环，而不是仅保留工具清单式介绍。
- [ ] README 首屏或一级可见区域明确包含一句话定位、目标用户、`MIT License` 信息、Quick Start 和 `License` / `Security` / `Contributing` / `Support` / `Example` 入口。
- [ ] README 内容与 `T-024` 的首访入口约束、`T-023a` 的模块边界、`T-023c` 的发布 Gate 口径保持一致，没有虚构不存在的能力、目录或流程。
- [ ] 交付结果可被 `T-029`、`T-031`、`T-033`、`T-034` 直接引用，至少为示例入口、验证入口和 docs 导航保留清晰挂点。
- [ ] 修改范围仅限 `README.md` 与标准收尾所需的 `TASK_BOARD` / Inbox / 日志文件，不越权改动其他实现文件。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是一次针对 `Skills Engineer` 的临时授权任务，除你原有权限范围外，本单**仅额外允许**你修改根目录 `README.md`；不得顺手改其他根目录文件。
2. 不要回退或覆盖 `T-025`、`T-026` 已经落地的社区健康文件与模板内容；README 只负责消费这些入口。
3. 不要把尚未落地的 `T-029` 示例内容写成已经存在的最终事实；可以给出明确入口占位和预期阅读路径，但必须真实、克制。
