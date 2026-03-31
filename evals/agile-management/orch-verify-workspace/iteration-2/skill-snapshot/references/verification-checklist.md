# Verification Checklist & Scoring Criteria

This file is reference material for the `oms-orch-verify` Skill, loaded during Step 2 (Rigorous Judgment).

---

## Universal Verification Check Items

Regardless of task type, the following check items **must all be executed**:

### 1. Closing Completeness Check (Closing 5-Step Sequence)

| Check Item | Verification Method | Handling on Failure |
|------------|---------------------|---------------------|
| TASK_BOARD status update | Read `docs/master/TASK_BOARD.md`, confirm task Status = `DONE` | Mark FAIL, require completion |
| Inbox status closure | Read `.agents/memory/inbox/{role}_{task}.md`, confirm `oms:status: DONE` | Mark FAIL, require completion |
| Execution log exists | Check whether `.agents/memory/logs/{task}_{role}_{date}.md` exists and is non-empty | Mark FAIL, require completion |
| Git commit record | Run `git log --oneline -5` to check for a corresponding commit | Mark PARTIAL, not mandatory |
| Conventional Commits | Check whether the commit message follows `<type>(<scope>): <subject>` format | Mark PARTIAL, remind about guidelines |

### 2. Code Quality Check (Code-Type Tasks)

| Check Item | Verification Method | Severity |
|------------|---------------------|----------|
| Type safety | Check for use of `any`, dynamic, or other type-bypassing practices | High — direct FAIL |
| Hardcoded credentials | Search code for hardcoded API keys, passwords, etc. | High — direct FAIL |
| Leftover placeholders | Search for uncleaned `TODO`, `FIXME`, `HACK` placeholders | Medium — PARTIAL |
| Naming conventions | Check whether variable/function names are clear and readable, no single-letter abbreviations | Medium — PARTIAL |
| Test coverage | Confirm test files exist and cover the paths required in the AC | High — direct FAIL |
| Build passes | Run the build command to confirm compilation has no errors | High — direct FAIL |

### 3. Skill-Type Task Special Checks

| Check Item | Verification Method | Severity |
|------------|---------------------|----------|
| SKILL.md line count | `wc -l` to confirm < 300 lines | High — direct FAIL |
| YAML frontmatter | Confirm it includes name, description, globs | High — direct FAIL |
| Description trigger words | Check whether the description covers sufficient trigger keywords and scenarios | Medium — PARTIAL |
| references/ directory | Confirm the directory exists and contains substantive reference files | High — direct FAIL |
| Few-Shot examples | Confirm both positive and negative examples (>= 1 each) are present | High — direct FAIL |
| Progressive Disclosure | Confirm detailed content has been split into references/, with a reference table in SKILL.md | Medium — PARTIAL |

---

## Verification Scoring Criteria

### Individual AC Verdict Rules

| Verdict | Symbol | Condition | Follow-Up |
|---------|--------|-----------|-----------|
| PASS | PASS | Condition satisfied, verified through actual file/code/test inspection | No action needed |
| FAIL | FAIL | Not satisfied, files fabricated, or tests failed | Must reject for rework |
| PARTIAL | PARTIAL | Partially satisfied, has flaws but not fatal | Decide whether to reject based on overall situation |

### Overall Task Verdict Rules

| Scenario | Overall Verdict | Action |
|----------|-----------------|--------|
| All AC are PASS | **PASS** | Status -> `DONE`, record in Completed Tasks |
| Any AC is FAIL | **FAIL** | Keep `IN_PROGRESS`, create rework record |
| No FAIL but has PARTIAL | **CONDITIONAL PASS** | May pass at discretion, but record improvement items in Backlog |
| External blocker prevents completion | **BLOCKED** | Status -> `BLOCKED`, annotate blocking reason |

### Rework Record Template

When a task is verdict FAIL, append to the end of the original Inbox file:

```markdown
---

## Rework Record — {date}

**Verification Result:** FAIL
**Reviewer:** Orchestrator

### Failed Items
| AC Item | Verdict | Issue Description |
|---------|---------|-------------------|
| {AC 1} | FAIL | {Specific issue} |
| {AC 2} | PARTIAL | {Specific issue} |

### Rework Requirements
1. {Specific content that needs to be fixed}
2. {Specific content that needs to be supplemented}

### Rework Deadline
{Suggested completion time}
```

---

## Verification Report Template

```markdown
## Verification Result: {Task_ID} {Task_Name}
**Status:** PASS / FAIL / BLOCKED
**Review Time:** {date}

### AC Audit Matrix
| # | Item | Result | Verification Method | Comments |
|---|------|--------|---------------------|----------|
| 1 | {AC 1} | PASS | {What verification was actually performed} | {One-line assessment} |
| 2 | {AC 2} | FAIL | {What verification was actually performed} | {One-line issue description} |

### Closing 5-Step Check
| Item | Status |
|------|--------|
| TASK_BOARD updated | PASS/FAIL |
| Inbox status closed | PASS/FAIL |
| Execution log | PASS/FAIL |
| Git commit | PASS/FAIL |
| Conventional Commits | PASS/FAIL |

### Next Step Recommendations
- {e.g., T-048 verified, T-049 prerequisite unblocked, can immediately initiate oms-orch-dispatch}
- {Or: T-048 rejected for rework, resubmit for verification after fixes}
```

---

## Cross-Team Collaboration Work Order Processing Guide

In the Agent's work log Feedback section, the following types of collaboration needs are commonly found:

### 1. Downstream Blocker Type

**Identification Signal**: Agent mentions "need XX role's cooperation", "waiting for XX interface", "missing XX data"

**Handling Process**:
1. Create a new TODO task in TASK_BOARD, assigned to the corresponding role
2. Set Dependencies to the current verified task's ID
3. Record the handoff in Handoff History

### 2. Tech Debt Type

**Identification Signal**: Agent mentions "found XX issue but it's outside the scope of this task", "suggest refactoring XX in the future"

**Handling Process**:
1. Record in the Backlog section of TASK_BOARD
2. Annotate the discovery source (which task's Agent discovered it)
3. Assess priority; low priority items marked as P3

### 3. Decision Escalation Type

**Identification Signal**: Agent mentions "two approaches each have pros and cons", "need product decision", "unsure whether to XX"

**Handling Process**:
1. Present the decision options and their respective pros and cons to the user (human coordinator)
2. Wait for the human's ruling, and record the result in Handoff History
3. Synchronize the decision conclusion to the relevant Agent's Inbox
