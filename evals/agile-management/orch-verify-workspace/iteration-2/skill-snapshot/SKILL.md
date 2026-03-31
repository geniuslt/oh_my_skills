---
name: oms-orch-verify
description: Verify tasks completed by a designated Agent, cross-checking code and documentation changes against the acceptance criteria in the Inbox brief item by item, running automated tests, rendering a verdict (PASS/FAIL/BLOCKED), and synchronizing the TASK_BOARD status. Handles cross-team collaboration feedback raised by Agents and dispatches follow-up work orders. Activated when the user needs to verify tasks, review deliverables, audit Agent output, determine whether a task passes, perform Code Review, or mentions verify, acceptance, audit, check delivery, or review submissions.
globs: ["docs/master/TASK_BOARD.md", ".agents/memory/inbox/*.md", ".agents/memory/logs/*.md"]
---

# Skill: oms-orch-verify (Task Verification)

Verifies tasks completed by a specific Agent, processes cross-team collaboration feedback raised by the Agent, renders a final verdict, and updates the board status pipeline.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Oh My Skills Standard Workflow v1.0
- **Mandatory Requirements**:
  1. Must cross-check item by item against the AC (Acceptance Criteria) in the Inbox brief.
  2. For code modifications, must proactively pull source files for rigorous verification; never blindly trust logs alone.
  3. For Skill-type tasks, if the AC includes `test.ps1`, must actually run the tests and ensure 0 Errors.
  4. Verification verdicts must be evidence-backed; each AC item must include a description of the verification method used.

---

## Advanced Reference Quick Lookup

For detailed checklists and scoring criteria, refer to the `references/` directory.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Verification Checklist & Scoring Criteria | `references/verification-checklist.md` | Step 2: When performing rigorous judgment, to get the complete check items and scoring rules |

---

## Execution Steps

### Step 1: Gather Original Evidence

1. Read the work log file for the corresponding task under `.agents/memory/logs/`.
2. Read the original brief dispatched under `.agents/memory/inbox/`, and extract the AC (Acceptance Criteria).
3. Based on the scope of changes claimed in the log, do a rough check of key directories or files to see if they contain the expected content.

> **Note:** TASK_BOARD uses a tiered hot/cold structure. All verification operations target the hot zone. Archived historical tasks reside under `archive/` but are not needed for current verification.

### Step 2: Rigorous Judgment (LLM-as-a-Judge)

Read `references/verification-checklist.md` for the complete check items and scoring rules, then enforce the following iron rules:

1. **Item-by-item audit**: Extract every AC from the Inbox brief and cross-reference against the work log and actual files.
2. **Proactive evidence gathering**: If an AC mentions source files were modified, must proactively invoke terminal commands to pull and inspect the files directly; never trust the log alone.
3. **Mandatory guideline review (Code Review)**: If the submission includes codebase modifications, **must** read and apply the guidelines in `skills/dev-practices/coding-standards/SKILL.md` for Code Review.
4. **Mandatory test execution**: If it is an executable project and you have the ability to run test scripts, **forcibly execute** them. If the console throws errors, reject immediately.

For each AC, render an item-level verdict (following the scoring criteria in `references/verification-checklist.md`):
- PASS — Satisfied and verified
- FAIL — Not satisfied, files are fabricated, or tests crashed
- PARTIAL — Equivalent to failing grade

> **Iron rule for Skill-type tasks**: Must verify SKILL.md line count < 300, YAML frontmatter is complete, references/ directory exists, and Few-Shot positive and negative examples exist.

### Step 3: Dispatch Cross-Team Collaboration Work Orders (Process Agent Feedback)

In the Agent's work log `Feedback` section, review the requests it raised (see the cross-team collaboration guide in `references/verification-checklist.md`):

- **Downstream blocker**: Create a new TODO task assigned to the downstream role, with dependency set to the current task
- **Needs escalation**: Request a ruling from the user (human) on behalf of the Agent, and record the result in Handoff History
- **Tech debt proposal**: Record the technical debt in the Backlog

### Step 4: Final Verdict & Board Update

Based on the verification scores, determine the task's fate (following the overall verdict rules in `references/verification-checklist.md`):

- **All PASS** -> Status updated to `DONE`, recorded in Completed Tasks
- **Any FAIL** -> Remains `IN_PROGRESS`, append rework record to the Inbox file
- **External blocker (BLOCKED)** -> Status changed to `BLOCKED`, annotate the blocking point

### Step 5: Print Verification Report

Output a structured verification report (following the report template in `references/verification-checklist.md`):

```markdown
## Verification Result: {Task_ID} {Task_Name}
**Status:** PASS / FAIL / BLOCKED

### AC Audit Matrix
| # | Item | Result | Verification Method | Comments |
|---|------|--------|---------------------|----------|
| 1 | {AC 1} | PASS | {Actual verification method} | {Assessment} |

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
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Verify a backend API development task T-102

```
Step 1:
- Read log: .agents/memory/logs/T-102_backend_20260313.md
- Read Inbox: .agents/memory/inbox/backend_T-102.md
- AC extracted: 5 acceptance criteria

Step 2 Item-by-Item Audit:
| # | AC | Result | Verification Method |
|---|-----|--------|---------------------|
| 1 | POST /api/v1/auth/login returns JWT | PASS | Directly read src/auth/login.controller.ts to confirm route and response body |
| 2 | Wrong password returns 401 | PASS | Read auth.service.ts to confirm exception handling logic |
| 3 | JWT validity 24h | PASS | Read jwt.config.ts to confirm expiresIn: '24h' |
| 4 | 3 unit tests | PASS | Ran npm test -- --grep auth, confirmed 3/3 passing |
| 5 | coding-standards compliance | PASS | No any types, naming conventions met, comments complete |

Overall verdict: PASS — Status -> DONE
```

### Negative Example (Don't)

```
Error: Only read the log saying "all AC passed" and rendered PASS without actually inspecting files
Reason: Violates the "proactive evidence gathering" principle; Agent logs may have omissions or inaccuracies

Error: Found 1 FAIL but gave PASS because "everything else passed"
Reason: Any AC marked FAIL must result in an overall FAIL verdict; subjective leniency is strictly prohibited

Error: Verification report only says "passed" in two words, no item-by-item audit table
Reason: Lacks a structured evidence chain, making it impossible to trace the verification process
```
