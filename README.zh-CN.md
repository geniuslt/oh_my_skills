[English](README.md) | **简体中文**

# Oh My Skills

> 个人 AI Agent Skills 体系，一处编写，到处复用。

`oh_my_skills` 是一个以 `Skill` 为核心资产、以 `Markdown + PowerShell + Bash` 为主要实现形态的个人开源仓库。它把全局规则、可复用 Skills、模板和分发脚本放在同一处，帮助个人开发者或小团队用更低的拼装成本搭起一套可安装、可验证、可复用的 AI 工作流底座。

采用 `MIT License` 公开发布，并已补齐 `Security`、`Contributing` 等社区健康文件入口。

[License](LICENSE) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Support](#support) · [Skill Pipeline](#skill-pipeline) · [Benchmarks](#evaluation-benchmarks) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)

## 这里适合谁

- 独立开发者 / 一人创业者：想把「点子 -> 需求 -> 项目管理 -> 开发 -> 测试 -> 上线」串成一条能反复复用的个人流程。
- 小团队主理人 / AI 工作流搭建者：想评估这套 Skill 体系是否值得作为团队的规范底座或参考实现。
- 首次访问的开源访客：想快速判断「这是什么、适不适合我、能不能合法用、怎么开始」。

## 首访路径

1. 先看首屏的定位、许可信息和入口链接，快速判断仓库是否适合你。
2. 再走 `Quick Start`，用现有脚本完成安装或最短验证路径。
3. 最后按目录索引打开一个真实的 `SKILL.md`，确认这套体系如何组织可复用能力。

## Quick Start

### 方式一：Claude Code 用户（推荐）

如果你使用 Claude Code，可以直接安装单个 Skill：

```bash
# 安装单个 skill（以 discovery-conceive 为例）
claude install skills/agile-management/discovery-conceive

# 或克隆仓库后批量安装
git clone https://github.com/litao-2071/oh_my_skills.git
cd oh_my_skills && ./install.sh
```

> **兼容性说明：** 仓库中所有 Skill 的 `SKILL.md` 均使用标准 frontmatter 格式（`name` / `description` / `globs`），与 Claude Code Skill 规范完全兼容。其他工具（Cursor、Windsurf、Copilot、Gemini CLI 等）通过 `install.sh` / `install.ps1` 脚本分发。

### 方式二：跨平台脚本安装

支持 7 种 AI 编码工具的一键分发：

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

安装脚本会把 `rules/` 与 `skills/` 中的源资产分发到对应工具目录。`test` 脚本用于做仓库内的结构验证。

| 工具 | 安装目录 | 说明 |
|---|---|---|
| Claude Code | `~/.claude/skills` | 扁平化复制 |
| Cursor | `~/.cursor/skills` | 层级结构 |
| Windsurf | `.windsurfrules` | 合并写入 |
| GitHub Copilot | `~/.copilot/skills` | 层级结构 |
| Gemini CLI | `~/.gemini/skills` | 层级结构 |
| Roo Code | `~/.roo/skills` | 层级结构 |
| Codex | `~/.codex/` | 层级结构 |

如果你只是想先浏览内容，建议直接从下方的 [Skill Pipeline](#skill-pipeline) 了解整体工作流，或进入一个具体 Skill 如 [Discovery Conceive](plugins/agile-management/skills/discovery-conceive/SKILL.md)。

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

## Evaluation Benchmarks

<!-- BENCHMARKS_START -->

每个 `Eval-Verified` 技能都经过 **with_skill vs without_skill** 对照评估。以下是真实跑出的数据，所有原始工件（`benchmark.json`、`grading.json`、`timing.json`）均可在对应 workspace 目录中查阅。

| Skill | Evals | Assertions | With Skill | Without Skill | Delta | Tokens (w / wo) |
|---|---|---|---|---|---|---|
| [conceive](plugins/agile-management/skills/discovery-conceive/SKILL.md) | 3 | 18 | **100%** (18/18) | 5.6% (1/18) | **+94.4%** | 22k / 11k |
| [blueprint](plugins/agile-management/skills/discovery-blueprint/SKILL.md) | 3 | 21 | **100%** (21/21) | 33.3% (7/21) | **+66.7%** | 25k / 16k |
| [architecture](plugins/agile-management/skills/discovery-architecture/SKILL.md) | 3 | 25 | **100%** (25/25) | 84.3% (21/25) | **+15.7%** | 27k / 17k |
| [orch-dispatch](plugins/agile-management/skills/orch-dispatch/SKILL.md) | 3 | 20 | **100%** (20/20) | 62.5% (12/20) | **+37.5%** | 25k / 19k |
| [orch-verify](plugins/agile-management/skills/orch-verify/SKILL.md) | 3 | 22 | **100%** (22/22) | 63.7% (14/22) | **+36.3%** | 14k / 11k |
| [orch-sprint-start](plugins/agile-management/skills/orch-sprint-start/SKILL.md) | 3 | 20 | **100%** (20/20) | 65.0% (13/20) | **+35.0%** | 22k / 11k |
| [orch-status](plugins/agile-management/skills/orch-status/SKILL.md) | 3 | 19 | **100%** (19/19) | 63.3% (12/19) | **+36.7%** | 23k / 14k |
| **Total** | **21** | **145** | **100%** (145/145) | — | — | — |

**如何解读这些数据：**

- **With Skill**: 给 Claude 加载 SKILL.md 后执行任务，对照断言的通过率
- **Without Skill**: 同一个 prompt，不加载任何 Skill，裸模型执行的通过率
- **Delta**: 有 Skill 相对于无 Skill 的提升幅度，越大说明 Skill 的指导价值越高
- **Tokens**: 平均 token 消耗，Skill 通常会增加 token 用量（因为产出更完整的结构化内容）
- **Assertions**: 每个 eval 包含多条客观可验证的断言（如"输出包含数据库表定义"、"使用 CRITICAL/HIGH/MEDIUM 风险标签"），非主观评分

> 评估方法参考 Anthropic 公开文档 [Create strong empirical evaluations](https://docs.anthropic.com/en/docs/build-with-claude/develop-tests)。所有评估原始数据见各 Skill 的 `Verified Report` 链接。

<!-- BENCHMARKS_END -->

## Skill Pipeline

仓库中的 Agile Management 技能组成了一条完整的产品开发流水线，从模糊想法到持续迭代交付：

```
  Conceive ──> Blueprint ──> Architecture ──> Init
  (Verified)   (Verified)    (Verified)       (Structured)

  ┌─────────────────────────────────────────────────┐
  │             Sprint Execution Loop               │
  │                                                 │
  │   Dispatch ──> [Agent Work] ──> Verify          │
  │   (Verified)                    (Verified)      │
  │                                                 │
  │   Status <────────────── Sprint-Start           │
  │   (Verified)                (Verified)          │
  └─────────────────────────────────────────────────┘
```

| 阶段 | Skill | 输入 | 输出 | 质量 |
|---|---|---|---|---|
| 1. 构思 | [conceive](plugins/agile-management/skills/discovery-conceive/SKILL.md) | 模糊想法 | PR/FAQ 愿景文档 | `Eval-Verified` |
| 2. 蓝图 | [blueprint](plugins/agile-management/skills/discovery-blueprint/SKILL.md) | 愿景文档 | Lean PRD + TASK_BOARD | `Eval-Verified` |
| 3. 架构 | [architecture](plugins/agile-management/skills/discovery-architecture/SKILL.md) | PRD | DB Schema + API 契约 + 技术任务 | `Eval-Verified` |
| 4. 初始化 | [orch-init](plugins/agile-management/skills/orch-init/SKILL.md) | 技术方案 | 项目脚手架 + 协作基础设施 | `Structured` |
| 5. 分发 | [orch-dispatch](plugins/agile-management/skills/orch-dispatch/SKILL.md) | TASK_BOARD 任务 | Inbox 简报 + Agent 唤醒 | `Eval-Verified` |
| 6. 验收 | [orch-verify](plugins/agile-management/skills/orch-verify/SKILL.md) | Agent 交付物 | PASS/FAIL 判定 + 状态更新 | `Eval-Verified` |
| 7. 状态 | [orch-status](plugins/agile-management/skills/orch-status/SKILL.md) | TASK_BOARD | 进度报告 + 风险分析 | `Eval-Verified` |
| 8. 迭代 | [orch-sprint-start](plugins/agile-management/skills/orch-sprint-start/SKILL.md) | 当前 Sprint | 归档 + 结转 + 新 Sprint | `Eval-Verified` |

> 想看完整的端到端示例？查看 [阅读清单 Walkthrough](docs/examples/reading-list-walkthrough.md)，它展示了从点子到交付的完整主链路。

### 辅助技能

除了主流水线，仓库还提供跨阶段复用的辅助能力：

| 类别 | Skill | 用途 |
|---|---|---|
| Dev Practices | [prompt-engineering](plugins/dev-practices/skills/prompt-engineering/SKILL.md) | 提示词工程 |
| Dev Practices | [coding-standards](plugins/dev-practices/skills/coding-standards/SKILL.md) | 编码规范审查 |
| Dev Practices | [git-workflow](plugins/dev-practices/skills/git-workflow/SKILL.md) | Git 版本管理 |
| Dev Practices | [session-handoff](plugins/dev-practices/skills/session-handoff/SKILL.md) | 会话交接 |
| Tech Stacks | [vue-element-plus](plugins/tech-stacks/skills/vue-element-plus/SKILL.md) / [supabase-patterns](plugins/tech-stacks/skills/supabase-patterns/SKILL.md) / [unity](plugins/tech-stacks/skills/unity-development/SKILL.md) / [flutter](plugins/tech-stacks/skills/flutter-development/SKILL.md) / [ios](plugins/tech-stacks/skills/ios-development/SKILL.md) / [miniprogram](plugins/tech-stacks/skills/miniprogram-development/SKILL.md) | 技术栈最佳实践 |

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
| [oms-discovery-architecture（系统架构设计 — 路由与协调）](plugins/agile-management/skills/discovery-architecture/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-architecture-workspace/evals/) · [Verified Report](evals/agile-management/discovery-architecture-workspace/) |
| [oms-discovery-architecture-web（Web 后端架构设计）](plugins/agile-management/skills/discovery-architecture-web/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-game（游戏客户端架构设计）](plugins/agile-management/skills/discovery-architecture-game/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-mobile（移动端架构设计）](plugins/agile-management/skills/discovery-architecture-mobile/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-blueprint（敲定产品蓝图）](plugins/agile-management/skills/discovery-blueprint/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-blueprint/evals/) · [Verified Report](evals/agile-management/discovery-blueprint-workspace/) |
| [oms-discovery-conceive（构思发想）](plugins/agile-management/skills/discovery-conceive/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-conceive/evals/) · [Verified Report](evals/agile-management/discovery-conceive-workspace/) |
| [oms-orch-dispatch（任务分发）](plugins/agile-management/skills/orch-dispatch/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-dispatch/evals/) · [Verified Report](evals/agile-management/orch-dispatch-workspace/) |
| [oms-orch-sprint-start（阶段迭代）](plugins/agile-management/skills/orch-sprint-start/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-sprint-start/evals/) · [Verified Report](evals/agile-management/orch-sprint-start-workspace/) |
| [oms-orch-init（初始化项目与协作基础设施）](plugins/agile-management/skills/orch-init/SKILL.md) | `ZH` | `Structured` | - |
| [oms-orch-status（状态播报与看板梳理）](plugins/agile-management/skills/orch-status/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-status/evals/) · [Verified Report](evals/agile-management/orch-status-workspace/) |
| [oms-orch-verify（任务验收）](plugins/agile-management/skills/orch-verify/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-verify/evals/) · [Verified Report](evals/agile-management/orch-verify-workspace/) |

### Dev Practices

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-coding-standards（编码规范）](plugins/dev-practices/skills/coding-standards/SKILL.md) | `ZH` | `Structured` | - |
| [oms-git-workflow（Git 版本管理）](plugins/dev-practices/skills/git-workflow/SKILL.md) | `ZH` | `Structured` | - |
| [oms-prompt-engineering（提示词工程）](plugins/dev-practices/skills/prompt-engineering/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/dev-practices/skills/prompt-engineering/TEST_SCENARIOS.md) |
| [oms-session-handoff（会话交接）](plugins/dev-practices/skills/session-handoff/SKILL.md) | `ZH` | `Structured` | - |

### Scaffold

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-scaffold-add-role（按需添加角色）](plugins/scaffold/skills/add-role/SKILL.md) | `ZH` | `Eval-Ready` | [Eval Spec](evals/scaffold/add-role-workspace/evals/) · [Review](evals/scaffold/add-role-workspace/eval_assessment.md) |

### Tech Stacks

| 技能名称 | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [flutter-development](plugins/tech-stacks/skills/flutter-development/SKILL.md) | `ZH` | `Structured` | - |
| [ios-development](plugins/tech-stacks/skills/ios-development/SKILL.md) | `ZH` | `Structured` | - |
| [miniprogram-development](plugins/tech-stacks/skills/miniprogram-development/SKILL.md) | `ZH` | `Structured` | - |
| [oms-supabase-patterns（Supabase 全栈最佳实践）](plugins/tech-stacks/skills/supabase-patterns/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/tech-stacks/skills/supabase-patterns/TEST_SCENARIOS.md) |
| [unity-development](plugins/tech-stacks/skills/unity-development/SKILL.md) | `ZH` | `Eval-Ready` | [Scenarios](plugins/tech-stacks/skills/unity-development/TEST_SCENARIOS.md) · [Eval Spec](evals/tech-stacks/unity-development/evals/) |
| [oms-vue-element-plus（Vue 3 + Element Plus 最佳实践）](plugins/tech-stacks/skills/vue-element-plus/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/tech-stacks/skills/vue-element-plus/TEST_SCENARIOS.md) |

<!-- SKILLS_INDEX_END -->
