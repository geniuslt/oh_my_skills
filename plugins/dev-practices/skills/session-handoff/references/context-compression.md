# Context Compression Strategies

This file is a reference for the `oms-session-handoff` Skill, helping select appropriate compression strategies when the context is too long, balancing information fidelity and token consumption.

---

## Compression Scenario Assessment

| Current Context Length | Strategy | Information Loss |
|----------------------|----------|-----------------|
| < 50K tokens | No compression needed, full handoff | None |
| 50K - 100K tokens | Level 1: Summary Compression | Low |
| 100K - 200K tokens | Level 2: Structured Distillation | Medium |
| > 200K tokens | Level 3: Core Breakpoint Extraction | High (only key information retained) |

---

## Level 1: Summary Compression

Applicable for medium-length contexts (50K-100K), where most information needs to be preserved but with shorter expression.

### Strategy

1. **Conversation Summary**: Compress multi-turn conversations into conclusive summaries
2. **Code Reference Replacement**: Replace complete code blocks with file path + line number references
3. **Remove Exploratory Discussions**: Delete discussions of rejected approaches, keep only final decisions

### Template

```markdown
## Session Summary (Compressed from {N} conversation turns)

### Key Decisions
1. {decision} — Reason: {one sentence}

### Completed
1. {file path} — {what was done}

### Code Change Summary
- `{file}:{line-range}` — {change description}

### Current Status
{one paragraph overview}
```

### Compression Ratio

- Input: ~80K tokens
- Output: ~5K tokens
- Compression rate: ~94%
- Information loss: Low (discussion process lost, conclusions retained)

---

## Level 2: Structured Distillation

Applicable for longer contexts (100K-200K), requiring significant compression while preserving the critical path.

### Strategy

1. **Problem-Decision Chain**: Only retain the causal chain of "what problem was encountered → what decision was made"
2. **File-Level Summaries**: Keep only a one-sentence description for each modified file
3. **Remove Intermediate Processes**: Debugging processes, trial-and-error records, etc. — keep only final conclusions
4. **Quantified Progress**: Replace detailed progress descriptions with percentages

### Template

```markdown
## Core Distillation (Compressed from {N} conversation turns, original ~{X}K tokens)

### Task: {task-ID} {name}
**Progress:** {completion percentage}

### Decision Chain
| Problem | Decision | File Impact |
|---------|----------|-------------|
| {problem 1} | {decision} | `{file}` |
| {problem 2} | {decision} | `{file}` |

### File Changes Overview
| File | Operation | Status |
|------|-----------|--------|
| `{path}` | Created | Completed |
| `{path}` | Modified | In Progress (80%) |

### Breakpoint
- **Location:** `{file}:{line}`
- **Status:** {what is blocking}
- **Next Step:** {first action upon resumption}
```

### Compression Ratio

- Input: ~150K tokens
- Output: ~2K tokens
- Compression rate: ~99%
- Information loss: Medium (discussion and debugging processes lost, decisions and file-level changes retained)

---

## Level 3: Core Breakpoint Extraction

Applicable for extremely long contexts (> 200K), where only the minimum information needed to resume work can be retained.

### Strategy

1. **Retain only 3 types of information**: Where (file + line number), What (current task), Next (recovery action)
2. **Zero code references**: No code snippets included, all referenced by file path + line number
3. **Zero history retention**: No conversation history preserved

### Template

```markdown
## Breakpoint Recovery Card

**Task:** {task-id} {name}
**Branch:** {branch}
**Progress:** {percentage}

**Breakpoint Location:** `{file}:{line}`
**Breakpoint Status:** {one-sentence description of what is currently blocking}

**Execute Immediately Upon Resumption:**
1. Read `{file}` lines {start}-{end}
2. {what operation to perform}

**Key Constraints:**
- {most important technical constraint 1}
- {most important technical constraint 2}
```

### Compression Ratio

- Input: ~250K tokens
- Output: ~500 tokens
- Compression rate: ~99.8%
- Information loss: High (only the minimum information set needed for recovery is retained)

---

## Compression Quality Check

After compression is complete, self-check with the following questions:

1. **Recoverability**: Can a new Agent understand the current state within 30 seconds using only this document?
2. **Actionability**: Does the document contain clear "next actions"?
3. **Precision**: Are file paths and line numbers accurate (not fabricated)?
4. **Completeness**: Are any critical blockers or pending decisions missing?
5. **Unambiguity**: Are there any descriptions that could be misinterpreted?

If any of these checks fail, the compression was excessive and information needs to be supplemented.

---

## Special Scenario Handling

### Multi-Task Parallel Handoff

When the session handled multiple tasks simultaneously, generate an independent breakpoint card for each task:

```markdown
## Task 1: {task-id-1}
{breakpoint information}

## Task 2: {task-id-2}
{breakpoint information}

## Task Priority
1. Resume {task-id-1} first (reason: {blocking other tasks})
2. Then resume {task-id-2}
```

### Environment Configuration Handoff

When the project depends on special environment configurations, they must be specifically listed in the handoff document:

```markdown
## Environment Configuration
| Configuration Item | Value/Source | Status |
|-------------------|-------------|--------|
| `API_KEY` | .env file | Configured |
| `DATABASE_URL` | Needs to be retrieved from 1Password | Not configured |
| Local services | Docker Compose | Requires `docker-compose up -d` |
```
