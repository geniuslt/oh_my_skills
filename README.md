# Oh My Skills

> 个人 AI Agent Skills 体系，一处编写，到处复用。

`oh_my_skills` 是一个以 `Skill` 为核心资产、以 `Markdown + PowerShell + Bash` 为主要实现形态的个人开源仓库。它把全局规则、可复用 Skills、社区模板和分发脚本放在同一处，帮助个人开发者或小团队用更低的拼装成本搭起一套可安装、可验证、可复用的 AI 工作流底座。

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

安装脚本会把 `rules/`、`skills/`、`community/` 和 `templates/` 中的源资产分发到对应工具目录。`test` 脚本则用于做仓库内的结构验证，帮助你在进入更深的使用前先确认基础资产是完整的。

如果你只是想先浏览内容，建议直接从下方的 `Skill` 索引进入一个具体主题，例如 [Git Workflow](skills/dev-practices/git-workflow/SKILL.md) 或 [Discovery Blueprint](skills/agile-management/discovery-blueprint/SKILL.md)。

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

## Contributing

想参与协作，先阅读 [CONTRIBUTING.md](CONTRIBUTING.md)，再按 `.github/ISSUE_TEMPLATE/` 和 `.github/PULL_REQUEST_TEMPLATE.md` 提供的结构提交问题或变更。

仓库当前的贡献节奏是轻量、务实、面向个人维护场景的，不承诺复杂的审核 SLA，但会尽量让首次贡献者知道下一步该做什么。

## License

本仓库采用 [MIT License](LICENSE)。

## Project Layout

| 路径 | 作用 |
|---|---|
| `rules/` | 全局规则源文件 |
| `skills/` | 可分发的核心 Skills |
| `community/` | 项目特定的社区 Skill，默认不通过 `install` 自动分发 |
| `templates/` | `SKILL.md` 与 `TEST_SCENARIOS.md` 模板 |
| `install.ps1` / `install.sh` | 安装与分发脚本 |
| `test.ps1` / `test.sh` | 仓库级结构验证脚本 |
| `docs/` | PRD、架构、系统契约与调研资料 |
| `.agents/` | 任务 Inbox、日志与角色资料 |

## Tool Support

如果你还在选从哪个工具开始，可以先按使用习惯挑入口：

- 编辑器里工作为主，优先看 `Cursor` 或 `GitHub Copilot`。
- 终端里工作为主，优先看 `Claude Code` 或 `Gemini CLI`。
- 想在仓库工作区里直接验证 `.agents/skills/` 的协作方式，可以看 `Antigravity`。
- 已经在用 `Roo Code / Codex` 生态，就直接走对应的用户级 Skills 路径。

如果你不确定，就先把 `Quick Start` 跑通，再回到这里按工具习惯选择；这些入口只是不同的接入面，不是互斥方案。

| 工具 | 用户级 Skills 路径 | 状态 |
|------|---|---|
| **Claude Code** | `~/.claude/skills/` | ✅ |
| **GitHub Copilot** | `~/.copilot/skills/` | ✅ |
| **Cursor** | `~/.cursor/skills/` | ✅ |
| **Gemini CLI** | `~/.gemini/skills/` | ✅ |
| **Antigravity** | `.agents/skills/` | ✅ |
| **Roo Code / Codex** | `~/.roo/skills/`, `~/.codex/` | ✅ |

补充说明：

- `Claude Code`、`Cursor`、`Copilot` 和 `Gemini CLI` 更适合把仓库 Skills 当成日常工作流的一部分来使用。
- `Antigravity` 更适合在仓库工作区内验证 `skills/` 与 `.agents/` 这套分发约定。
- `Roo Code / Codex` 更适合已经在对应生态里工作的用户，直接复用现有用户级目录。
- 无论从哪个工具开始，最终都应回到仓库主路径 `Quick Start -> Example -> Support` 去理解完整体验。

## 推荐阅读

如果你想快速理解仓库的设计顺序，建议按下面的路径看：

1. [开源发布 PRD](docs/1_prd/prd_feature_open-source-launch.md)
2. [架构说明](docs/2_architecture/architecture.md)
3. [系统契约](docs/specs/system_interfaces.md)
4. [Community Skills 说明](community/README.md)
5. [docs 入口与学习路径](docs/index.md)

## Skill 索引

<!-- SKILLS_INDEX_START -->

### Agile Management

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [oms-discovery-architecture（敲定技术架构）](skills/agile-management/discovery-architecture/SKILL.md) | `skills/agile-management/discovery-architecture` | 承接 PRD 需求，与 Architect 角色合作，产出系统架构设计、数据库表结构 (Schema) 及核心 API 接口契约说明 (Specs)。 |
| [oms-discovery-blueprint（敲定产品蓝图）](skills/agile-management/discovery-blueprint/SKILL.md) | `skills/agile-management/discovery-blueprint` | 落实规划需求，编写 PRD 产生 User Stories，拆解 WBS，并生成 TASK_BOARD。基于愿景文档，与 PM 角色合作产出。 |
| [oms-discovery-conceive（构思发想）](skills/agile-management/discovery-conceive/SKILL.md) | `skills/agile-management/discovery-conceive` | 头脑风暴与需求探索。在项目初期，与 Researcher 角色合作，将模糊的想法转化为有依据的愿景文档。 |
| [oms-orch-dispatch（任务分发）](skills/agile-management/orch-dispatch/SKILL.md) | `skills/agile-management/orch-dispatch` | 作为主理人/领航员，调度分配具体的技能任务给其他具体角色的 AI，创建带有测试要求的前溯简报 (Inbox brief) 并唤醒目标角色执行任务。 |
| [oms-orch-sprint-start（阶段迭代）](skills/agile-management/orch-sprint-start/SKILL.md) | `skills/agile-management/orch-sprint-start` | 收尾当前开发阶段，归档 TASK_BOARD 历史日志，启动新的 Sprint 迭代开发。 |
| [oms-orch-status（状态播报）](skills/agile-management/orch-status/SKILL.md) | `skills/agile-management/orch-status` | 基于 TASK_BOARD 生成当前 Sprint 周期的执行状态、阻塞进度反馈及验收报告摘要。 |
| [oms-orch-verify（任务验收）](skills/agile-management/orch-verify/SKILL.md) | `skills/agile-management/orch-verify` | 验收指定 Agent 完成的任务日志与代码修改，判定结果并同步更新 TASK_BOARD 状态。 |

### Dev Practices

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [prompt-engineering (提示词工程)](skills/dev-practices/prompt-engineering/SKILL.md) | `skills/dev-practices/prompt-engineering` | 专门负责编写、优化和重构各类 LLM 的 Prompt（提示词），在需要生成复杂指令或构建基于大模型的流程时激活。 |
| [Session Handoff（会话交接）](skills/dev-practices/session-handoff/SKILL.md) | `skills/dev-practices/session-handoff` | 在长周期开发任务暂缓、或当前对话遇到上下文长度瓶颈需要切换新窗口时激活，生成状态日志以便下一次启动时完美恢复记忆。 |
| [核心关注点](skills/dev-practices/coding-standards/SKILL.md) | `skills/dev-practices/coding-standards` | 开发过程中随时调用，提供项目级别或语言级别的代码风格审查与格式化建议，确保代码提交符合团队规约。 |
| [开始新功能](skills/dev-practices/git-workflow/SKILL.md) | `skills/dev-practices/git-workflow` | 在执行代码版本控制操作（如生成 Commit Message、解决合并冲突、发起 PR/MR）时调用，确保符合团队版本管理规范。 |

### Scaffold

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Init Agent Project（初始化项目脚手架）](skills/scaffold/init-agent-project/SKILL.md) | `skills/scaffold/init-agent-project` | 在全新空目录或只有基础模板的目录中调用，用于快速初始化标准的代码库骨架结构及配置必备工具链。 |
| [oms-scaffold-add-role（按需添加角色）](skills/scaffold/add-role/SKILL.md) | `skills/scaffold/add-role` | 按需添加角色。在项目推进的任何阶段，动态向 .agents/profiles/ 添加新角色卡片。 |

### Tech Stacks

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Flutter Development](skills/tech-stacks/flutter-development/SKILL.md) | `skills/tech-stacks/flutter-development` | 在涉及 Flutter/Dart 跨端开发、UI 还原、状态管理重构或插件调用业务场景时激活。 |
| [iOS Development](skills/tech-stacks/ios-development/SKILL.md) | `skills/tech-stacks/ios-development` | 专门针对 Apple 全家桶生态 (iOS/macOS) 的 Swift 和 SwiftUI 开发任务时激活。 |
| [unity-development](skills/tech-stacks/unity-development/SKILL.md) | `skills/tech-stacks/unity-development` | 专门针对 Unity / C# 开发场景激活，涵盖架构规范、MonoBehaviour 生命周期最佳实践及游戏逻辑与表现分离原则。当用户要求编写 Unity 脚本、场景逻辑、组件通信或架构重构时激活。 |
| [微信小程序开发](skills/tech-stacks/miniprogram-development/SKILL.md) | `skills/tech-stacks/miniprogram-development` | 微信小程序 / 跨端小程序 (Taro/UniApp) 开发与调试场景时专属激活。 |

### Community Skills

| 技能名称 | 目录 | 描述 |
| :--- | :--- | :--- |
| [Supabase Patterns](community/supabase-patterns/SKILL.md) | `community/supabase-patterns` | Supabase 开发全栈最佳实践指南 - 标准化 Edge Functions 编写、RLS (行级安全) 策略设计、以及数据库 Migration 流水线。涵盖鉴权验证、异常处理与类型安全。 |
| [vue-element-plus](community/vue-element-plus/SKILL.md) | `community/vue-element-plus` | 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。 |

<!-- SKILLS_INDEX_END -->
