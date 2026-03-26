---
name: oms-session-handoff
description: Activated when a long-cycle development task is paused, or when the current conversation hits a context length bottleneck and needs to switch to a new window. Generates a status log for perfect memory restoration on next startup. Handles context compression, state snapshots, handoff document generation, and recovery flow guidance. Activated when the user needs to hand off a session, save context, pause development, switch to a new conversation, restore memory, resume previous progress, or mentions handoff, handover, context, state saving, continue from last time, restore progress, or switch window.
globs: [".agents/memory/logs/*.md", ".agents/memory/handoff/*.md", "handoff.md"]
---

# Skill: oms-session-handoff (Session Handoff)

Captures a complete state snapshot of the current project, generates a structured handoff document, and outputs a startup prompt that can be directly pasted into a new session. Ensures no context is lost across sessions, allowing a new Agent to resume from the breakpoint within 30 seconds.

> **Core Principle**: The value of a handoff document lies in conveying knowledge and state, not in pleasantries — it must clearly specify where the breakpoint is and what problem is blocking progress.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Markdown
- **Mandatory Requirements**:
  1. Must clearly record the current branch, unresolved error messages, or reasoning traces.
  2. Must leave behind the first command or action to execute immediately upon resumption.
  3. The handoff document must include all required sections (refer to the complete template in Step 4).

---

## Advanced Reference Quick Lookup

For detailed templates and strategies, refer to the `references/` directory. When executing the corresponding step, read the relevant file for the full specification.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Status Log Template Library | `references/handoff-templates.md` | When generating the handoff document in Step 4, select a template based on the scenario |
| Context Compression Strategies | `references/context-compression.md` | When the context is too long and needs compression, select an appropriate compression strategy |

---

## Execution Steps

### Step 1: Collect Environment State

Execute the following collection tasks in parallel:

1. **Git Status**
   ```bash
   git branch --show-current          # Current branch
   git status --short                 # Uncommitted changes
   git log --oneline -5               # Last 5 commits
   git diff --stat HEAD               # Change statistics
   ```

2. **Directory Structure** (top-level only)
   ```bash
   ls -1
   ```

### Step 2: Read Project Documentation State

Attempt to read the following files (skip if they don't exist):

1. `docs/master/TASK_BOARD.md` — Task board
2. `.agents/memory/logs/` — List log files, read the most recent 2
3. Project-level AI instruction files (`CLAUDE.md`, `.cursor/rules/`, etc.)

### Step 3: Analyze Current Session Core Content

Based on the conversation history of this session, identify and summarize:

- **What was completed in this session** — Specific files/features/decisions, listed item by item
- **Work in progress** — Unfinished tasks, annotated with key file paths
- **Pending decisions / Blockers** — Current blocking points and reasons
- **Important technical decision records** — Key decisions made in this session
- **Recommended next actions** — Prioritized, up to 3 items

When the context is too long, refer to `references/context-compression.md` to select a compression strategy.

### Step 4: Generate Handoff Document

Create file: `.agents/memory/handoff/{YYYY-MM-DD-HHmm}.md` (create directory if it doesn't exist)

The handoff document **must include all of the following sections**:

```markdown
# Context Handoff Document -- {YYYY-MM-DD HH:mm}

## Project Basic Information
- **Repository:** {remote URL or local path}
- **Current Branch:** {branch}

## Git Status
**Recent Commits:**
{git log --oneline -5}

**Uncommitted Changes:**
{git status --short, or "Working tree clean" if none}

## Task Board Snapshot
{TASK_BOARD Current Sprint content, or "Project does not use TASK_BOARD" if none}

## Work Completed in This Session
{List item by item}

## In Progress / Incomplete
{List item by item, including key file paths}

## Pending Decisions / Blockers
{List item by item, or "None" if none}

## Important Technical Decision Records
{List item by item, or "None" if none}

## Recommended Next Actions
1. {Highest priority}
2. {Second priority}
3. {Third priority}
```

For more scenario-specific templates, refer to `references/handoff-templates.md`.

### Step 5: Generate New Session Startup Prompt

Output the following content directly (surrounded by prominent separator lines for easy copying):

```
====================================================
 New Session Startup Prompt (Copy all content below to the beginning of a new conversation)
====================================================

## Project Context Restoration

You are the AI engineering assistant for {project name}, continuing work from the previous session.

**Branch:** {branch}
**Handoff Time:** {YYYY-MM-DD HH:mm}

### Previously Completed
{Concise list}

### Currently In Progress
{Including key file paths}

### Important Conventions
{Technical decision records}

### Execute Immediately
{First item from recommended next actions}

---
Full handoff document available at: .agents/memory/handoff/{filename}
Please always respond in English.

====================================================
```

### Step 6: Output Completion Notice

```
Handoff document saved: .agents/memory/handoff/{filename}
New session startup prompt has been output (see above), copy and paste directly into a new conversation.
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Needs to switch to a new window mid-development

```markdown
# Context Handoff Document -- 2026-03-13 15:30

## Project Basic Information
- **Repository:** https://github.com/team/my-app
- **Current Branch:** feature/T-042-payment

## Git Status
**Recent Commits:**
a1b2c3d feat(payment): Add Alipay SDK initialization
d4e5f6g feat(payment): Create PaymentService skeleton

**Uncommitted Changes:**
M src/services/payment_service.dart
A src/models/payment_result.dart

## Work Completed in This Session
1. Completed PaymentService skeleton (`src/services/payment_service.dart`)
2. Defined PaymentResult data model (`src/models/payment_result.dart`)
3. Integrated Alipay SDK and completed initialization configuration

## In Progress / Incomplete
1. `src/services/payment_service.dart:78` — Signature logic for createPayment() method is incomplete
2. Payment callback handling has not been started yet

## Pending Decisions / Blockers
1. Alipay callback URL requires confirmation of the exact path from the backend team

## Recommended Next Actions
1. Complete the signature logic in createPayment() (refer to Alipay documentation section 3.2)
2. Implement payment callback handling handlePaymentCallback()
3. Write unit tests covering normal payment and exception paths
```

**Analysis**: High information density, precise down to file paths and line numbers, blocking points and next actions are clear and specific.

### Negative Example (Don't)

```markdown
Finished a few APIs today, ran into some issues, will continue tomorrow.
```

**Analysis**: A log with zero information density — no indication of which APIs were completed, what issues were encountered, or where to continue tomorrow. A new Agent cannot recover any valuable context from this.

---

## Special Case Handling

- **Working tree has uncommitted changes** — Add a warning at the end of the prompt: `There are uncommitted changes, consider running git stash or commit first`
- **User attached notes** — Notes become the first "Execute Immediately" item with the highest priority
- **No TASK_BOARD** — Skip the task board snapshot, rely primarily on git log and conversation history
- **Extremely long context (> 100K tokens)** — Refer to `references/context-compression.md` for compression strategies

---

## Notes

- The core value of handoff documents is **conveying knowledge and state**; pleasantries are prohibited.
- If environment variables failed to inject, explicitly list which configurations are missing.
- Key file paths must use absolute paths or project-relative paths; vague descriptions are prohibited.
