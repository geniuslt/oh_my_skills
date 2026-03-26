---
name: oms-orch-init
description: Initialize project scaffolding and Agent collaboration infrastructure (.agents/ directory, TASK_BOARD, Orchestrator Profile) in a brand-new empty directory or one with only a basic template. Serves as the entry point for the orch-* agile management system, establishing the working environment for subsequent discovery pipelines and task dispatching. Use this Skill when the user mentions "new project", "initialize project", "create project", "init project", "build scaffold", "project kickstart", "bootstrap", "create app", "start from scratch", or expresses any intent to start a new project in an empty directory. Supports mainstream frameworks including Next.js, Nuxt, Angular, SvelteKit, Vite, Nest.js, FastAPI, Flutter, etc.
globs: ["package.json", "Cargo.toml", "go.mod", "pom.xml", "pubspec.yaml", "pyproject.toml"]
---

# Skill: oms-orch-init (Initialize Project & Collaboration Infrastructure)

Initialize Agent collaboration scaffolding for a new project, following a **minimal start, recruit on demand** strategy.

> **Design Philosophy**: During project initialization, only the Orchestrator and an empty workspace are created. As the project progresses, new roles are recruited on demand via `oms-add-role`, avoiding the cognitive overhead of generating many empty directories at once.

---

## Usage

```bash
oms-orch-init [framework] [project-name]
oms-orch-init [framework] [project-name] --pm [package-manager]
```

---

## Technical Stack & Constraints

- **Supported Frameworks**: Next.js, Nuxt, Angular, SvelteKit, Vite, Nest.js, FastAPI, Flutter, etc.
- **Mandatory Requirements**:
  1. Must use **non-interactive** scaffold commands (with `--yes`, `--defaults`, etc.), interactive prompts that block the Agent are prohibited
  2. After scaffolding, `.gitignore` and README skeleton must be generated
  3. If the package manager is not specified, the user's preference must be asked first (npm / yarn / pnpm / pip / poetry, etc.)

---

## Execution Steps

### Step 1: Gather Project Information

If not provided by the user, ask only the following **minimum required information**:

- **Project name** (used for document titles and directory names)
- **Project description** (one-sentence summary)
- **Package manager** (ask if not specified)

> **Principle**: Do not ask about roles or tech stack details at this stage. These will naturally emerge during subsequent `oms-discovery-conceive` (brainstorming) or `oms-discovery-blueprint` (planning) phases.

### Step 2: Execute Framework Scaffold Command

Based on the user-specified framework, look up the corresponding non-interactive command template from `references/scaffold-templates.md`.

**When a preset framework matches**: Use the template command directly, replacing `{PROJECT_NAME}` and `{PACKAGE_MANAGER}` placeholders.

**When the framework is not in the preset list**: Search for the framework's official CLI init command, ensuring skip-interactive parameters are included.

### Step 3: Create Agent Collaboration Directory

Create the following **minimum viable structure** in the project root (refer to `references/directory-structures.md`):

```
.agents/
  profiles/
    orchestrator.md             # The only role auto-generated during init
  memory/
    inbox/
    logs/
    archive/

docs/
  master/
    TASK_BOARD.md               # Task Board (SSOT)
```

### Step 4: Generate File Contents

- **orchestrator.md** — Refer to the Orchestrator template in `agent-orchestration/references/role-card-templates.md`
- **TASK_BOARD.md** — Refer to `agent-orchestration/references/task-board-template.md`, create an empty board

### Step 5: Completion Confirmation

Output the created directory tree and next-step suggestions:

```
Project scaffold is ready

Suggested next steps:
1. Have an idea? → Use oms-discovery-conceive to start brainstorming
2. Requirements are clear? → Use oms-discovery-blueprint to plan tasks
3. Need a new role? → Use oms-add-role [role-name] to add on demand
```

---

## Notes

- **Never block and wait**: When encountering steps that require user confirmation (e.g., npm init questionnaire), find CLI parameters that provide defaults to bypass them
- Only create **Orchestrator** during initialization, do not pre-generate any development roles
- All role Profiles are stored flat in `.agents/profiles/`, no nested categorization
- If `.agents/` directory already exists, warn the user and ask whether to overwrite
- All template content is referenced from `references/`, maintaining a single source of truth

---

## Few-Shot Examples

### Positive Example (Do)

**Input**: `oms-orch-init next.js my-saas-app --pm pnpm`

**Execution**:

```bash
# 1. Create Next.js project with non-interactive command
npx create-next-app@latest my-saas-app --typescript --tailwind --eslint --app --src-dir --import-alias "@/*" --use-pnpm

# 2. Create Agent collaboration directory
mkdir -p my-saas-app/.agents/profiles
mkdir -p my-saas-app/.agents/memory/{inbox,logs,archive}
mkdir -p my-saas-app/docs/master

# 3. Generate orchestrator.md and TASK_BOARD.md
```

**Output**:

```
Project scaffold is ready

my-saas-app/
├── .agents/
│   ├── profiles/
│   │   └── orchestrator.md
│   └── memory/
│       ├── inbox/
│       ├── logs/
│       └── archive/
├── docs/master/
│   └── TASK_BOARD.md
├── src/
│   └── app/
├── package.json
├── tsconfig.json
└── ...

Suggested next steps:
1. Have an idea? → Use oms-discovery-conceive to start brainstorming
2. Requirements are clear? → Use oms-discovery-blueprint to plan tasks
3. Need a new role? → Use oms-add-role [role-name] to add on demand
```

### Negative Example (Don't)

**Input**: `oms-orch-init react my-app`

**Incorrect execution**:

```bash
npx create-react-app my-app
```

**Problems**:
1. `create-react-app` has been deprecated by the React team, should not be used
2. May trigger interactive prompts that block the Agent
3. Missing modern development essentials like TypeScript, ESLint, etc.
4. Did not create `.agents/` collaboration directory and `TASK_BOARD.md`
