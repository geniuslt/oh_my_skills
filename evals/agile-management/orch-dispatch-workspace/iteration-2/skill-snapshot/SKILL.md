---
name: oms-orch-dispatch
description: As the Orchestrator (lead coordinator/navigator), dispatch project tasks in a standardized manner to designated Agent roles. Responsible for creating structurally complete Inbox briefs (including test requirements and acceptance criteria), updating TASK_BOARD status, performing pre-dispatch self-checks, and formally waking up sub-Agents for execution. Activated when the user needs to dispatch tasks, assign work orders, schedule Agents, start sub-task execution, create task briefs, trigger workflow dispatch, or mentions dispatch, assign tasks, distribute work, or schedule roles.
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md", ".agents/profiles/*.md"]
---

# Skill: oms-orch-dispatch (Task Dispatch)

Manages the core execution loop of multi-Agent collaborative projects. Dispatches a task in a standardized manner to the corresponding Agent, creates a structurally complete Inbox brief, and updates the task board status. Once dispatch is complete, wakes up the target Agent to begin executing code or concrete work.

> **Prerequisites**: The project must have been initialized via `orch-init`, and a `TASK_BOARD.md` containing TODO-status tasks must have been established through `project-discovery` or manual creation.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Oh My Skills Standard Workflow v1.0
- **Mandatory Requirements**:
  1. When generating an Inbox brief, **must include** verification environment/test cases.
  2. Before dispatching, must first read the current state of `TASK_BOARD.md` to confirm no locks or blockers.
  3. The Inbox brief must contain all required sections; omitting any section is prohibited.
  4. AC (Acceptance Criteria) must satisfy the SMART principle (Specific, Measurable, Achievable, Relevant, Testable).

---

## Advanced Reference Quick Lookup

For detailed templates and checklists, refer to the `references/` directory. When executing the corresponding step, read the relevant file for complete specifications.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Inbox Brief Template Library | `references/inbox-templates.md` | Step 2: When creating the Inbox brief, select the template based on task type |
| Pre-Dispatch Checklist | `references/pre-dispatch-checklist.md` | Step 4: When performing the pre-dispatch defense check |

---

## Execution Steps

### Step 1: Read Context

1. Read `docs/master/TASK_BOARD.md`, find the corresponding task row, and confirm:
   - Task name and description
   - Priority
   - Whether prerequisite dependencies are completed (Status = DONE)
   - Acceptance Criteria (AC)
   > **Note:** TASK_BOARD uses a tiered hot/cold structure. All dispatch operations target the hot zone. For historical task information, refer to `archive/INDEX.md`.

2. Read the corresponding role's Profile: `.agents/profiles/{role_name}.md`
   - If the Profile does not exist, abort dispatch and prompt to create one: `oms-scaffold-add-role {role_name}`

3. Read related context files (based on task nature):
   - Involves API -> `docs/specs/` or interface definitions in the corresponding PRD
   - Involves product requirements -> `docs/1_prd/`
   - Has prerequisite tasks -> Read prerequisite task logs in `.agents/memory/logs/`

### Step 2: Create Inbox Brief

Create a brief file under `.agents/memory/inbox/`, naming convention: `{ROLE}_{TASK_ID}.md`

Based on the task type, select the corresponding template from `references/inbox-templates.md` (Code Development / Skill Upgrade / Documentation Planning / Infrastructure Tooling). The brief **must contain all of the following sections** (omitting any section is prohibited), and a status marker must be attached at the top:

1. YAML frontmatter (`oms:status: IN_PROGRESS`)
2. Title and metadata (priority, prerequisites, dispatch time)
3. Task objective (2-4 sentence description)
4. Existing code (read-only reference)
5. Backend API / interface contracts
6. Files to create/modify
7. Test requirements (including specific quantities and coverage scope)
8. Guidelines to follow (list relevant Skill paths)
9. Acceptance criteria (quantifiable AC)
10. Notes (permission boundaries)

### Step 3: Update TASK_BOARD State Machine

Change the corresponding task row's Status from `TODO` to `IN_PROGRESS`.

Append a dispatch log entry in the Handoff History section:
```markdown
### {today's date}
- **[Orchestrator -> {role}]** {Task ID} dispatched: {brief task description}
```

### Step 4: Pre-Dispatch Final Defense Check (Self-Check)

Read `references/pre-dispatch-checklist.md` for the complete checklist. At minimum, ensure the following 4 items pass:

- [ ] **Topology check**: All prerequisite Dependencies tasks are in DONE status
- [ ] **Format check**: Inbox file contains all required sections (refer to the 10-item checklist in Step 2)
- [ ] **AC check**: Acceptance criteria satisfy the SMART principle; must not be vague
- [ ] **Skill-type tasks**: AC includes requirements for SKILL.md line limits, references/, Few-Shot examples, etc.

### Step 5: Formally Wake Up Sub-Agent (Invoke Sub-Agent)

Use the current tool's sub-Agent/sub-conversation capability, passing in the following Prompt:

1. Declaration: Inform the sub-Agent that its identity is `[role name]`, and the project is `[project name]`.
2. Inject context: Direct it to fully read `.agents/profiles/{role_name}.md` and the just-created Inbox brief.
3. Boundary constraints: Explicitly state it must not modify code outside its permission boundaries (especially other workspaces).
4. **Mandatory closing 5-step sequence** (must be explicitly instructed to the sub-Agent in the dispatch):
   - A. After completion, modify the global `TASK_BOARD.md`, setting its task's Status to `DONE`.
   - B. Modify the `oms:status` at the top of its own Inbox work order to `DONE`.
   - C. Write its execution log to `.agents/memory/logs/{TASK_ID}_{role}_{YYYYMMDD}.md`.
   - D. Strictly follow `skills/dev-practices/git-workflow/SKILL.md` for Git commits.
   - E. Print a task completion or blocker feedback report.

### Step 6: Stand By and Assist with Verification (Orchestrator Loop)

When the sub-Agent declares completion and returns control, the Orchestrator immediately auto-verifies the closing sequence:
1. Has the TASK_BOARD status changed?
2. Is there a corresponding file under `.agents/memory/logs/`?
3. (Optional) Are there commit records?

If the sub-Agent missed any steps, the Orchestrator should complete them in the current main session, or directly invoke `oms-orch-verify` for review.

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Dispatch a backend API development task

```
Step 1 Output:
- Task: T-102 Develop Login API
- Priority: P0
- Prerequisite: T-101 Database Schema DONE
- AC: Login API returns JWT Token, supports email+password login

Step 2 Inbox Brief Key Sections:
## Acceptance Criteria (AC)
- [ ] POST /api/v1/auth/login accepts {email, password}, returns {token, user}
- [ ] Wrong password returns 401, format error returns 422
- [ ] JWT Token validity period is 24 hours
- [ ] Unit test coverage: 3 paths covering normal login, wrong password, user not found
- [ ] Code conforms to coding-standards guidelines

Step 4 Self-Check Results:
- [x] Topology check: T-101 DONE
- [x] Format check: 10/10 sections complete
- [x] AC check: All 5 items are quantifiable and testable
```

### Negative Example (Don't)

```
Error: Directly woke up sub-Agent without creating an Inbox brief
Reason: Sub-Agent lacks structured task context, will develop blindly or ask repeated questions

Error: AC written as "complete login feature" or "code is done"
Reason: Does not satisfy the SMART principle; cannot objectively determine pass/fail during acceptance

Error: Dispatched T-102 while prerequisite T-101 was still IN_PROGRESS
Reason: Violates topological dependencies; backend may develop based on incomplete database design
```
