---
oms:status: DONE
---

# [Skills Engineer] T-029: 落地端到端示例文档与配套内容

> **优先级:** P0
> **前置:** T-028 ✅, T-027 ✅, T-023a ✅
> **分发时间:** 2026-03-20

---

## 任务目标
本任务要把 `T-028` 已定义好的「个人阅读清单」故事线，真正落成仓库中的首个端到端示例入口，让陌生访客能沿着 README 的 `Example` 区域进入一份完整 walkthrough，理解这套 Skill 体系如何串起「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」主链路。交付物必须是对首访用户友好的文档化体验，而不是继续停留在 PRD 或 handoff 说明层。你需要严格承接 `T-028` 的结构约束、`T-027` 预留的 README 挂点，以及 `T-023a` 锁定的目录边界。

## 已有代码（勿修改，只读参考）
### `docs/1_prd/example-design.md`
- `T-028` 已完整定义示例故事线、7 个阶段结构、README 入口关系、交付物路径和下游自检清单；这是本任务的首要事实来源。

### `README.md`
- `T-027` 已在 `## Example` 区域预留明确挂点，目前仍是占位说明，等待本任务替换为正式摘要和跳转链接。

### `docs/1_prd/prd_feature_open-source-launch.md`
- `FR-003` 要求提供至少一个完整示例，覆盖「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」全流程，且适合首访用户理解。

### `docs/2_architecture/architecture.md`
- `T-023a` 已锁定仓库模块边界与目录职责；示例文档必须消费已有目录与真实资产，不能虚构仓库中不存在的模块或流程。

### `docs/specs/system_interfaces.md`
- `Gate B` 与 `Gate D` 已明确 README / 示例入口和质量证据的消费边界；示例必须帮助 `T-031` 后续验证首访链路。

### `.agents/memory/logs/T-028_pm_20260319.md`
- PM 已在执行日志中确认：示例主文档路径固定为 `docs/examples/reading-list-walkthrough.md`，并要求 7 阶段 + 概述 + 回顾结构完整。

## 后端 API / 接口约定
不适用

## 需要创建 / 修改的文件
### `docs/examples/reading-list-walkthrough.md`（新建）
- 新建正式示例文档，标题使用「一人项目端到端示例：个人阅读清单」或同等清晰表述。
- 文档必须包含：`概述`、`阶段 1` 到 `阶段 7`、`回顾` 共 9 个一级结构。
- 每个阶段必须明确 4 个要素：使用的 Skill 与路径、阶段输入、关键产出摘要 / 结构示意、阶段输出 / 下一步。
- 内容以 walkthrough 为主，不写完整 PRD、架构文档或真实业务代码。

### `README.md`（修改）
- 将 `## Example` 区域从占位说明更新为正式示例摘要。
- 至少补齐：示例主题简介、建议阅读顺序、指向 `docs/examples/reading-list-walkthrough.md` 的可见链接。
- 保持与当前 README 的首访路径、Quick Start 和支持入口叙事一致，不改动无关章节。

### `docs/master/TASK_BOARD.md`（仅标准收尾）
- 仅允许在交付完成时把 `T-029` 状态回写为 `DONE` 并追加 handoff 记录；不得改写其他任务定义。

## 测试要求
- 完成后对 `reading-list-walkthrough.md` 执行 1 轮结构自检，至少逐条核对以下 6 项：
- 是否包含 `概述`、`阶段 1~7`、`回顾` 共 9 个一级结构。
- 7 个阶段是否都包含 Skill 路径、输入、关键产出摘要、输出四要素。
- 所有 Skill 路径是否与仓库实际目录一致，且未引用不存在的 Skill。
- README `## Example` 是否已经替换占位，且能正确跳转到示例文档。
- 示例是否保持「30 分钟内可通读」的首访阅读尺度，没有扩写成冗长教程。
- 修改范围是否仅限本单授权的文档、Inbox、日志和标准状态回写文件。
- 如无额外阻塞，请运行一次 `test.ps1` 或 `test.sh` 中任一可用的仓库级最小验证，并在完成报告中记录结果。

## 遵循规范 (Guidelines)
开始执行前，请务必自行阅读以下规约：
- `skills/dev-practices/coding-standards/SKILL.md`
- `skills/dev-practices/git-workflow/SKILL.md`
- `.agents/profiles/skills-engineer.md`
- `docs/1_prd/example-design.md`
- `docs/1_prd/prd_feature_open-source-launch.md`
- `README.md`

## 验收标准 (AC)
- [ ] 已创建 `docs/examples/reading-list-walkthrough.md`，且文档包含概述、7 个阶段和回顾，结构完整。
- [ ] 每个阶段都包含 Skill 路径、输入、关键产出摘要、输出四要素，并与 `T-028` 的故事线和范围边界一致。
- [ ] `README.md` 的 `## Example` 区域已从占位文案更新为正式摘要，并提供指向示例文档的清晰入口。
- [ ] 全部 Skill 路径与仓库实际目录一致，未虚构不存在的 Skill、模块或实现能力。
- [ ] 交付结果保持首访友好，可被 `T-031` 直接用于验证「理解 -> 安装 -> 找到示例」路径。
- [ ] Git 提交遵循 Conventional Commits 格式。

## 注意事项
1. 这是针对 `Skills Engineer` 的临时授权任务；除标准收尾文件外，本单仅额外允许你修改 `README.md` 和 `docs/examples/` 下的内容，不要顺手改 `skills/`、`docs/specs/`、`docs/2_architecture/` 或 `.agents/profiles/`。
2. 不要把示例写成完整代码教程，也不要补造不存在的 PRD、架构稿或运行截图；本任务目标是 walkthrough，不是样板工程。
3. 必须严格承接 `T-028` 已锁定的故事线、路径和边界；如发现冲突，优先记录并在完成报告中说明，不要擅自改写上游约束。
