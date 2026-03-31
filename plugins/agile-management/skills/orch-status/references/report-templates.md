# Status Report Template & Visualization Format

This file is reference material for the `oms-orch-status` Skill, loaded during Step 3 (Generate Report).

---

## 1. Standard Status Report Template

Applicable to routine status queries, outputs a complete Sprint status report.

```markdown
## Sprint Status Report

**Sprint:** Phase {N} - {Theme}
**Report Date:** {YYYY-MM-DD}
**Completion Rate:** {X}% ({DONE count}/{active total})
**Archive:** Phase 1~{N} archived ({X} tasks), see [archive/INDEX.md](docs/master/archive/INDEX.md)

---

### Progress Overview

| Status | Count | Tasks |
|--------|-------|-------|
| DONE | {X} | {List each task ID} |
| IN_PROGRESS | {Y} | {Task ID (@Owner)} |
| BLOCKED | {Z} | {Task ID (blocker summary)} |
| TODO | {W} | {Task ID} |
| DEFERRED | {V} | {Task ID (deferral reason)} |

### Progress Bar

{Text progress bar}

### Distribution by Priority

| Priority | Total | Completed | Incomplete |
|----------|-------|-----------|------------|
| P0 | {N} | {completed IDs} | {incomplete IDs} |
| P1 | {N} | {completed IDs} | {incomplete IDs} |
| P2 | {N} | {completed IDs} | {incomplete IDs} |

### Distribution by Owner

| Owner | Total | DONE | IN_PROGRESS | TODO |
|-------|-------|------|-------------|------|
| {Owner1} | {N} | {N} | {N} | {N} |

### Latest Updates

{Extract the most recent 3-5 key events from Handoff History, in reverse chronological order}

### Risks & Blockers

{List risk items in the following format}
- **{Risk Level}** {Task ID}: {Risk description} -> Recommendation: {Mitigation measure}

### Recommended Next Steps

1. {Specific action recommendation 1 — pointing to an explicit task and Skill}
2. {Specific action recommendation 2}
3. {Specific action recommendation 3}
```

---

## 2. Concise Status Report Template

Applicable to quick status queries (e.g., user just says "how's it going" or "what's the progress"), outputs a brief summary.

```markdown
## Sprint Brief

**Phase {N}** | Completion Rate {X}% | DONE {A} | WIP {B} | BLOCKED {C} | TODO {D}
| Archive: Phase 1~{N} ({X} tasks)

{Text progress bar}

**Key Updates:** {Most recent 1-2 important events}
**Next Step:** {The single most important recommendation}
```

---

## 3. Progress Visualization Formats

### Text Progress Bar

Draw a progress bar using Unicode block characters, total width of 20 blocks:

| Completion Rate | Progress Bar |
|-----------------|--------------|
| 0% | `[░░░░░░░░░░░░░░░░░░░░] 0%` |
| 25% | `[█████░░░░░░░░░░░░░░░] 25%` |
| 50% | `[██████████░░░░░░░░░░] 50%` |
| 75% | `[███████████████░░░░░] 75%` |
| 100% | `[████████████████████] 100%` |

**Calculation Rules:**
- Filled blocks = round(completion rate / 5)
- Use `█` for completed, `░` for incomplete

### Status Distribution Pie Chart (Text Version)

When the number of tasks is large (> 10 items), a text pie chart can be used:

```
Task Distribution:
  DONE          ████████████  60% (6)
  IN_PROGRESS   ████          20% (2)
  TODO          ██            10% (1)
  BLOCKED       ██            10% (1)
```

### Trend Indicators

Use arrows next to key metrics to indicate trends (if historical data is available):

| Symbol | Meaning |
|--------|---------|
| `+` | Increased compared to the last report |
| `-` | Decreased compared to the last report |
| `=` | No change |

---

## 4. Completion Rate Calculation Rules

### Basic Formula

```
Completion Rate = DONE count / (Total - DEFERRED count) x 100%
```

### Exclusion Rules

| Status | Counted in Denominator | Counted in Numerator | Notes |
|--------|------------------------|----------------------|-------|
| DONE | Yes | Yes | Completed tasks |
| IN_PROGRESS | Yes | No | Currently executing |
| TODO | Yes | No | Not yet started |
| BLOCKED | Yes | No | Blocked |
| DEFERRED | **No** | No | Deferred tasks are not counted as active tasks |

### Milestone Assessment

| Completion Rate Range | Phase Assessment | Recommended Action |
|-----------------------|------------------|-------------------|
| 0-25% | Sprint early stage | Ensure P0 tasks have been dispatched |
| 25-50% | Sprint first half | Check for blocker risks |
| 50-75% | Sprint second half | Evaluate whether scope adjustment is needed |
| 75-90% | Sprint closing stage | Prepare Sprint transition plan |
| 90-100% | Sprint near completion | Recommend executing `oms-orch-sprint-start` |
