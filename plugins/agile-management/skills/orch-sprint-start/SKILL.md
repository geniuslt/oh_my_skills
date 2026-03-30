---
name: oms-orch-sprint-start
description: As the Orchestrator (lead coordinator/navigator), close out the current Sprint and launch a new iteration. Responsible for scanning for closure, archiving completed tasks, carrying over incomplete tasks, pulling new tasks from the Backlog, and updating Sprint metadata and handoff logs. Activated when the user needs to switch Sprints, end the current phase, start a new iteration, archive tasks, perform Sprint rotation, close out a phase, switch milestones, or mentions sprint start, new phase, iteration switch, or phase rollover.
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-sprint-start (Phase Iteration)

Closes out the current Sprint and launches a new iteration. Archives and seals completed tasks in `TASK_BOARD.md`, smoothly carries over incomplete tasks to the new Sprint, and promotes new tasks from the Backlog to ensure continuous project progress.

> **Prerequisites**: The project has been initialized via `orch-init`, and `TASK_BOARD.md` contains an actionable Sprint task list.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Oh My Skills Standard Workflow v1.0
- **Mandatory Requirements**:
  1. When switching Sprints, incomplete tasks (TODO / IN_PROGRESS / BLOCKED) **must be smoothly carried over**; none may be omitted.
  2. Archived completed tasks **must retain complete historical information** (ID, Owner, completion date, notes).
  3. When updating Sprint titles and timestamps, **the established naming format must be followed**.
  4. **Must read the complete content of TASK_BOARD.md** before any operations to confirm current state.

---

## Advanced Reference Quick Lookup

For detailed templates and checklists, refer to the `references/` directory. When executing the corresponding step, read the relevant file for complete specifications.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Archive Template & Carryover Rules | `references/archive-and-carryover.md` | Steps 2-3: When archiving and carrying over tasks |
| Archive Migration Templates | `references/archive-and-carryover.md` § 5-8 | Step 2.5: When migrating phases to cold storage |
| Sprint Switch Checklist | `references/sprint-switch-checklist.md` | Step 5: During final checks |
| Archive Contract (read-only) | `docs/specs/system_interfaces.md` § 11 | Reference: `[ArchivePhase]` operation sequence |

---

## Execution Steps

### Step 1: Scan for Closure

Read `docs/master/TASK_BOARD.md` and analyze the current Sprint's state:

1. **Tally task counts by status**: DONE / IN_PROGRESS / BLOCKED / TODO / DEFERRED
2. **Confirm closure conditions**:
   - Are there any P0 tasks still IN_PROGRESS or BLOCKED? (If so, warn the user)
   - Are there any BLOCKED tasks that require user decision before carryover?
3. **Output scan summary** for user confirmation before proceeding

### Step 2: Archive Completed Tasks

Refer to `references/archive-and-carryover.md` for the complete archive template.

1. **Convert the current Sprint section to archive format**:
   - Add strikethrough to the title: `~~Phase N - Title~~`
   - Append archive status marker: `DONE — {archive date}`
   - Add archive summary block (completed count/total, blocked count, archive date)
   - Add carry-over task notes
2. Write a "Completed Content" subsection summarizing the Sprint's key outputs (3-6 items)
3. If there were key decisions, retain the "Key Decisions" subsection
4. Move DONE-status task rows to the `## Completed Tasks` table at the bottom

### Step 2.5: Archive Phase to Cold Storage

When the TASK_BOARD contains completed Phase sections (marked `✅ DONE`), migrate them to `docs/master/archive/` before creating the new Sprint. Refer to `references/archive-and-carryover.md` § 5-8 for detailed templates.

> **Trigger**: TASK_BOARD has one or more Phase sections with all active tasks DONE.
> **Contract**: Aligns with `[ArchivePhase]` in `system_interfaces.md` § 11.1.

**Step 2.5.1 — CREATE `archive/phase_{N}.md`**
1. Extract the completed Phase's full section from TASK_BOARD (title through next `---` separator)
2. Extract Completed Tasks table rows belonging to this Phase
3. Extract Handoff History date paragraphs within this Phase's time range (see `[HandoffHistorySplit]` rules in references)
4. Assemble into the `[ArchiveFileTemplate]` format — the file must be independently readable

**Step 2.5.2 — UPDATE `archive/INDEX.md`**
1. Append one row: `| Phase {N} | {topic} | {date range} | {done}/{total} | [phase_{N}.md](phase_{N}.md) |`
2. If `INDEX.md` does not exist, create it with the `[ArchiveIndexTemplate]` header first

**Step 2.5.3 — DELETE from TASK_BOARD**
1. Remove the archived Phase section (title + summary + decisions + task rows)
2. Remove the Phase's rows from the Completed Tasks table
3. Remove migrated Handoff History date paragraphs
4. Update the Archive Summary block: `> Phase 1~{N} archived ({X} tasks), see [Archive Index](archive/INDEX.md).`

**Step 2.5.4 — VERIFY zero-loss**
1. Confirm: task IDs in archive file = task IDs removed from TASK_BOARD
2. Confirm: Handoff date paragraph count in archive = count removed from TASK_BOARD
3. If verification fails, halt and report the discrepancy before proceeding

### Step 3: Carry Over Incomplete Tasks

Refer to `references/archive-and-carryover.md` for carryover rules.

1. **Must carry over these statuses**: TODO, IN_PROGRESS, BLOCKED
2. **Optional carryover**: DEFERRED (requires user confirmation on whether to re-activate)
3. When carrying over, note in the archive summary: `Carry-over tasks: {list carried-over task IDs}`
4. Carried-over tasks **retain their original Status** in the new Sprint

### Step 4: Pull New Tasks from Backlog

1. Check the `## Backlog` table for promotable tasks
2. **Priority ordering**: Sort by Priority, P0 > P1 > P2 > P3
3. **Dependency check**: Confirm prerequisite dependencies are satisfied
4. Move user-specified or high-priority tasks into the new Sprint with Status set to `TODO`
5. If the user has not specified, list candidate tasks for the user to choose from

### Step 5: Create New Sprint Block & Update Metadata

1. Create a new Sprint block, strictly following the established template format:

```markdown
## Current Sprint: Phase {N+1} - {Sprint Theme} IN PROGRESS

> **Goal:** {1-2 sentences describing this phase's objective}
> **Strategy:** {Execution strategy overview}
> **Start Date:** {today's date}
```

2. Create the new Sprint task list table (containing carried-over + new tasks)
3. Append Sprint transition log to `## Handoff History`:

```markdown
### {today's date}
- **[Sprint Switch]** Phase {N} fully completed ({completed count}/{total active count} active tasks completed), archived and sealed. Phase {N+1} "{Sprint Theme}" launched!
- **[Backlog -> Sprint]** {List tasks promoted from Backlog}
- {Other carryover notes}
```

4. Refer to `references/sprint-switch-checklist.md` for the final check

### Step 6: Report Results to User

Output a structured transition report:

```markdown
## Sprint Transition Report

**Archived:** Phase {N} — Completed {X}/{Y} tasks
**Carried Over:** {M} incomplete tasks carried over
**Added:** {K} tasks promoted from Backlog
**New Sprint:** Phase {N+1} "{Theme}" launched

### New Sprint Active Tasks
| ID | Task | Status | Priority |
|----|------|--------|----------|
| ... | ... | ... | ... |

> Please authorize `oms:dispatch` to begin dispatching tasks.
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Phase 3 completed, switching to Phase 4

```
Step 1 Scan Results:
- DONE: 9 items (9 active tasks among T-008 ~ T-020)
- DEFERRED: 4 items (T-011 ~ T-014)
- IN_PROGRESS: 0 items
- BLOCKED: 0 items
-> Closure conditions met, no P0 blockers

Step 2 Archive Output:
## ~~Phase 3 - Standardization & Best Practice Consolidation~~ DONE — 2026-03-13

> **Archive Summary:** Completed 9/9 active tasks | 0 blocked | 4 DEFERRED carried over to Phase 4 | Archived 2026-03-13
> **Carry-over Tasks:** T-011 ~ T-014 (DEFERRED, carried over to Phase 4)

### Completed Content
- Industry best practice research (Cursor Rules, GitHub Copilot, Claude Code, Gemini)
- Full Skill refactoring (YAML globs, tech stack thresholds, Few-Shot examples)
...

Step 5 New Sprint Block:
## Current Sprint: Phase 4 - Skill Ecosystem Expansion & Full-Scale Upgrade Rollout IN PROGRESS
> **Goal:** Activate Skills deferred in Phase 3 while promoting the Skill-Creator upgrade workflow
> **Start Date:** 2026-03-13

Step 5 Handoff Log:
### 2026-03-13
- **[Sprint Switch]** Phase 3 fully completed (9/9 active tasks completed), archived and sealed. Phase 4 launched!
- **[Backlog -> Sprint]** B-007 promoted to T-021, T-011~T-014 restored from DEFERRED to TODO
```

### Negative Example (Don't)

```
Error: Directly switched Sprint while P0 tasks were still IN_PROGRESS
Reason: May lose context of important work in progress; should first confirm completion or explicitly carry over

Error: Archive only says "Phase 3 completed" without listing specific completed content
Reason: Loses historical traceability; cannot quickly review each phase's key outputs

Error: Automatically activated DEFERRED tasks to TODO without asking the user during carryover
Reason: The deferral reason may not yet be resolved; user confirmation is needed on whether to restore

Error: New Sprint block has no goal or strategy, just a task table
Reason: Lacks directional guidance; subsequent dispatches cannot align priorities and execution strategy
```
