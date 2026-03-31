# Archive Template & Carryover Rules

This file is reference material for the `oms-orch-sprint-start` Skill, loaded during Step 2 (Archive Completed Tasks) and Step 3 (Carry Over Incomplete Tasks).

---

## 1. Sprint Archive Template

Rewrite the completed Sprint block into the following format:

```markdown
## ~~Phase {N} - {Sprint Theme}~~ DONE — {archive date}

> **Archive Summary:** Completed {completed count}/{active total} tasks | {blocked count} blocked | {DEFERRED count} DEFERRED carried over to Phase {N+1} | Archived {archive date}
> **Carry-over Tasks:** {List carried-over task IDs and statuses} (if none, write "None")

### Completed Content
- {Key output 1 — summarize in one sentence}
- {Key output 2}
- {Key output 3}
...(keep to 3-6 items)

### Key Decisions (If Any)
| Date | Decision | Reason |
|------|----------|--------|
| {date} | {Decision content} | {Decision reason} |
```

### Archive Summary Field Descriptions

| Field | Calculation Method | Example |
|-------|-------------------|---------|
| Completed count | Total tasks with Status = DONE in the current Sprint | 9 |
| Active total | Total tasks in the current Sprint excluding DEFERRED | 9 |
| Blocked count | Total tasks with Status = BLOCKED in the current Sprint | 0 |
| DEFERRED count | Total tasks with Status = DEFERRED in the current Sprint | 4 |
| Archive date | The date the archive is performed | 2026-03-13 |

### Completed Content Writing Rules

1. **Focus on outputs, not process** — Write "what was accomplished" rather than "what steps were taken"
2. **Group by theme** — Merge related tasks into one item (e.g., 3 Skill upgrades merged into one item)
3. **Control item count** — 3-6 items is ideal; too many means the granularity is too fine
4. **Include key data** — If there are specific numbers (pass rates, file counts, etc.), they should be included

---

## 2. Completed Tasks Table Template

Move DONE-status task rows to the `## Completed Tasks` table at the bottom:

```markdown
## Completed Tasks

| ID | Task | Owner | Completed | Notes |
|----|------|-------|-----------|-------|
| {ID} | {Task name} | {Owner} | {Completion date} | {Brief notes} |
```

### Table Field Descriptions

| Field | Source | Notes |
|-------|--------|-------|
| ID | ID from Sprint task list | Keep original ID unchanged |
| Task | Task from Sprint task list | May be slightly abbreviated |
| Owner | Owner from Sprint task list | Keep original Owner |
| Completed | Actual task completion date | Look up in Handoff History |
| Notes | Summarize key results | One sentence summarizing output (e.g., "3 references/ + Eval 100%") |

---

## 3. Task Carryover Rules

### Carryover Status Matrix

| Original Status | Carryover Behavior | Status in New Sprint | User Confirmation Required |
|-----------------|--------------------|-----------------------|---------------------------|
| `TODO` | **Auto carryover** | `TODO` | No |
| `IN_PROGRESS` | **Auto carryover** + warning | `IN_PROGRESS` | No, but must be flagged in the report |
| `BLOCKED` | **Auto carryover** + annotate blocker | `BLOCKED` | Yes — need to confirm whether the blocker still exists |
| `DEFERRED` | **Requires user confirmation** | `TODO` or remains `DEFERRED` | Yes — need to confirm whether the deferral reason has been resolved |
| `DONE` | **Archived, not carried over** | — | No |

### Carryover Notes

1. **IN_PROGRESS tasks**: Record the "carryover reason" in Handoff History during carryover to avoid information gaps
2. **BLOCKED tasks**: Must retain and update the blocker description during carryover; check whether the blocking condition has changed
3. **DEFERRED tasks**:
   - If the deferral reason has been resolved -> Restore to `TODO`
   - If the deferral reason persists -> Keep as `DEFERRED` or move to Backlog
   - If no longer needed -> Remove and record in Handoff History

### Carryover Log Template

Record carryover details in Handoff History:

```markdown
### {today's date}
- **[Sprint Switch]** Phase {N} completed ({completed count}/{active count} active tasks completed), archived and sealed. Phase {N+1} "{Theme}" launched!
- **[Carryover]** {M} tasks carried over to Phase {N+1}: {T-XXX (STATUS), T-YYY (STATUS)}
- **[Backlog -> Sprint]** {Description of tasks promoted from Backlog}
- **[DEFERRED Disposition]** {T-ZZZ deferral reason resolved, restored to TODO / T-WWW moved to Backlog}
```

---

## 4. New Sprint Block Template

```markdown
## Current Sprint: Phase {N+1} - {Sprint Theme} IN PROGRESS

> **Goal:** {1-2 sentences describing this phase's objective}
> **Strategy:** {Execution strategy overview}
> **Start Date:** {today's date}

### Key Decisions

| Date | Decision | Reason |
|------|----------|--------|
| {today's date} | {Initial decision} | {Reason} |

---

### Sprint {N+1} Task List

| ID | Task | Owner | Status | Priority | Dependencies | AC |
|----|------|-------|--------|----------|--------------|-----|
| {carried-over task} | ... | ... | {keep original status} | ... | ... | ... |
| {new task} | ... | ... | TODO | ... | ... | ... |
```

### Sprint Naming Rules

- Format: `Phase {incrementing number} - {theme keywords}`
- The theme should reflect this phase's core objective (e.g., "Quality Hardening & Ecosystem Expansion", "Standardization & Efficiency")
- Avoid overly generic themes (e.g., "Continue Development", "Phase Two")

---

## 5. Archive Migration — File Creation Template

> Aligns with `[ArchiveFileTemplate]` in `system_interfaces.md` § 11.4.

Create `docs/master/archive/phase_{N}.md` with this structure:

```markdown
# Phase {N} Archive — {Phase Topic}

> **Status:** ARCHIVED
> **Time Range:** {start date} ~ {end date}
> **Completed Tasks:** {X}/{Y}
> **Archive Date:** {date of archive execution}

---

## Sprint Goals & Strategy

> **Goal:** {original Sprint goal}
> **Strategy:** {original Sprint strategy}

---

## Key Decisions

| Date | Decision | Reason |
|------|----------|--------|

---

## Task List

| ID | Task | Owner | Completed | Notes |
|----|------|-------|-----------|-------|

---

## Handoff History

### {date}
- {Handoff records from this Phase's time range}
```

### Content Population Rules

1. **Task List**: Include all tasks (DONE + carried-over) that belonged to this Phase
2. **Key Decisions**: Copy from the Phase section; write "(none)" if empty
3. **Handoff History**: Include only date paragraphs within this Phase's time range
4. **Self-contained**: The file must be independently readable without TASK_BOARD context

---

## 6. Archive Migration — INDEX.md Update Template

> Aligns with `[ArchiveIndexTemplate]` in `system_interfaces.md` § 11.5.

If `docs/master/archive/INDEX.md` does not exist, create it:

```markdown
# Archive Index — Task Board Archive

> Each archived Phase occupies one row. Click the link for details.

| Phase | Topic | Time Range | Tasks Completed | Link |
|-------|-------|------------|-----------------|------|
```

Append one row per archived Phase:

```
| Phase {N} | {topic} | {start} ~ {end} | {done}/{total} | [phase_{N}.md](phase_{N}.md) |
```

---

## 7. Archive Migration — TASK_BOARD Slimming Rules

> Aligns with `[HotZoneTaskBoardTemplate]` in `system_interfaces.md` § 11.6.

After archiving, the TASK_BOARD hot zone must only contain:

1. **Archive Summary block** — One-line blockquote linking to `archive/INDEX.md`
2. **Current Sprint** — Active Sprint section with task table
3. **Backlog** — Future tasks not yet scheduled
4. **Handoff History** — Only entries from the current Sprint onward

### Deletion Checklist

| Item to Remove | Scope |
|----------------|-------|
| Archived Phase section | Title + summary + decisions + task rows |
| Completed Tasks rows | Only rows belonging to the archived Phase |
| Handoff History paragraphs | Date paragraphs within the archived Phase's time range |

### Archive Summary Update

After each archive migration, update the summary block:

```markdown
## Archive Summary

> Phase 1~{N} archived ({X} tasks total), see [Archive Index](archive/INDEX.md).
```

---

## 8. Zero-Loss Verification & Handoff History Split

> Aligns with `[ArchivePhase]` Step 2.5.4 and `[HandoffHistorySplit]` in § 11.2.

### Zero-Loss Verification Steps

1. **Task ID check**: Collect all task IDs written to `phase_{N}.md` → compare with task IDs removed from TASK_BOARD → sets must be equal
2. **Handoff date paragraph check**: Count `### YYYY-MM-DD` paragraphs in archive file → must equal count removed from TASK_BOARD
3. **Index row check**: Confirm `INDEX.md` has a new row for `Phase {N}`
4. If any check fails → halt, report discrepancy, do not proceed to Step 3

### Handoff History Ownership Rules

> Aligns with `[HandoffHistorySplit]` in `system_interfaces.md` § 11.2.

| Scenario | Ownership | Action |
|----------|-----------|--------|
| Date paragraph falls within Phase N's time range | Phase N | Move to `phase_{N}.md`, remove from TASK_BOARD |
| Date paragraph falls after current Sprint start | Current Sprint | Keep in TASK_BOARD hot zone |
| Date paragraph spans Phase boundary (e.g., Sprint switch record) | Both Phases | Copy to both archive files, remove from TASK_BOARD |
