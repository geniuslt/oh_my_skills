# Oh My Skills

> 个人 AI Agent Skills 体系，一处编写，到处复用。

`oh_my_skills` 是一个以 `Skill` 为核心资产、以 `Markdown + PowerShell + Bash` 为主要实现形态的个人开源仓库。它把全局规则、可复用 Skills、模板和分发脚本放在同一处，帮助个人开发者或小团队用更低的拼装成本搭起一套可安装、可验证、可复用的 AI 工作流底座。

采用 `MIT License` 公开发布，并已补齐 `Security`、`Contributing` 等社区健康文件入口。

[License](LICENSE) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Support](#support) · [Example](#example) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)

## 这里适合谁

- 独立开发者 / 一人创业者：想把「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」串成一条能反复复用的个人流程。
- 小团队主理人 / AI 工作流搭建者：想评估这套 Skill 体系是否值得作为团队的规范底座或参考实现。
- 首次访问的开源访客：想快速判断「这是什么、适不适合我、能不能合法用、怎么开始」。

## 首访路径

1. 先看首屏的定位、许可信息和入口链接，快速判断仓库是否适合你。
2. 再走 `Quick Start`，用现有脚本完成安装或最短验证路径。
3. 最后按目录索引打开一个真实的 `SKILL.md`，确认这套体系如何组织可复用能力。

## Quick Start

仓库已经提供了跨平台的安装与验证脚本。你可以先按自己的系统运行最短路径：

```powershell
# Windows
.\install.ps1
.\test.ps1
```

```bash
# macOS / Linux
./install.sh
./test.sh
```

安装脚本会把 `rules/` 与 `skills/` 中的源资产分发到对应工具目录，`templates/` 则作为作者维护和扩展 Skill 的骨架。`test` 脚本用于做仓库内的结构验证，帮助你在进入更深的使用前先确认基础资产是完整的。

如果你只是想先浏览内容，建议直接从下方的 `Skill` 索引进入一个具体主题，例如 [Git Workflow](skills/dev-practices/git-workflow/SKILL.md) 或 [Discovery Blueprint](skills/agile-management/discovery-blueprint/SKILL.md)。

## Why Trust This Repo

- Skill 设计参考 Anthropic 公开最佳实践，尤其是 prompt engineering、XML tags、examples、evaluations 和 Claude memory 相关文档。
- 质量信号按 `Structured`、`Scenario-Tested`、`Eval-Ready`、`Eval-Verified` 四层公开呈现。
- 真实跑过的验证结果和人工评审会明确区分，不把“准备好评估”误写成“已经验证完成”。

更完整说明见 [Skill Quality Signals](docs/best-practices/skill-quality-signals.md)。

## Quality Snapshot

<!-- QUALITY_SNAPSHOT_START -->

- Total Skills: `22`
- Scenario-Tested: `4 / 22` (`18%`)
- Eval-Ready: `2 / 22` (`9%`)
- Eval-Verified: `7 / 22` (`32%`)
- Smoke Signals: [CI Workflow](.github/workflows/ci.yml)

<!-- QUALITY_SNAPSHOT_END -->

## Representative Skills

如果你想先感受仓库里“有证据支撑”的 skill 长什么样，可以先看这几个样板：

- [Prompt Engineering](skills/dev-practices/prompt-engineering/SKILL.md): 带 `TEST_SCENARIOS.md` 的通用方法型 skill。
- [Unity Development](skills/tech-stacks/unity-development/SKILL.md): 同时具备 `TEST_SCENARIOS.md` 与 `Eval Spec` 的技术栈 skill。
- [Vue Element Plus](skills/tech-stacks/vue-element-plus/SKILL.md): 场景化 UI 技术栈 skill，附带测试场景。
- [Supabase Patterns](skills/tech-stacks/supabase-patterns/SKILL.md): 面向后端 / 数据层的技术栈 skill，附带测试场景。
- [Discovery Architecture](skills/agile-management/discovery-architecture/SKILL.md): 已完成 `Eval-Verified` 的架构设计流程型 skill，含 [Verified Report](skills/agile-management/discovery-architecture-workspace/)。
- [Orch-Dispatch](skills/agile-management/orch-dispatch/SKILL.md): 已完成 `Eval-Verified` 的任务分发 skill，含 [Verified Report](skills/agile-management/orch-dispatch-workspace/)。

## Example

如果你想看一条真正串起来的示例主线，可以直接从这里进入「个人阅读清单」walkthrough：

- 先用 [示例主文档](docs/examples/reading-list-walkthrough.md) 看完整故事线，再回头对照各阶段对应的 Skill。
- 阅读顺序建议是：`Quick Start` -> `Example` -> 单个 `SKILL.md`，这样最容易先建立全局感，再深入细节。
- 这个示例只展示方法论和交接形状，不写完整业务代码，适合首次访问者快速理解「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」的主链路。

## Support

如果你在使用仓库时遇到问题，请按下面的顺序寻找入口：

1. 先看本 README 和 [Quick Start](#quick-start)，确认是否只是安装或路径问题。
2. 再看 [Contributing](CONTRIBUTING.md)，按现有流程提 Issue 或发起 PR。
3. 安全相关问题请直接走 [Security](SECURITY.md)。

当前仓库没有单独的客服系统或讨论平台承诺，支持入口以文档和 Issue 流程为准。

## Roadmap & Changelog

如果你已经理解仓库定位，并想继续判断项目是否在持续推进，可以继续看这两个入口：

- [ROADMAP.md](ROADMAP.md): 关注项目接下来会往哪里走，以及当前优先级的方向性判断。
- [CHANGELOG.md](CHANGELOG.md): 关注已经对外可感知的关键变化，帮助你快速理解近阶段更新。

当前 `Release notes` 仍只保留结构规划，正式单次发布说明会在后续具备稳定发布节奏后再补齐。

想参与协作，先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)。

更多公开文档入口见 [docs/index.md](docs/index.md)。

## Skill 索引

<!-- SKILLS_INDEX_START -->

### Agile Management

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-discovery-architecture（系统架构设计 — 路由与协调）](skills/agile-management/discovery-architecture/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/discovery-architecture-workspace/evals/) · [Verified Report](skills/agile-management/discovery-architecture-workspace/) |
| [oms-discovery-architecture-web（Web 后端架构设计）](skills/agile-management/discovery-architecture-web/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-game（游戏客户端架构设计）](skills/agile-management/discovery-architecture-game/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-mobile（移动端架构设计）](skills/agile-management/discovery-architecture-mobile/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-blueprint（敲定产品蓝图）](skills/agile-management/discovery-blueprint/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/discovery-blueprint/evals/) · [Verified Report](skills/agile-management/discovery-blueprint-workspace/) |
| [oms-discovery-conceive（构思发想）](skills/agile-management/discovery-conceive/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/discovery-conceive/evals/) · [Verified Report](skills/agile-management/discovery-conceive-workspace/) |
| [oms-orch-dispatch（任务分发）](skills/agile-management/orch-dispatch/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/orch-dispatch/evals/) · [Verified Report](skills/agile-management/orch-dispatch-workspace/) |
| [oms-orch-sprint-start（阶段迭代）](skills/agile-management/orch-sprint-start/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/orch-sprint-start/evals/) · [Verified Report](skills/agile-management/orch-sprint-start-workspace/) |
| [oms-orch-init（初始化项目与协作基础设施）](skills/agile-management/orch-init/SKILL.md) | `ZH` | `Structured` | - |
| [oms-orch-status（状态播报与看板梳理）](skills/agile-management/orch-status/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/orch-status/evals/) · [Verified Report](skills/agile-management/orch-status-workspace/) |
| [oms-orch-verify（任务验收）](skills/agile-management/orch-verify/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](skills/agile-management/orch-verify/evals/) · [Verified Report](skills/agile-management/orch-verify-workspace/) |

### Dev Practices

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-coding-standards（编码规范）](skills/dev-practices/coding-standards/SKILL.md) | `ZH` | `Structured` | - |
| [oms-git-workflow（Git 版本管理）](skills/dev-practices/git-workflow/SKILL.md) | `ZH` | `Structured` | - |
| [oms-prompt-engineering（提示词工程）](skills/dev-practices/prompt-engineering/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](skills/dev-practices/prompt-engineering/TEST_SCENARIOS.md) |
| [oms-session-handoff（会话交接）](skills/dev-practices/session-handoff/SKILL.md) | `ZH` | `Structured` | - |

### Scaffold

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-scaffold-add-role（按需添加角色）](skills/scaffold/add-role/SKILL.md) | `ZH` | `Eval-Ready` | [Eval Spec](skills/scaffold/add-role-workspace/evals/) · [Review](skills/scaffold/add-role-workspace/eval_assessment.md) |

### Tech Stacks

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [flutter-development](skills/tech-stacks/flutter-development/SKILL.md) | `ZH` | `Structured` | - |
| [ios-development](skills/tech-stacks/ios-development/SKILL.md) | `ZH` | `Structured` | - |
| [miniprogram-development](skills/tech-stacks/miniprogram-development/SKILL.md) | `ZH` | `Structured` | - |
| [oms-supabase-patterns（Supabase 全栈最佳实践）](skills/tech-stacks/supabase-patterns/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](skills/tech-stacks/supabase-patterns/TEST_SCENARIOS.md) |
| [unity-development](skills/tech-stacks/unity-development/SKILL.md) | `ZH` | `Eval-Ready` | [Scenarios](skills/tech-stacks/unity-development/TEST_SCENARIOS.md) · [Eval Spec](skills/tech-stacks/unity-development/evals/) |
| [oms-vue-element-plus（Vue 3 + Element Plus 最佳实践）](skills/tech-stacks/vue-element-plus/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](skills/tech-stacks/vue-element-plus/TEST_SCENARIOS.md) |

<!-- SKILLS_INDEX_END -->
