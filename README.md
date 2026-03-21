# Oh My Skills

> 个人 AI Agent Skills 体系，一处编写，到处复用。

`oh_my_skills` 是一个以 `Skill` 为核心资产、以 `Markdown + PowerShell + Bash` 为主要实现形态的个人开源仓库。它把全局规则、可复用 Skills、模板和分发脚本放在同一处，帮助个人开发者或小团队用更低的拼装成本搭起一套可安装、可验证、可复用的 AI 工作流底座。

采用 `MIT License` 公开发布，并已补齐 `Security`、`Contributing` 等社区健康文件入口。

[License](LICENSE) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Support](#support) · [Example](#example) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)

## Why Trust This Repo

这个仓库不把“专业”当口号，而是尽量把质量证据公开出来：

- Skill 设计方法参考 Anthropic 官方关于 prompt engineering、XML tags、examples、empirical evals 和 Claude memory 的公开文档。
- 仓库把质量信号分成 `Structured`、`Scenario-Tested`、`Eval-Backed` 三层，按文件证据和评估工件透明呈现。
- 不宣称 Anthropic 官方背书；更准确的表述是：`aligned with Anthropic best-practice workflow`。

详细方法见 [Skill Quality Signals](docs/best-practices/skill-quality-signals.md)。

## Quality Snapshot

这里展示的是仓库当前可核验的质量信号，而不是营销式 badge：

<!-- QUALITY_SNAPSHOT_START -->

- Total Skills: `19`
- Scenario-Tested: `4 / 19` (`21%`)
- Eval-Backed: `3 / 19` (`15%`)
- Smoke Signals: [CI Workflow](.github/workflows/ci.yml) · [Validation Report](docs/testing/install-quickstart-validation-report.md)

<!-- QUALITY_SNAPSHOT_END -->

质量层级说明：

- `Structured`: 具备规范 `SKILL.md`
- `Scenario-Tested`: 额外提供 `TEST_SCENARIOS.md`
- `Eval-Backed`: 额外提供 `evals/` 或 `eval_assessment.md`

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

## Representative Skills

如果你想先感受仓库里“有证据支撑”的 skill 长什么样，可以先看这几个样板：

- [Prompt Engineering](skills/dev-practices/prompt-engineering/SKILL.md): 带 `TEST_SCENARIOS.md` 的通用方法型 skill。
- [Unity Development](skills/tech-stacks/unity-development/SKILL.md): 同时具备 `TEST_SCENARIOS.md` 与 `evals/` 的技术栈 skill。
- [Vue Element Plus](skills/tech-stacks/vue-element-plus/SKILL.md): 场景化 UI 技术栈 skill，附带测试场景。
- [Supabase Patterns](skills/tech-stacks/supabase-patterns/SKILL.md): 面向后端 / 数据层的技术栈 skill，附带测试场景。
- [Discovery Architecture](skills/agile-management/discovery-architecture/SKILL.md): 已有 `eval_assessment.md` 工件的流程型 skill。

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
| `skills/` | 正式 Skill 资产，按主题分组维护与分发 |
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
4. [Skill Quality Signals](docs/best-practices/skill-quality-signals.md)
5. [docs 入口与学习路径](docs/index.md)

## Skill 索引

<!-- SKILLS_INDEX_START -->

### Agile Management

| 技能名称 | 目录 | Language | Quality | Evidence | 描述 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [oms-discovery-architecture（敲定技术架构）](skills/agile-management/discovery-architecture/SKILL.md) | `skills/agile-management/discovery-architecture` | `ZH` | `Eval-Backed` | [Assessment](skills/agile-management/discovery-architecture-workspace/eval_assessment.md) | 承接 PRD 需求进行系统架构设计，产出数据库 Schema、API 接口契约、模块拓扑与技术任务拆解。适用于 Web 后端（Node.js/Go/Java/Python + SQL/NoSQL）、游戏客户端（Unity/Unreal 子系统划分与数据配表）、移动端 App（Flutter/SwiftUI/Kotlin 状态管理与本地存储）等各类技术栈。当用户提到架构设计、技术选型、数据库建模、API 设计、系统模块划分、接口契约、技术方案评审，或在完成 PRD 后需要进入技术设计阶段时，应当使用此 Skill。 |
| [oms-discovery-blueprint（敲定产品蓝图）](skills/agile-management/discovery-blueprint/SKILL.md) | `skills/agile-management/discovery-blueprint` | `ZH` | `Structured` | - | 将前期愿景文档和模糊需求严谨地转化为 Lean PRD（精益产品需求文档）和 TASK_BOARD（项目任务看板）。运用 User Story Mapping（用户故事地图）组织需求，通过 MoSCoW 优先级划分 MVP 边界，并进行 WBS（工作分解结构）拆解为可执行任务。当用户需要编写 PRD、规划产品需求、拆解任务、创建项目计划、整理用户故事、制定排期方案、划分 MVP 范围，或在完成 Conceive 阶段后进入产品规划时激活。 |
| [oms-discovery-conceive（构思发想）](skills/agile-management/discovery-conceive/SKILL.md) | `skills/agile-management/discovery-conceive` | `ZH` | `Structured` | - | 运用 JTBD（Jobs-to-be-Done）深度访谈框架和亚马逊逆向工作法（Working Backwards）进行需求探索与头脑风暴。在项目初期与 Researcher 角色合作，将模糊的想法转化为高聚焦的 PR/FAQ 愿景文档。当用户说「我有个想法」「帮我分析需求」「做个产品调研」「我想做一个 XX」「需求探索」「头脑风暴」「用户访谈」「产品发想」，或需要从零开始构思产品方向、验证创意可行性、撰写愿景文档时激活。 |
| [oms-orch-dispatch（任务分发）](skills/agile-management/orch-dispatch/SKILL.md) | `skills/agile-management/orch-dispatch` | `ZH` | `Structured` | - | 作为 Orchestrator（主理人/领航员），将项目任务标准化地分发给指定 Agent 角色。负责创建结构完整的 Inbox 简报（含测试要求和验收标准）、更新 TASK_BOARD 状态、执行分发前自检、并正式唤醒子 Agent 执行。当用户需要派发任务、分配工单、调度 Agent、启动子任务执行、创建任务简报、触发工作流分发，或提到 dispatch、派单、分发任务、调度角色时激活。 |
| [oms-orch-sprint-start（阶段迭代）](skills/agile-management/orch-sprint-start/SKILL.md) | `skills/agile-management/orch-sprint-start` | `ZH` | `Structured` | - | 作为 Orchestrator（主理人/领航员），收尾当前 Sprint 并启动新迭代。负责扫描结案、归档已完成任务、结转未完成任务、从 Backlog 汲取新任务、更新 Sprint 元数据和流转日志。当用户需要切换 Sprint、结束当前阶段、开启新迭代、归档任务、Sprint 轮转、阶段收尾、里程碑切换，或提到 sprint start、新阶段、迭代切换、phase rollover 时激活。 |
| [oms-orch-status（状态播报）](skills/agile-management/orch-status/SKILL.md) | `skills/agile-management/orch-status` | `ZH` | `Structured` | - | 作为 Orchestrator（主理人/领航员），基于 TASK_BOARD 生成当前 Sprint 的执行状态报告。负责统计任务进度、识别阻塞风险、分析执行趋势、生成可视化摘要和行动建议。当用户需要查看项目状态、了解进度、检查阻塞、Sprint 回顾、任务统计、状态播报、进度汇报，或提到 status、进展、看板状态、sprint report、怎么样了、进度如何时激活。 |
| [oms-orch-verify（任务验收）](skills/agile-management/orch-verify/SKILL.md) | `skills/agile-management/orch-verify` | `ZH` | `Structured` | - | 验收指定 Agent 完成的任务，对照 Inbox 简报中的验收标准逐条核查代码和文档修改，执行自动化测试，判定结果（PASS/FAIL/BLOCKED）并同步更新 TASK_BOARD 状态。处理 Agent 提出的横向协同反馈，分发后续工单。当用户需要验收任务、审查交付物、核查 Agent 产出、判定任务是否通过、执行 Code Review，或提到 verify、验收、审判、核查、检查交付时激活。 |

### Dev Practices

| 技能名称 | 目录 | Language | Quality | Evidence | 描述 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [oms-coding-standards（编码规范）](skills/dev-practices/coding-standards/SKILL.md) | `skills/dev-practices/coding-standards` | `ZH` | `Structured` | - | 开发过程中随时调用，提供项目级别或语言级别的代码风格审查与格式化建议，确保代码提交符合团队规约。负责代码审查、命名规范检查、代码异味识别、函数设计优化。当用户需要 Code Review、检查代码规范、优化代码风格、识别代码异味、审查命名规范、格式化代码、重构建议，或提到 review、lint、代码审查、命名规范、代码风格、代码质量、代码异味、code smell 时激活。 |
| [oms-git-workflow（Git 版本管理）](skills/dev-practices/git-workflow/SKILL.md) | `skills/dev-practices/git-workflow` | `ZH` | `Structured` | - | 在执行代码版本控制操作时调用，确保符合团队版本管理规范。负责生成 Commit Message、管理分支策略、发起 PR/MR、解决合并冲突。当用户需要提交代码、生成提交说明、创建分支、发起 Pull Request、解决 merge conflict、查看 git diff、规范化版本管理，或提到 commit、branch、merge、rebase、PR、MR、git flow、版本控制、提交信息时激活。 |
| [oms-prompt-engineering（提示词工程）](skills/dev-practices/prompt-engineering/SKILL.md) | `skills/dev-practices/prompt-engineering` | `ZH` | `Scenario-Tested` | [Tests](skills/dev-practices/prompt-engineering/TEST_SCENARIOS.md) | 专门负责编写、优化和重构各类 LLM 的 Prompt（提示词），在需要生成复杂指令或构建基于大模型的流程时激活。负责 System Prompt 设计、Few-Shot 编排、CoT 思维链引导、多模型适配。当用户需要编写 Prompt、优化提示词、重构指令、设计 System Prompt、构建 Agent 提示词、让 AI 按特定格式输出、提升 LLM 输出质量，或提到 prompt、提示词、system prompt、few-shot、chain of thought、思维链、指令工程时激活。 |
| [oms-session-handoff（会话交接）](skills/dev-practices/session-handoff/SKILL.md) | `skills/dev-practices/session-handoff` | `ZH` | `Structured` | - | 在长周期开发任务暂缓、或当前对话遇到上下文长度瓶颈需要切换新窗口时激活，生成状态日志以便下一次启动时完美恢复记忆。负责上下文压缩、状态快照、交接文档生成、恢复流程引导。当用户需要交接会话、保存上下文、暂停开发、切换新对话、恢复记忆、续接上次进度，或提到 handoff、handover、交接、上下文、状态保存、继续上次、恢复进度、换个窗口时激活。 |

### Scaffold

| 技能名称 | 目录 | Language | Quality | Evidence | 描述 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [oms-scaffold-add-role（按需添加角色）](skills/scaffold/add-role/SKILL.md) | `skills/scaffold/add-role` | `ZH` | `Eval-Backed` | [Assessment](skills/scaffold/add-role-workspace/eval_assessment.md) | 向项目动态添加 AI Agent 角色 Profile。在用户需要新增团队角色、创建角色卡片、添加团队成员配置、配置开发者 Profile、补充项目角色（如后端工程师、产品经理、架构师、设计师、测试工程师等）时使用此 Skill。当用户提到「新增角色」「创建角色」「添加角色」「add role」「配置角色」「补充角色」「我需要一个 XX 工程师」或任何向 .agents/profiles/ 添加新角色的意图时，必须使用此 Skill。 |
| [oms-init-agent-project（初始化项目脚手架）](skills/scaffold/init-agent-project/SKILL.md) | `skills/scaffold/init-agent-project` | `ZH` | `Structured` | - | 在全新空目录或只有基础模板的目录中初始化标准项目脚手架。在用户需要创建新项目、初始化工程结构、搭建开发环境、生成项目模板时使用此 Skill。当用户提到「新建项目」「初始化项目」「创建工程」「init project」「搭建脚手架」「项目起步」「bootstrap」「create app」「从零开始」或任何在空目录中启动新项目的意图时，必须使用此 Skill。支持 Next.js、Nuxt、Angular、SvelteKit、Vite、Nest.js、FastAPI、Flutter 等主流框架。 |

### Tech Stacks

| 技能名称 | 目录 | Language | Quality | Evidence | 描述 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| [flutter-development](skills/tech-stacks/flutter-development/SKILL.md) | `skills/tech-stacks/flutter-development` | `ZH` | `Structured` | - | Flutter 和 Dart 跨平台移动开发专家级指导。涵盖 Widget 组合与布局、状态管理架构（Riverpod/Bloc）、Feature-first 模块化目录结构、Dio 网络层封装、go_router 路由导航、Material 3 主题设计、Widget 测试与集成测试、Platform Channel 原生通信、性能优化（const 构造、RepaintBoundary、列表懒加载）。当用户编写 Flutter Widget、重构状态管理、封装网络请求、配置路由导航、编写测试用例、调用原生平台 API、或优化渲染性能时激活。即使用户未明确提及 Flutter，只要涉及 Riverpod、Bloc、Cubit、go_router、Dio、MethodChannel、EventChannel、Widget 测试、pubspec.yaml、BuildContext、StatelessWidget、StatefulWidget、ConsumerWidget、AsyncNotifier 等关键词也应激活。 |
| [ios-development](skills/tech-stacks/ios-development/SKILL.md) | `skills/tech-stacks/ios-development` | `ZH` | `Structured` | - | Apple 平台（iOS/macOS/visionOS）Swift 和 SwiftUI 开发专家级指导。涵盖 SwiftUI 声明式 UI、MVVM 架构设计、TCA（The Composable Architecture）模块化架构、Combine 响应式数据流、async/await 结构化并发、URLSession 网络层封装、Swift Package Manager 依赖管理、XCTest 单元测试与 UI 测试、Core Data/SwiftData 持久化、Keychain 安全存储、App Store 审核合规。当用户编写 SwiftUI 视图、设计 ViewModel 架构、使用 TCA 构建模块、处理 Combine 数据流、封装网络请求、编写测试用例、配置 CI/CD、或准备 App Store 提审时激活。即使用户未明确提及 iOS，只要涉及 SwiftUI、@Observable、@StateObject、ObservableObject、TCA、Reducer、Store、Combine、Publisher、async/await、Actor、URLSession、XCTest、SwiftData、Core Data、Keychain、Info.plist、Xcode、SPM 等关键词也应激活。 |
| [miniprogram-development](skills/tech-stacks/miniprogram-development/SKILL.md) | `skills/tech-stacks/miniprogram-development` | `ZH` | `Structured` | - | 微信小程序及跨端小程序（Taro/UniApp）开发专家级指导。涵盖小程序原生 WXML/WXSS 组件化开发、Taro（React 语法）跨端适配、UniApp（Vue3 语法）多平台编译、自定义组件设计与通信、wx.request 网络封装、分包加载（Subpackage）策略、预加载（Preload）优化、setData 性能优化、虚拟列表与长列表渲染、wx.login 登录鉴权流程、隐私协议合规声明、体验评分优化。当用户编写小程序页面、设计自定义组件、封装网络请求、配置分包加载、优化渲染性能、处理登录授权、适配多端平台、或准备小程序审核时激活。即使用户未明确提及小程序，只要涉及 WXML、WXSS、app.json、project.config.json、wx.request、wx.login、setData、triggerEvent、Taro、UniApp、分包、Subpackage、Component 构造器、Page 构造器、getApp、WXS 等关键词也应激活。 |
| [oms-supabase-patterns（Supabase 全栈最佳实践）](skills/tech-stacks/supabase-patterns/SKILL.md) | `skills/tech-stacks/supabase-patterns` | `ZH` | `Scenario-Tested` | [Tests](skills/tech-stacks/supabase-patterns/TEST_SCENARIOS.md) | Supabase 全栈开发最佳实践指南，标准化 Edge Functions 编写、RLS 行级安全策略设计、数据库 Migration 流水线。在用户需要编写 Edge Function、设计数据库表结构、配置 RLS 策略、生成 Migration 脚本、实现 Supabase 鉴权、处理 Webhook 回调时触发。当用户提到「supabase」「edge function」「rls」「row level security」「migration」「supabase auth」「deno function」「数据库安全」「行级安全」「supabase client」或任何涉及 Supabase 后端开发的意图时，必须使用此 Skill。 |
| [unity-development](skills/tech-stacks/unity-development/SKILL.md) | `skills/tech-stacks/unity-development` | `ZH` | `Eval-Backed` | [Tests](skills/tech-stacks/unity-development/TEST_SCENARIOS.md) · [Evals](skills/tech-stacks/unity-development/evals/) | Unity 和 C# 游戏开发专家级指导。涵盖 MonoBehaviour 生命周期、架构设计（MVC/ECS）、性能优化、Addressables 资源管理、UniTask 异步编程、DOTS/ECS 数据驱动架构、Shader Graph/URP 渲染管线、Animator/Playable API 动画系统、以及 Editor 自定义工具开发。当用户编写 Unity C# 脚本、设计游戏系统架构、优化性能、处理资源加载、编写异步逻辑、创建 Shader、配置动画状态机、或开发 Editor 扩展工具时激活。即使用户未明确提及 Unity，只要涉及 MonoBehaviour、ScriptableObject、Addressables、UniTask、DOTS、ECS、URP、Shader Graph、Animator Controller、Playable API、EditorWindow、Custom Inspector 等关键词也应激活。 |
| [oms-vue-element-plus（Vue 3 + Element Plus 最佳实践）](skills/tech-stacks/vue-element-plus/SKILL.md) | `skills/tech-stacks/vue-element-plus` | `ZH` | `Scenario-Tested` | [Tests](skills/tech-stacks/vue-element-plus/TEST_SCENARIOS.md) | 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的中后台 UI 组件。在用户需要生成中后台页面、表单验证、数据表格、弹窗封装、组件双向绑定、Element Plus 主题定制时触发。当用户提到「vue」「vue3」「element plus」「中后台」「后台管理」「admin」「表单」「表格」「el-form」「el-table」「el-dialog」「defineModel」「composition api」或任何涉及 Element Plus 组件开发的意图时，必须使用此 Skill。 |

<!-- SKILLS_INDEX_END -->
