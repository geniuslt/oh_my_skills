# Recommendation Generation Rules & Risk Identification

This file is reference material for the `oms-orch-status` Skill, loaded during Step 4 (Generate Action Recommendations).

---

## 1. Action Recommendation Generation Rules

Recommendations must be **data-driven**; each recommendation needs to reference specific task IDs and recommended Skills/operations.

### Rule Priority Matrix

Execute rule matching from highest to lowest priority, and output the top 2-4 most relevant recommendations:

| Priority | Trigger Condition | Recommendation Template | Associated Skill |
|----------|-------------------|-------------------------|------------------|
| P0 | Has BLOCKED tasks | "{Task_ID} is blocked ({blocker}), recommend prioritizing unblocking" | Requires manual intervention |
| P0 | P0 task still TODO | "P0 task {Task_ID} has not started, recommend immediate dispatch" | `oms-orch-dispatch` |
| P1 | Has IN_PROGRESS > 2 days | "{Task_ID} has been executing for over 2 days, recommend checking progress or splitting" | `oms-orch-verify` |
| P1 | Completion rate > 80% | "Sprint completion rate is {X}%, recommend starting to plan the next Sprint" | `oms-orch-sprint-start` |
| P2 | Completion rate 100% | "Current Sprint fully complete! Recommend executing Sprint transition immediately" | `oms-orch-sprint-start` |
| P2 | Has TODO tasks with completed prerequisites | "{Task_ID} prerequisites are ready, can be dispatched for execution" | `oms-orch-dispatch` |
| P2 | Backlog has high-priority tasks | "Backlog has {N} P1 tasks available for promotion" | `oms-orch-sprint-start` |
| P3 | All tasks progressing normally | "Current progress is smooth, no intervention needed" | — |

### Recommendation Writing Guidelines

1. **Must be specific** — Point to explicit task IDs; do not write generalities
2. **Must be actionable** — Each recommendation includes a next step action (dispatch/check/transition, etc.)
3. **Must reference a Skill** — Tell the user which Skill can be used to execute the recommendation
4. **Control the quantity** — 2-4 items is ideal; too many will dilute attention

---

## 2. Risk Identification Rules

### Risk Level Definitions

| Level | Label | Definition | Response Required |
|-------|-------|------------|-------------------|
| Critical | `[CRITICAL]` | Blocks the critical path, impacts Sprint goals | Handle immediately |
| High | `[HIGH]` | May affect delivery timeline or quality | Handle after this report |
| Medium | `[MEDIUM]` | Needs attention but not urgent | Handle at next check |
| Low | `[LOW]` | Potential risk, no actual impact yet | Continue monitoring |

### Automated Risk Detection Rules

| Rule # | Detection Condition | Risk Level | Risk Description |
|--------|---------------------|------------|------------------|
| R-001 | P0 task Status = BLOCKED | Critical | Critical task is blocked |
| R-002 | P0 task Status = TODO and Sprint is past halfway | High | High-priority task not started |
| R-003 | IN_PROGRESS task duration > 3 days | High | Task may be stuck or scope too large |
| R-004 | Same Owner has > 2 IN_PROGRESS tasks | Medium | Too many parallel tasks, may affect efficiency |
| R-005 | BLOCKED task count > 25% of total tasks | High | Widespread blocking |
| R-006 | Completion rate < 30% and Sprint is past halfway | High | Sprint may not finish on schedule |
| R-007 | Dependencies chain length > 3 levels | Medium | Serial dependency risk |
| R-008 | Backlog backlog > 10 items | Low | Excessive backlog needs periodic cleanup |

### Risk Report Format

```markdown
### Risks & Blockers

- **[CRITICAL]** T-XXX: P0 task blocked by {blocker} -> Recommendation: Prioritize coordinating to unblock
- **[HIGH]** T-YYY: Has been IN_PROGRESS for 3 days without completion -> Recommendation: Use `oms-orch-verify` to check progress
- **[MEDIUM]** @Frontend has 3 simultaneous IN_PROGRESS tasks -> Recommendation: Consider reassignment
```

If no risks:
```markdown
### Risks & Blockers

No blocker risks at this time; project progress is normal.
```

---

## 3. Sprint Halfway Point Assessment

### Calculation Method

Since TASK_BOARD does not record the Sprint's expected end date, use the following heuristic rules to determine whether the Sprint is "past halfway":

1. **If there is a start date** — `(today - start date) > 7 days` is considered past halfway (default Sprint is 2 weeks)
2. **If there is no start date** — Assess based on completion rate:
   - Completion rate < 30% and tasks are already IN_PROGRESS -> Sprint is in progress
   - Completion rate > 50% -> Sprint is in the second half

---

## 4. Historical Trend Analysis (Optional)

If Handoff History contains multiple status report records, trend analysis can be performed:

### Trend Metrics

| Metric | Calculation Method | Interpretation |
|--------|-------------------|----------------|
| Completion velocity | This week's DONE count / last week's DONE count | > 1 accelerating, < 1 decelerating |
| Blocker trend | Current BLOCKED count - previous BLOCKED count | Positive value = blocking increasing |
| New task rate | This week's new task count / Sprint initial task count | > 20% = scope creep risk |

### Trend Report Format (Optional Addition)

```markdown
### Trend Analysis

| Metric | Previous | Current | Trend |
|--------|----------|---------|-------|
| Completion Rate | {X}% | {Y}% | {+/-} |
| BLOCKED | {A} | {B} | {+/-} |
| Active Tasks | {C} | {D} | {+/-} |
```
