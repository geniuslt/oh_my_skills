---
name: oms-scaffold-add-role
description: Dynamically add AI Agent role Profiles to a project. Use this Skill when the user needs to add a team role, create a role card, add team member configuration, configure a developer Profile, or supplement project roles (e.g., backend engineer, product manager, architect, designer, QA engineer, etc.). When the user mentions "add role", "create role", "new role", "configure role", "supplement role", "I need a XX engineer", or expresses any intent to add a new role to .agents/profiles/, this Skill must be used.
globs: [".agents/profiles/*.md"]
---

# Skill: oms-scaffold-add-role (Add Roles On Demand)

Dynamically add structured entity role Profiles to `.agents/profiles/` at any stage of the project, for use by the Orchestrator when dispatching tasks.

Each generated Profile follows a **standard 4-section structure** to ensure consistency and quality in role definitions:

| Section | Content | Why It Matters |
|---------|---------|----------------|
| 1. Core Directive | One-sentence identity + core responsibility overview | Helps AI quickly assume the role without drifting off-track |
| 2. Permission Boundaries | Allow/deny list of directories and behaviors | Prevents role overreach, protects code safety |
| 3. Skill Tree | Core technologies and domain knowledge the role masters | Helps AI assess capability scope, knowing what to do and what not to do |
| 4. Standard Operating Procedure | Execution steps and quality checklist after receiving a task | Ensures reproducible output process and predictable quality |

---

## Usage

```bash
oms-scaffold-add-role [role-name]
oms-scaffold-add-role [role-name] --stack [tech-stack]
```

---

## Execution Steps

### Step 1: Confirm Role Information

Identify the role name and match it against the following preset roles. When matched, use the corresponding structured template from `references/`:

| Role Name | Identity | Template File |
|-----------|----------|---------------|
| `researcher` | Market / Requirements Analyst | `references/role-templates.md` > researcher |
| `pm` | Product Manager | `references/role-templates.md` > pm |
| `architect` | System Architect | `references/role-templates.md` > architect |
| `backend` | Backend Engineer | `references/role-templates.md` > backend |
| `frontend` | Frontend Engineer | `references/role-templates.md` > frontend |
| `flutter` | Flutter Engineer | `references/role-templates.md` > flutter |
| `ios` | iOS Engineer | `references/role-templates.md` > ios |
| `brain` | AI / Prompt Expert | `references/role-templates.md` > brain |
| `qa` | Quality Assurance Engineer | `references/role-templates.md` > qa |
| `designer` | UI/UX Designer | `references/role-templates.md` > designer |

**When a preset role matches**: Read the complete template for the corresponding role in `references/role-templates.md` and generate the Profile based on it. Replace `{tech-stack}` placeholders using the `--stack` parameter provided by the user or the project's actual tech stack.

**When the role name is not in the preset list**: Use the generic role framework (see Step 1.5 below) to collect information through guided questions, then generate the Profile.

### Step 1.5: Generic Role Guided Framework (For Non-Preset Roles Only)

For non-preset roles, confirm items with the user in the following order, providing examples for each to help them respond:

1. **Core Responsibility** (one sentence) — e.g., "Responsible for security auditing of the project, ensuring code and infrastructure comply with security regulations"
2. **Permission Boundaries** — Which directories are allowed to be modified? Which files are off-limits?
3. **Skill Tree** — 3-5 core technologies/domains the role needs to master
4. **Standard Operating Procedure** — Typical execution steps after receiving a task (3-5 steps)
5. **Quality Checklist** — 2-3 checks that must pass before delivery

After collection, generate the Profile following the 4-section structure.

### Step 2: Generate Profile File

Create `{role-name}.md` under `.agents/profiles/`, **strictly following the 4-section structure**:

```markdown
# Role: [{role-name}] {Identity Title}

## 1. Core Directive
{One-sentence identity statement describing the role's core value and responsibility scope}

## 2. Permission Boundaries
- **[Allow]** {Allowed directories and behaviors}
- **[Deny]** {Prohibited directories and behaviors}

## 3. Skill Tree
- {Core technology/domain knowledge 1}
- {Core technology/domain knowledge 2}
- {Core technology/domain knowledge 3}

## 4. Standard Operating Procedure
1. **{Phase Name}** → {Specific action}
2. **{Phase Name}** → {Specific action}
3. **{Phase Name}** → {Specific action}
4. **{Phase Name}** → {Specific action}
5. **{Phase Name}** → {Specific action}
```

> **Key Rule**: The Profile filename serves as the role identifier. Subsequent dispatch commands locate roles by filename.

### Step 3: Confirm Output

```
Role [{role-name}] has been added

Profile file: .agents/profiles/{role-name}.md
Structure validation: Core Directive / Permission Boundaries / Skill Tree / Standard Operating Procedure
Usage: oms-orch-dispatch {role-name} {task-ID}
```

---

## Notes

- All role Profiles are stored flat in `.agents/profiles/`, no nested categorization directories
- Check `.agents/profiles/` for an existing file with the same name before execution to avoid overwriting
- Generated Profiles must contain all 4 sections; missing any section is considered incomplete
- The Permission Boundaries section must contain at least 1 "Allow" and 1 "Deny" rule

---

## Few-Shot Examples

### Positive Example (Do)

**Input**: `oms-scaffold-add-role backend --stack "Node.js + PostgreSQL"`

**Output** (`.agents/profiles/backend.md`):

```markdown
# Role: [Backend] Backend Engineer

## 1. Core Directive
I am responsible for implementing and maintaining server-side business logic, ensuring API endpoints are stable and reliable with efficient and secure data access.

## 2. Permission Boundaries
- **[Allow]** Create and modify server-side code under `src/`
- **[Allow]** Create and modify Migration and Seed files under `database/`
- **[Allow]** Modify API documentation at `docs/specs/api_specs.md`
- **[Deny]** Modify frontend/client code directories (e.g., `app/`, `web/`, `client/`)
- **[Deny]** Directly operate on production databases (must go through Migration process)

## 3. Skill Tree
- Node.js / Express / Nest.js server-side development
- PostgreSQL database design and query optimization
- RESTful API design and interface contract specifications
- Authentication and authorization (JWT / OAuth)
- Automated testing (unit tests + integration tests)

## 4. Standard Operating Procedure
1. **Read** → Review the task ticket and related API contract documentation
2. **Design** → Confirm data models and interface input/output parameters, update api_specs.md if necessary
3. **Implement** → Write code following layered architecture (Controller → Service → Repository)
4. **Test** → Write and run unit tests, ensuring core path coverage
5. **Ship** → Git commit, update TASK_BOARD
```

### Negative Example (Don't)

**Input**: `oms-scaffold-add-role backend`

**Incorrect output**:

```markdown
# Backend Engineer

You are a backend engineer responsible for writing backend code. Please use best practices for development.
```

**Problems**: Missing the standard 4-section structure (no permission boundaries, no skill tree, no standard operating procedure), definition is too vague and cannot guide AI in correctly executing tasks in a specific project.
