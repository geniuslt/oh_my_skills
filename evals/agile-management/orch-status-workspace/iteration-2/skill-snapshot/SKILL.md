---
name: oms-orch-status
description: As the Orchestrator (lead coordinator/navigator), generate a current Sprint execution status report based on the TASK_BOARD, and optionally perform board grooming operations. Responsible for tallying task progress, identifying blocker risks, analyzing execution trends, generating visual summaries, and providing action recommendations. After user confirmation, can directly execute board adjustments (priority changes, task splitting, Backlog additions/removals, unblocking). Activated when the user needs to view project status, check progress, inspect blockers, conduct Sprint retrospectives, get task statistics, receive status updates, report progress, adjust the board, groom tasks, change priorities, or mentions status, progress, board status, sprint report, how's it going, what's the progress, adjust priority, split task, or add a requirement.
globs: ["docs/master/TASK_BOARD.md"]
---

# Skill: oms-orch-status (Status Report & Board Grooming)

Reads `TASK_BOARD.md` to provide the user with a quick summary of the current Sprint's project progress. Outputs a structured status report including progress overview, blocker analysis, execution trends, and action recommendations. After user confirmation, can directly execute board adjustment operations.

> **Prerequisites**: The project has been initialized via `orch-init`, and `TASK_BOARD.md` contains an active Sprint task list.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Oh My Skills Standard Workflow v1.0
- **Mandatory Requirements**:
  1. Must read the **complete content** of `TASK_BOARD.md` (including Sprint task list, Backlog, Handoff History).
  2. Statistical data must be **precise**; estimates or omissions of tasks are not allowed.
  3. Report format must be **structured**, using a fixed template for output.
  4. Action recommendations must be **data-driven**; speculation without evidence is not allowed.

---

## Advanced Reference Quick Lookup

For detailed templates and rules, refer to the `references/` directory. When executing the corresponding step, read the relevant file for complete specifications.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Status Report Template & Visualization Format | `references/report-templates.md` | Step 3: When generating the report |
| Recommendation Generation Rules & Risk Identification | `references/recommendation-rules.md` | Step 4: When generating action recommendations |

---

## Execution Steps

### Step 1: Read the Board

Fetch the complete content of `docs/master/TASK_BOARD.md` and identify:

1. **Archive Summary** — Read the archive summary block at the top of TASK_BOARD; extract the archived Phase range (1~{N}) and total archived task count ({X}). If no archive summary exists, skip this sub-step.
2. **Current Active Sprint** — Find the Sprint block marked as `IN PROGRESS`
3. **Task List** — Extract all task rows and their fields (ID, Task, Owner, Status, Priority, Dependencies, AC)
4. **Handoff History** — Get the most recent handoff logs (last 5-10 entries)
5. **Backlog** — Check candidate tasks in the backlog pool

### Step 2: Aggregate Statistics

Categorize and tally the tasks in the current Sprint:

| Dimension | Statistics Content |
|-----------|-------------------|
| **By Status** | How many DONE / IN_PROGRESS / BLOCKED / TODO / DEFERRED items each |
| **By Priority** | How many P0 / P1 / P2 items each, and which ones are incomplete |
| **By Owner** | How many items each Agent is responsible for, how many completed |
| **Completion Rate** | `DONE count / (Total - DEFERRED count)` x 100% |

Additional analysis:
- **Blocked tasks**: List each BLOCKED task's blocking reason and duration
- **Long-running IN_PROGRESS**: Flag tasks that have been IN_PROGRESS for more than 2 days
- **Dependency chain risks**: Check whether any TODO tasks have prerequisites that are not yet completed

### Step 3: Generate Report

Refer to `references/report-templates.md` to select the appropriate report template. Standard report format:

```markdown
## Sprint Status Report

**Sprint:** Phase {N} - {Theme}
**Report Date:** {today's date}
**Completion Rate:** {X}% ({DONE count}/{active total})
**Archive:** Phase 1~{N} archived ({X} tasks), see [archive/INDEX.md](docs/master/archive/INDEX.md)

---

### Progress Overview

| Status | Count | Tasks |
|--------|-------|-------|
| DONE | {X} | {T-XXX, T-YYY} |
| IN_PROGRESS | {Y} | {T-ZZZ (@Owner)} |
| BLOCKED | {Z} | {T-WWW (blocker summary)} |
| TODO | {W} | {T-VVV} |

### Progress Bar

{Completion rate visualization — using text progress bar}

### Latest Updates

{Summarize the most recent 3-5 key events from Handoff History}

### Risks & Blockers

{List risk items that need attention; if none, write "No blocker risks at this time"}

### Recommended Next Steps

{2-4 action recommendations based on data analysis}
```

### Step 4: Generate Action Recommendations

Refer to `references/recommendation-rules.md` to generate data-driven recommendations. Basic rules:

1. **Has BLOCKED tasks** -> Recommend prioritizing unblocking
2. **Has long-running IN_PROGRESS** -> Recommend checking progress or splitting tasks
3. **Completion rate > 80%** -> Recommend preparing for Sprint transition (`oms-orch-sprint-start`)
4. **P0 tasks not started** -> Recommend immediate dispatch (`oms-orch-dispatch`)
5. **Backlog has ready tasks** -> If current Sprint capacity allows, recommend promoting them
6. **Historical comparison requested** -> Load `archive/INDEX.md` to locate the target Phase, then read the corresponding `archive/phase_{N}.md` for historical data. Always label such data with its source (e.g., "Source: archive/phase_3.md") so the user knows it comes from the cold archive rather than the live board.

### Step 5: Board Grooming (Optional, Requires User Confirmation)

> This step is only executed when the user explicitly requests board adjustments, or when the user confirms after a specific adjustment is proposed in Step 4's recommendations. If the user is only viewing status, end at Step 4.

Based on Step 4's analysis results or the user's specific instructions, execute the following board operations:

| Operation Type | Description | Modification Target |
|----------------|-------------|---------------------|
| **Adjust Priority** | Change a task's Priority field (P0/P1/P2) | TASK_BOARD task row |
| **Split Task** | Split an oversized task into sub-tasks (T-XXXa, T-XXXb), retaining the original task ID prefix | TASK_BOARD new rows |
| **Add to Backlog** | Append newly discovered requirements or tech debt to the Backlog section | TASK_BOARD Backlog section |
| **Unblock** | Change a BLOCKED task's status to TODO (when the blocking reason has been resolved) | TASK_BOARD Status field |
| **Adjust Dependencies** | Modify Dependencies relationships between tasks | TASK_BOARD Dependencies field |
| **DEFERRED Deferral** | Mark non-urgent tasks as DEFERRED | TASK_BOARD Status field |

**Operation Rules:**
- Before each operation, present a change preview to the user (before -> after); only write after user confirmation
- After modifications are complete, append a record to Handoff History: `[Board Grooming] {operation summary}`
- Deleting existing tasks is prohibited; they can only be marked as DEFERRED
- When splitting tasks, new sub-tasks inherit the original task's Owner and Priority
- **Board Grooming operates on the hot zone only.** Archive files under `archive/` are read-only and must never be modified through orch-status.

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Mid-phase status query during Phase 4

```
Step 2 Statistics:
- DONE: 4 items (T-021a, T-021b, T-021c, T-021d)
- IN_PROGRESS: 1 item (T-021e @Skills Engineer)
- TODO: 4 items (T-011, T-012, T-013, T-014)
- Completion Rate: 44% (4/9)

Step 3 Report Output:
## Sprint Status Report

**Sprint:** Phase 4 - Skill Ecosystem Expansion & Full-Scale Upgrade Rollout
**Report Date:** 2026-03-16
**Completion Rate:** 44% (4/9)

### Progress Overview

| Status | Count | Tasks |
|--------|-------|-------|
| DONE | 4 | T-021a, T-021b, T-021c, T-021d |
| IN_PROGRESS | 1 | T-021e (@Skills Engineer) |
| TODO | 4 | T-011, T-012, T-013, T-014 |

### Progress Bar
[████████░░░░░░░░░░] 44%

### Latest Updates
- T-021d Batch 4 scaffold + community Skill upgrade completed
- T-021e Batch 5 lightweight Orch Skill in progress

### Recommended Next Steps
- T-021e is nearing completion; recommend preparing to dispatch T-011 (api-design)
- T-011~T-014 are all TODO; recommend dispatching in P1 > P2 priority order
```

**Scenario**: User requests priority adjustment and adding a requirement (Step 5)

```
User: T-013 priority should be raised to P0, and add a requirement to Backlog: support exporting PDF reports

Step 5 Change Preview:
1. T-013: Priority P1 -> P0
2. Backlog addition: T-041 "Support exporting PDF reports" Priority P2

After confirmation, write to TASK_BOARD and append to Handoff History:
- 2026-03-24 [Board Grooming] T-013 elevated to P0; added Backlog T-041
```

### Negative Example (Don't)

```
Error: Only output "Project is progressing well, most tasks are complete"
Reason: Lacks specific data; user cannot assess actual progress and risks

Error: Omitted DEFERRED status tasks when tallying
Reason: Causes completion rate calculation to be inaccurate, potentially giving the user a false sense of progress

Error: Recommendations written as "keep going" or "push to finish"
Reason: Action recommendations must be specific and actionable, pointing to explicit next steps and corresponding Skills

Error: Generated the report without reading Handoff History
Reason: Missing latest updates information; report has only numbers without context, requiring the user to ask additional questions

Error: User was only checking status, but board modifications were automatically executed
Reason: Step 5 is an optional step; write operations can only be executed after the user explicitly requests or confirms
```
