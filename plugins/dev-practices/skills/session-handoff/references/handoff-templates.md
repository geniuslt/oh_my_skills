# Status Log Template Library

This file is a reference for the `oms-session-handoff` Skill, providing different types of handoff document templates for various scenarios.

---

## 1. Mid-Feature Development Handoff Template

Applicable when feature development is halfway through and needs to be paused for handoff.

```markdown
# Context Handoff Document -- {YYYY-MM-DD HH:mm}

## Project Basic Information
- **Repository:** {remote URL}
- **Current Branch:** feature/{task-id}-{description}
- **Tech Stack:** {main tech stack}

## Git Status
**Recent Commits:**
{git log --oneline -5}

**Uncommitted Changes:**
{git status --short}

**Stash Status:**
{git stash list, if any}

## Current Task Context
- **Task ID:** {task-id}
- **Task Objective:** {one-sentence description}
- **Completion Progress:** {completed N/M steps}

## Work Completed in This Session
1. {specific files and features completed}
2. {key decisions and reasons}

## In Progress / Incomplete
1. **{file-path:line-number}** — {what is being done, how far along}
2. **{file-path}** — {parts not yet started}

## Current Blockers (if any)
- **Problem:** {specific error message or logical difficulty}
- **Already Tried:** {solutions already attempted}
- **Suspected Direction:** {possible next steps for resolution}

## Key File List
| File | Status | Description |
|------|--------|-------------|
| `{path}` | Completed | {brief description} |
| `{path}` | In Progress | {brief description of current progress} |
| `{path}` | Not Started | {brief description of expected content} |

## Recommended Next Actions
1. {highest priority — with specific command or operation}
2. {second priority}
3. {third priority}

## Environment Configuration Notes
- {required environment variables}
- {required local services}
- {required permissions or keys}
```

---

## 2. Bug Debugging Handoff Template

Applicable when bug investigation is in progress and needs to be handed off to the next Agent to continue debugging.

```markdown
# Bug Debugging Handoff Document -- {YYYY-MM-DD HH:mm}

## Bug Basic Information
- **Issue:** {issue number or description}
- **Severity Level:** {P0/P1/P2}
- **Impact Scope:** {affected features/users}

## Reproduction Steps
1. {precise reproduction steps}
2. {including specific input data}
3. {expected behavior vs actual behavior}

## Error Information
```
{complete error stack trace or logs}
```

## Investigated Directions
| Direction | Conclusion | Evidence |
|-----------|------------|----------|
| {direction 1} | Ruled out | {reason and evidence for ruling out} |
| {direction 2} | Suspected root cause | {supporting evidence} |
| {direction 3} | Not investigated | {reason} |

## Current Hypothesis
- **Suspected Root Cause:** {most likely cause}
- **Suspected File:** `{file-path:line-number}`
- **Reasoning:** {why this is suspected}

## Fix Attempts So Far
1. **Approach A:** {description} — Result: {failed/partially succeeded/introduced new issues}
2. **Approach B:** {description} — Result: {failed/partially succeeded}

## Recommended Next Steps
1. {direction to continue investigating}
2. {fix approaches to try}
3. {information to confirm or permissions needed}
```

---

## 3. Sprint Handoff Template

Applicable at the end of a Sprint or during role handoff, when a complete project state transfer is needed.

```markdown
# Sprint Handoff Document -- {YYYY-MM-DD HH:mm}

## Project Overview
- **Project:** {project name}
- **Sprint:** {sprint number or name}
- **Time Span:** {start date} ~ {end date}

## Sprint Completion Status
| Task ID | Name | Status | Notes |
|---------|------|--------|-------|
| {id} | {name} | DONE | {deliverable description} |
| {id} | {name} | IN_PROGRESS | {current progress and blockers} |
| {id} | {name} | TODO | {reason not started} |

## Delivered Features
1. {feature 1}: {brief description + key file paths}
2. {feature 2}: {brief description + key file paths}

## Incomplete Items and Risks
1. **{task}** — Progress: {percentage}, Blocker: {reason}
2. **{task}** — Progress: {percentage}, Risk: {potential risk}

## Technical Debt
1. {technical debt description} — Priority: {High/Medium/Low}
2. {technical debt description} — Priority: {High/Medium/Low}

## Architecture Decision Records
| Decision | Reason | Impact |
|----------|--------|--------|
| {decision 1} | {reason} | {impact on subsequent development} |
| {decision 2} | {reason} | {impact on subsequent development} |

## Recommendations for Next Sprint
1. {highest priority task}
2. {second priority task}
3. {risks to watch}
```

---

## 4. Recovery Flow Example

After a new session receives the handoff document, follow these steps to restore context:

### Standard Recovery Flow

```
1. Read the handoff document
   → Open .agents/memory/handoff/{latest file}

2. Verify environment state
   → git branch --show-current  (confirm branch matches)
   → git status --short          (confirm file status)
   → git log --oneline -3        (confirm commit history)

3. Cross-check
   → Check if "Uncommitted Changes" in the handoff document matches current git status
   → If inconsistent, ask the user if someone performed additional operations in between

4. Restore context
   → Read the key files mentioned in the handoff document
   → Review TASK_BOARD to confirm task status
   → Review recent execution logs

5. Confirm and begin
   → Confirm with the user that the current state understanding is correct
   → Execute item 1 from "Recommended Next Actions" in the handoff document
```

### Quick Recovery (Startup Prompt Method)

```
1. User pastes the startup prompt into a new session
2. Agent reads the key information from the prompt
3. Reads the full handoff document for details
4. Directly executes the "Execute Immediately" instruction
```
