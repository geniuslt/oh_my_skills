# Sprint Switch Checklist

This file is reference material for the `oms-orch-sprint-start` Skill, loaded during Step 5 (Final Check).

---

## Pre-Switch Checklist

Before declaring the Sprint switch complete, the Orchestrator must verify each item on the following checklist. If any item fails, **it must be corrected before proceeding**.

### 1. Archive Completeness Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Archive title format | Confirm the old Sprint title has strikethrough + `DONE — {date}` | Add the formatting |
| Archive summary complete | Confirm it includes completed count, blocked count, archive date | Add missing fields |
| Completed content list | Confirm there are 3-6 key output summaries | Add the output list |
| Completed Tasks table | Confirm DONE tasks have been moved to the bottom archive table | Move the missed task rows |

### 1b. Archive Migration Completeness Check

> Only applies when Step 2.5 (Archive Phase to Cold Storage) was executed.

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Archive file exists | Confirm `archive/phase_{N}.md` has been created for each archived Phase | Create the missing archive file |
| INDEX.md updated | Confirm `archive/INDEX.md` contains a new row for the archived Phase | Append the missing index row |
| Phase section removed from TASK_BOARD | Confirm the archived Phase's section has been deleted from TASK_BOARD | Remove the leftover section |
| Zero-loss verification passed | Confirm task ID count and Handoff date paragraph count match between archive and removed content | Re-run Step 2.5.4, fix discrepancies |

### 2. Carryover Completeness Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| No tasks omitted | Compare non-DONE tasks in the old Sprint against the new Sprint task list | Add the missed carryover tasks |
| Status preserved | Confirm carried-over tasks retain their original Status in the new Sprint | Correct the erroneous statuses |
| DEFERRED disposition | Confirm DEFERRED task handling has been approved by the user | Ask the user for confirmation |
| BLOCKED blocker update | Confirm BLOCKED task blocker descriptions have been updated | Update the blocker descriptions |

### 3. New Sprint Structure Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Sprint title format | Confirm format is `Phase {N} - {Theme} IN PROGRESS` | Correct the format |
| Goal statement | Confirm there is a clear 1-2 sentence goal description | Add the goal |
| Strategy statement | Confirm there is an execution strategy overview | Add the strategy |
| Start date | Confirm the date is correct | Correct the date |
| Task list header | Confirm it includes ID/Task/Owner/Status/Priority/Dependencies/AC | Add missing columns |

### 4. Handoff History Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Sprint switch log | Confirm the Sprint switch event has been recorded | Add the switch log |
| Backlog promotion record | Confirm tasks promoted from Backlog have been recorded (if any) | Add the promotion record |
| Carryover record | Confirm carried-over tasks have been recorded (if any) | Add the carryover record |
| DEFERRED disposition record | Confirm the final disposition of DEFERRED tasks has been recorded | Add the disposition record |

### 5. Consistency Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Task ID uniqueness | Confirm no duplicate IDs in the new Sprint | Deduplicate or renumber |
| Dependencies validity | Confirm all referenced task IDs in Dependencies exist | Correct invalid references |
| Owner validity | Confirm all Owners have corresponding Profiles in `.agents/profiles/` | Create missing Profiles or correct Owner |

---

## Common Issue Handling

### Q: What if the Sprint has IN_PROGRESS tasks?

**A:** This does not block the Sprint switch, but you must:
1. **Highlight** these tasks in the switch report
2. Record the carryover reason in Handoff History
3. Keep the `IN_PROGRESS` status in the new Sprint
4. Recommend the user prioritize these tasks

### Q: What if the Sprint has BLOCKED tasks with unresolved blockers?

**A:** User decision is needed:
1. **Continue carryover** — Keep BLOCKED status, wait for external conditions to clear
2. **Downgrade to DEFERRED** — Defer execution, move to low priority
3. **Move to Backlog** — Shelve temporarily, re-evaluate in the future

### Q: What if the user wants to skip archiving and go straight to a new Sprint?

**A:** **Skipping archiving is not allowed**. Archiving is a critical step for knowledge retention:
1. Explain the value of archiving (historical traceability, experience review, knowledge transfer)
2. The archive content can be simplified (at minimum keep the summary and completed list)
3. But it must never be skipped entirely

### Q: What if the Backlog is empty with no new tasks to promote?

**A:** This is a normal situation:
1. The new Sprint will only contain carried-over incomplete tasks
2. In the switch report, recommend the user conduct requirements planning (`oms-discovery-conceive`)
3. New tasks can be added at any time during the Sprint via `oms-orch-dispatch`
