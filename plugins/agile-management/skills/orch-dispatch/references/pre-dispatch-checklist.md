# Pre-Dispatch Checklist & Boundary Checks

This file is reference material for the `oms-orch-dispatch` Skill, loaded during Step 4 (Pre-Dispatch Final Defense Check).

---

## Pre-Dispatch Checklist (Full Version)

Before formally waking up a sub-Agent, the Orchestrator must verify each item on the following checklist. If any item fails, **dispatch is prohibited**.

### 1. Topology Integrity Check

| Check Item | Action | Handling on Failure |
|------------|--------|---------------------|
| Prerequisite task status | Read TASK_BOARD, confirm all Dependencies have Status = `DONE` | Abort dispatch, list the blocking prerequisite tasks |
| Circular dependency detection | Check whether the new task's dependency chain contains cycles | Abort dispatch, notify the human coordinator to re-plan dependencies |
| Role Profile existence | Check whether `.agents/profiles/{role}.md` exists | Abort dispatch, prompt to create using `oms-add-role` |
| Parallel conflict detection | Check whether the same role already has a task with `IN_PROGRESS` status | Warn of potential context contention, suggest waiting for the previous task to complete |

### 2. Inbox Brief Completeness Check

| Section | Must Include | Common Omissions |
|---------|-------------|------------------|
| Status marker | `oms:status: IN_PROGRESS` in YAML frontmatter | Forgetting to add frontmatter |
| Task objective | 2-4 sentences of clear description | Too vague, e.g., "complete the feature" |
| Existing code | List relevant file paths and current state | Completely omitted, causing Agent to develop blindly |
| Interface contracts | HTTP method + path + request/response structure | Only writing "integrate with backend API" without specific format |
| Files to modify | File paths + expected content description | Only listing filenames without content guidance |
| Test requirements | Specific test quantities and coverage scope | "Write tests" in passing |
| Guidelines to follow | List relevant Skill paths | Forgetting to point to tech-stack-related Skills |
| Acceptance criteria | Quantifiable, testable conditions | Vague "works correctly" |
| Notes | Permission boundaries and constraints | Forgetting to specify directories that must not be modified |

### 3. AC Quality Check

Acceptance criteria must satisfy the **SMART** principle:

| Principle | Description | Bad Example | Good Example |
|-----------|-------------|-------------|--------------|
| **S**pecific | Clearly state what needs to be verified | "Code is done" | "Login API returns JWT Token" |
| **M**easurable | Has numeric or clear pass/fail criteria | "Performance is fine" | "List API response time < 200ms" |
| **A**chievable | Can be completed within current tech stack and time constraints | "Support millions of concurrent users" | "Support 100 concurrent users" |
| **R**elevant | Directly related to the task objective | "UI looks nice" (for a backend task) | "API response format conforms to contract" |
| **T**estable | Has a clear verification method | "Code quality is good" | "Lint 0 Error + tests pass" |

### 4. Skill-Type Task Special Checks

When the task involves Skill development within the Oh My Skills repository itself, additionally check:

- [ ] AC includes "SKILL.md < 300 lines"
- [ ] AC includes "Create references/ directory" (if applicable)
- [ ] AC includes "Few-Shot positive and negative examples"
- [ ] AC includes "Git commits follow Conventional Commits"
- [ ] Guidelines to follow lists `~/.claude/skills/skill-creator/SKILL.md`

---

## Context Gathering Guide

Before dispatch, the Orchestrator needs to gather relevant context based on task nature and inject it into the Inbox brief:

### Code Development Tasks

```
Gathering Checklist:
1. docs/specs/api_specs.md — Interface contracts (if available)
2. docs/2_architecture/ — Architecture design documents
3. Prerequisite task execution logs — .agents/memory/logs/{prev_task}*.md
4. Related source code files — Sample-read key modules
```

### Skill-Type Tasks

```
Gathering Checklist:
1. Current SKILL.md — Read existing content in full
2. Benchmark Skills — Read already-upgraded Skills of the same type for patterns
3. ~/.claude/skills/skill-creator/SKILL.md — Skill-Creator workflow
```

### Documentation/Planning Tasks

```
Gathering Checklist:
1. docs/0_discovery/ — Early-stage vision documents
2. docs/1_prd/ — Product requirements documents
3. Related industry research materials
```

---

## Sub-Agent Wake-Up Prompt Template

```
You are [{role_name}], belonging to the [{project_name}] project.

## Your Identity
Please read your role Profile in full: `.agents/profiles/{role_name}.md`

## Your Task
Please read your Inbox work order in full: `.agents/memory/inbox/{role_name}_{task_ID}.md`

## Execution Requirements
1. First read `skills/dev-practices/git-workflow/SKILL.md` to understand Git commit guidelines
2. {Task-specific execution guidance}

## Mandatory Closing 5-Step Sequence
After completing all work, you must execute the following in order:
A. Modify `docs/master/TASK_BOARD.md`, changing {Task_ID}'s Status from `IN_PROGRESS` to `DONE`
B. Modify the `oms:status` at the top of the Inbox work order from `IN_PROGRESS` to `DONE`
C. Write the execution log to `.agents/memory/logs/{Task_ID}_{role_name}_{YYYYMMDD}.md`
D. Strictly follow Conventional Commits format for Git code and documentation commits
E. Print the task completion report

## Permission Boundaries
- {Allow/prohibit list for this role}
```
