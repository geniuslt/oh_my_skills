# 🎯 Oh My Skills

> 个人 Agent Skills 体系 — 一处编写，到处复用

基于 [Agent Skills 开放标准](https://agentskills.io)，构建的个人可复用 AI Agent 技能库。

## 支持的工具

| 工具 | 用户级 Skills 路径 | 状态 |
|------|---|---|
| **Claude Code** | `~/.claude/skills/` | ✅ |
| **GitHub Copilot** | `~/.copilot/skills/` | ✅ |
| **Cursor** | `~/.cursor/skills/` | ✅ |
| **Gemini CLI** | `~/.gemini/skills/` | ✅ |
| **Antigravity** | `.agents/skills/` | ✅ |

## 使用方法

由于不同 AI 助手对全局规则和技能字典库的读取机制各不相同，本项目采取了“源文件 + 预制编译”的方式：

### 1. 编译生成适配文件

在项目根目录下运行构建脚本，它会读取 `rules/` 和 `skills/` 的源文件，并为你合并打包出各大工具直接可用（开箱即用）的配置文件。

```powershell
# Windows
.\build.ps1
```

> 编译成功后，所有结果将输出到 **`adapters/`** 目录中。

### 2. 导入到你的项目中

进入 `adapters/` 目录，找到你正在使用的 AI 工具对应的文件夹，里面存放了合并好的全套魔法。你只需要把它们**复制/拖拽**到你的目标项目中即可：

| AI 助手 | 操作方法 |
|---------|----------|
| **Cursor** | 把 `adapters/cursor/.cursorrules` 文件 和 `.cursor/` 目录复制到你的工程根目录 |
| **Windsurf** | 把 `adapters/windsurf/.windsurfrules` 文件复制到你的工程根目录 |
| **Antigravity** | 把 `adapters/antigravity/.agents/` 目录复制到你的工程根目录 |
| **GitHub Copilot** | 把 `adapters/copilot/.github/` 目录复制到你的工程根目录 |
| **Claude Code** | 把 `adapters/claude/CLAUDE.md` 文件复制到你的工程根目录（全局配置请参考官方教程修改 `~/.claude/CLAUDE.md`） |
| **Gemini CLI** | 把 `adapters/gemini/system_prompt.txt` 内容作为上下文传入，或写入特定的预设中 |

## 目录结构

```
oh_my_skills/
├── rules/          # 全局 Rules 源文件（始终生效的行为约束）
├── skills/         # 通用 Skills 源文件（按需激活的专业知识）
├── adapters/       # 编译产物，各AI助手现成配置文件
├── community/      # 项目模板/可选 Skills
└── templates/      # 新建 Skill 的模板
```

### Rules vs Skills

- **Rules** = 人格/底线，始终生效（如"用中文回复"、"不硬编码凭据"）
- **Skills** = 武器库，按需激活（如"Flutter 开发"、"Agent 团队编排"）

## 新建 Skill

你可以参考 `templates/SKILL.template.md`，在 `skills/` 下新建目录并定制你自己的特有技能：

```bash
mkdir skills/my-new-skill
cp templates/SKILL.template.md skills/my-new-skill/SKILL.md
```

完成后，别忘了重新运行一次 `.\build.ps1`，把你的新魔法烧录进 `adapters/` 产物里！


## 可用技能索引

<!-- SKILLS_INDEX_START -->

| 技能名称 | 类型 | 目录 | 描述 |
| :--- | :--- | :--- | :--- |
| [Agent Orchestration（团队编排）](skills/agent-orchestration/SKILL.md) | Core | `skills/agent-orchestration` | Agent 团队编排系统 — 管理多 Agent 协作项目的任务分发、验收、进度查看和 Sprint 管理。使用子命令：dispatch（分发任务）、verify（验收任务）、status（查看进度）、sprint-start（启动新 Sprint）。适用于需要多个专家 Agent 协作的中大型项目。 |
| [Coding Standards（编码规范）](skills/coding-standards/SKILL.md) | Core | `skills/coding-standards` | 通用编码规范 — 跨语言的代码质量标准，包括命名约定、函数设计、错误处理、注释规范、代码组织和安全实践。适用于代码编写、代码审查（Code Review）、重构和 Clean Code 改善。 |
| [Flutter Development](skills/flutter-development/SKILL.md) | Core | `skills/flutter-development` | Flutter 跨平台开发最佳实践 — 涵盖 Dart 3.x、Flutter 3.x、Material 3、Riverpod 状态管理、go_router 导航、Dio 网络请求等。适用于 Flutter 项目的开发、代码审查和架构设计。 |
| [Git Workflow](skills/git-workflow/SKILL.md) | Core | `skills/git-workflow` | Git 工作流规范 — 包括 commit message 格式（Conventional Commits）、分支命名与策略、PR/MR 规范、合并策略等。适用于 git commit、创建分支、提交代码、代码合并和版本管理。 |
| [Init Agent Project（初始化项目脚手架）](skills/init-agent-project/SKILL.md) | Core | `skills/init-agent-project` | 初始化 Agent 协作项目脚手架 — 创建 .agents 目录结构、ROLE_CARD 角色定义、TASK_BOARD 任务看板、日志模板等。适用于搭建新项目、启动多 Agent 协作（前后端、Flutter、iOS、AI 等多角色分工）。 |
| [iOS Development](skills/ios-development/SKILL.md) | Core | `skills/ios-development` | iOS 原生开发最佳实践 — 涵盖 Swift 5.x+、SwiftUI、UIKit、MVVM 架构、Combine/async-await、Swift Package Manager 等。适用于 iOS/iPadOS 原生应用的开发、代码审查和架构设计。 |
| [微信小程序开发](skills/miniprogram-development/SKILL.md) | Core | `skills/miniprogram-development` | 微信小程序原生开发最佳实践 — 涵盖 WXML/WXSS/JS(TS)、自定义组件、分包加载、性能优化、wx API 等。适用于微信小程序的开发、代码审查和架构设计。 |
| [Project Planning（项目规划）](skills/project-planning/SKILL.md) | Core | `skills/project-planning` | 项目规划与需求分析 — 从模糊想法到可执行计划的系统化方法论，包括需求分析、用户故事编写、任务拆解（WBS）、优先级排序和 PRD 文档模板。适用于新项目启动、功能规划、需求评审、Sprint Planning 和 Roadmap 制定。 |
| [prompt-engineering (提示词工程)](skills/prompt-engineering/SKILL.md) | Core | `skills/prompt-engineering` | 提示词工程最佳实践 — 指导 Agent 编写和优化 Prompt，包含角色设定、思维链 (CoT)、少样本 (Few-Shot)、结构化输出防幻觉等技巧。当用户要求设计 prompt、写提示词、生成 prompt、优化 prompt 或写 system prompt 时触发。 |
| [Session Handoff（会话交接）](skills/session-handoff/SKILL.md) | Core | `skills/session-handoff` | 会话上下文交接 — 当对话过长、上下文接近上限或回复质量下降时，采集项目状态快照并生成交接文档和新会话启动提示词。适用于切换会话、新开对话、上下文溢出、延续工作等场景。 |
| [vue-element-plus](community/vue-element-plus/SKILL.md) | Community | `community/vue-element-plus` | 封装 Vue 3 + Element Plus 的最佳实践，指导 AI Agent 编写高质量的 UI 组件。在生成中后台页面、表单、表格等涉及 Element Plus 的组件时触发。 |

<!-- SKILLS_INDEX_END -->
