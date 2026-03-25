**English** | [简体中文](README.zh-CN.md)

# Oh My Skills

> Personal AI Agent Skills — write once, reuse everywhere.

`oh_my_skills` is an open-source repository built around reusable `Skills` as first-class assets. It combines global rules, composable Skills, templates, and distribution scripts in one place — helping solo developers and small teams assemble an installable, verifiable, and reusable AI workflow foundation with minimal effort.

Released under `MIT License` with full community health files.

[License](LICENSE) · [Security](SECURITY.md) · [Contributing](CONTRIBUTING.md) · [Support](#support) · [Skill Pipeline](#skill-pipeline) · [Benchmarks](#evaluation-benchmarks) · [Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md)

## Who Is This For

- **Solo developers / indie hackers** — want a repeatable personal pipeline from idea → requirements → project management → development → testing → launch.
- **Small team leads / AI workflow builders** — evaluating whether this Skill system is worth adopting as a team standard or reference implementation.
- **First-time visitors** — want to quickly assess: what is this, does it fit my needs, can I legally use it, how do I start?

## Quick Start

### Option 1: Claude Code Plugin (Recommended)

Add the marketplace and install skill plugins:

```bash
# Add the Oh My Skills marketplace
/plugin marketplace add geniuslt/oh_my_skills

# Install a plugin (e.g., agile-management)
/plugin install agile-management@oh-my-skills
```

> **Compatibility:** All `SKILL.md` files use standard frontmatter format (`name` / `description` / `globs`), fully compatible with Claude Code's Skill specification. For other tools (Cursor, Windsurf, Copilot, Gemini CLI, etc.), use the cross-platform install scripts below.

### Option 2: Cross-Platform Script Install

One-command distribution to 7 AI coding tools:

```powershell
# Windows
.\install.ps1
.\test.ps1
```

```bash
# macOS / Linux
git clone https://github.com/geniuslt/oh_my_skills.git
cd oh_my_skills && ./install.sh
./test.sh
```

| Tool | Install Path | Method |
|---|---|---|
| Claude Code | `~/.claude/skills` | Flat copy |
| Cursor | `~/.cursor/skills` | Hierarchical |
| Windsurf | `.windsurfrules` | Merge |
| GitHub Copilot | `~/.copilot/skills` | Hierarchical |
| Gemini CLI | `~/.gemini/skills` | Hierarchical |
| Roo Code | `~/.roo/skills` | Hierarchical |
| Codex | `~/.codex/` | Hierarchical |

To browse first, jump to the [Skill Pipeline](#skill-pipeline) for an overview, or open a specific Skill like [Discovery Conceive](plugins/agile-management/skills/discovery-conceive/SKILL.md).

## Why Trust This Repo

- Skill design follows Anthropic's public best practices — prompt engineering, XML tags, examples, evaluations, and Claude memory.
- Quality signals are transparently presented across four tiers: `Structured` → `Scenario-Tested` → `Eval-Ready` → `Eval-Verified`.
- Real evaluation results and human reviews are clearly distinguished — "eval-ready" is never misrepresented as "verified."

See [Skill Quality Signals](docs/best-practices/skill-quality-signals.md) for the full model.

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

Every `Eval-Verified` skill has been tested in a **with_skill vs without_skill** controlled comparison. The data below is from real runs — all raw artifacts (`benchmark.json`, `grading.json`, `timing.json`) are available in each skill's workspace directory.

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

**How to read this data:**

- **With Skill**: Pass rate when Claude loads the SKILL.md before executing the task
- **Without Skill**: Pass rate for the same prompt with no Skill loaded (bare model)
- **Delta**: Improvement from having the Skill — higher means more instructional value
- **Tokens**: Average token consumption. Skills typically increase token usage (because they produce more complete structured output)
- **Assertions**: Each eval contains multiple objectively verifiable assertions (e.g., "output contains database table definitions", "uses CRITICAL/HIGH/MEDIUM risk labels") — not subjective scores

> Evaluation methodology follows Anthropic's [Create strong empirical evaluations](https://docs.anthropic.com/en/docs/build-with-claude/develop-tests). All raw data is linked from each skill's `Verified Report`.

<!-- BENCHMARKS_END -->

## Skill Pipeline

The Agile Management skills form a complete product development pipeline — from vague idea to continuous iterative delivery:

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

| Phase | Skill | Input | Output | Quality |
|---|---|---|---|---|
| 1. Conceive | [conceive](plugins/agile-management/skills/discovery-conceive/SKILL.md) | Vague idea | PR/FAQ vision doc | `Eval-Verified` |
| 2. Blueprint | [blueprint](plugins/agile-management/skills/discovery-blueprint/SKILL.md) | Vision doc | Lean PRD + TASK_BOARD | `Eval-Verified` |
| 3. Architecture | [architecture](plugins/agile-management/skills/discovery-architecture/SKILL.md) | PRD | DB Schema + API contracts + tech tasks | `Eval-Verified` |
| 4. Init | [orch-init](plugins/agile-management/skills/orch-init/SKILL.md) | Tech plan | Project scaffold + collaboration infra | `Structured` |
| 5. Dispatch | [orch-dispatch](plugins/agile-management/skills/orch-dispatch/SKILL.md) | TASK_BOARD items | Inbox briefing + Agent activation | `Eval-Verified` |
| 6. Verify | [orch-verify](plugins/agile-management/skills/orch-verify/SKILL.md) | Agent deliverables | PASS/FAIL verdict + status update | `Eval-Verified` |
| 7. Status | [orch-status](plugins/agile-management/skills/orch-status/SKILL.md) | TASK_BOARD | Progress report + risk analysis | `Eval-Verified` |
| 8. Sprint-Start | [orch-sprint-start](plugins/agile-management/skills/orch-sprint-start/SKILL.md) | Current Sprint | Archive + carryover + new Sprint | `Eval-Verified` |

> Want an end-to-end example? See the [Reading List Walkthrough](docs/examples/reading-list-walkthrough.md) — it demonstrates the full pipeline from idea to delivery.

### Supporting Skills

Cross-cutting capabilities reused across all phases:

| Category | Skill | Purpose |
|---|---|---|
| Dev Practices | [prompt-engineering](plugins/dev-practices/skills/prompt-engineering/SKILL.md) | Prompt writing and optimization |
| Dev Practices | [coding-standards](plugins/dev-practices/skills/coding-standards/SKILL.md) | Code review and style enforcement |
| Dev Practices | [git-workflow](plugins/dev-practices/skills/git-workflow/SKILL.md) | Git version management |
| Dev Practices | [session-handoff](plugins/dev-practices/skills/session-handoff/SKILL.md) | Session context handoff |
| Tech Stacks | [vue-element-plus](plugins/tech-stacks/skills/vue-element-plus/SKILL.md) / [supabase-patterns](plugins/tech-stacks/skills/supabase-patterns/SKILL.md) / [unity](plugins/tech-stacks/skills/unity-development/SKILL.md) / [flutter](plugins/tech-stacks/skills/flutter-development/SKILL.md) / [ios](plugins/tech-stacks/skills/ios-development/SKILL.md) / [miniprogram](plugins/tech-stacks/skills/miniprogram-development/SKILL.md) | Tech stack best practices |

## Support

If you run into issues:

1. Check this README and [Quick Start](#quick-start) first — most issues are installation or path related.
2. See [Contributing](CONTRIBUTING.md) for how to file Issues or open PRs.
3. Security concerns → [Security](SECURITY.md).

## Roadmap & Changelog

- [ROADMAP.md](ROADMAP.md): Where the project is headed and current priorities.
- [CHANGELOG.md](CHANGELOG.md): Notable changes — helps you catch up quickly.

Want to contribute? Start with [CONTRIBUTING.md](CONTRIBUTING.md). More docs at [docs/index.md](docs/index.md).

## Skill Index

<!-- SKILLS_INDEX_START -->

### Agile Management

| Skill | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-discovery-architecture (System Architecture — Router & Coordination)](plugins/agile-management/skills/discovery-architecture/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-architecture-workspace/evals/) · [Verified Report](evals/agile-management/discovery-architecture-workspace/) |
| [oms-discovery-architecture-web (Web Backend Architecture)](plugins/agile-management/skills/discovery-architecture-web/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-game (Game Client Architecture)](plugins/agile-management/skills/discovery-architecture-game/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-architecture-mobile (Mobile Architecture)](plugins/agile-management/skills/discovery-architecture-mobile/SKILL.md) | `ZH` | `Structured` | - |
| [oms-discovery-blueprint (Product Blueprint)](plugins/agile-management/skills/discovery-blueprint/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-blueprint/evals/) · [Verified Report](evals/agile-management/discovery-blueprint-workspace/) |
| [oms-discovery-conceive (Idea Conception)](plugins/agile-management/skills/discovery-conceive/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/discovery-conceive/evals/) · [Verified Report](evals/agile-management/discovery-conceive-workspace/) |
| [oms-orch-dispatch (Task Dispatch)](plugins/agile-management/skills/orch-dispatch/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-dispatch/evals/) · [Verified Report](evals/agile-management/orch-dispatch-workspace/) |
| [oms-orch-sprint-start (Sprint Switch)](plugins/agile-management/skills/orch-sprint-start/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-sprint-start/evals/) · [Verified Report](evals/agile-management/orch-sprint-start-workspace/) |
| [oms-orch-init (Project Initialization)](plugins/agile-management/skills/orch-init/SKILL.md) | `ZH` | `Structured` | - |
| [oms-orch-status (Status Report & Board Grooming)](plugins/agile-management/skills/orch-status/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-status/evals/) · [Verified Report](evals/agile-management/orch-status-workspace/) |
| [oms-orch-verify (Task Verification)](plugins/agile-management/skills/orch-verify/SKILL.md) | `ZH` | `Eval-Verified` | [Eval Spec](evals/agile-management/orch-verify/evals/) · [Verified Report](evals/agile-management/orch-verify-workspace/) |

### Dev Practices

| Skill | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-coding-standards (Coding Standards)](plugins/dev-practices/skills/coding-standards/SKILL.md) | `ZH` | `Structured` | - |
| [oms-git-workflow (Git Workflow)](plugins/dev-practices/skills/git-workflow/SKILL.md) | `ZH` | `Structured` | - |
| [oms-prompt-engineering (Prompt Engineering)](plugins/dev-practices/skills/prompt-engineering/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/dev-practices/skills/prompt-engineering/TEST_SCENARIOS.md) |
| [oms-session-handoff (Session Handoff)](plugins/dev-practices/skills/session-handoff/SKILL.md) | `ZH` | `Structured` | - |

### Scaffold

| Skill | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [oms-scaffold-add-role (Add Agent Role)](plugins/scaffold/skills/add-role/SKILL.md) | `ZH` | `Eval-Ready` | [Eval Spec](evals/scaffold/add-role-workspace/evals/) · [Review](evals/scaffold/add-role-workspace/eval_assessment.md) |

### Tech Stacks

| Skill | Language | Quality | Evidence |
| :--- | :--- | :--- | :--- |
| [flutter-development](plugins/tech-stacks/skills/flutter-development/SKILL.md) | `ZH` | `Structured` | - |
| [ios-development](plugins/tech-stacks/skills/ios-development/SKILL.md) | `ZH` | `Structured` | - |
| [miniprogram-development](plugins/tech-stacks/skills/miniprogram-development/SKILL.md) | `ZH` | `Structured` | - |
| [oms-supabase-patterns (Supabase Full-Stack Patterns)](plugins/tech-stacks/skills/supabase-patterns/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/tech-stacks/skills/supabase-patterns/TEST_SCENARIOS.md) |
| [unity-development](plugins/tech-stacks/skills/unity-development/SKILL.md) | `ZH` | `Eval-Ready` | [Scenarios](plugins/tech-stacks/skills/unity-development/TEST_SCENARIOS.md) · [Eval Spec](evals/tech-stacks/unity-development/evals/) |
| [oms-vue-element-plus (Vue 3 + Element Plus)](plugins/tech-stacks/skills/vue-element-plus/SKILL.md) | `ZH` | `Scenario-Tested` | [Scenarios](plugins/tech-stacks/skills/vue-element-plus/TEST_SCENARIOS.md) |

<!-- SKILLS_INDEX_END -->
