# User Story Mapping and WBS Breakdown Guide

This file is a reference for the `oms-discovery-blueprint` Skill, loaded during Step 2 (User Story writing) and Step 3 (WBS breakdown).

---

## User Story Mapping

### What is User Story Mapping

User Story Mapping is a requirements organization method proposed by Jeff Patton. It arranges user stories along a **user behavior flow** (horizontal axis) and **priority** (vertical axis) into a two-dimensional map, helping the team see the full picture and define MVP boundaries.

### Map Structure

```
Horizontal Axis → User behavior flow (timeline)
Vertical Axis ↓ Priority (lower = lower priority)

┌─────────────────────────────────────────────────────────┐
│  Epic 1          │  Epic 2          │  Epic 3          │
│  {major goal}    │  {major goal}    │  {major goal}    │
├─────────────────────────────────────────────────────────┤
│  Activity 1.1    │  Activity 2.1    │  Activity 3.1    │  ← Backbone
│  Activity 1.2    │  Activity 2.2    │                  │
├─────────── MVP Dividing Line (Release 1) ──────────────┤
│  US-001 (Must)   │  US-004 (Must)   │  US-007 (Must)   │  ← Walking Skeleton
│  US-002 (Must)   │  US-005 (Must)   │  US-008 (Must)   │
├─────────── Release 2 Dividing Line ────────────────────┤
│  US-003 (Should) │  US-006 (Should) │  US-009 (Should) │
│                  │                  │  US-010 (Could)  │
└─────────────────────────────────────────────────────────┘
```

### Construction Steps

1. **Define the Backbone**
   - Along the horizontal axis, list all Activities (steps) a user performs to complete core tasks
   - Each Activity represents a stage in the user journey

2. **Populate User Stories**
   - Fill in specific User Stories below each Activity
   - Arrange by priority from top to bottom

3. **Define Release Slices**
   - Draw horizontal lines to slice the map; above the line is the MVP (Release 1)
   - The MVP slice retains only Must-Have features
   - Ensure each Activity has at least one Story within the MVP (Walking Skeleton principle)

### Example: Online Course Platform

```
[Registration/Login] → [Browse Courses] → [Take Course] → [Get Certified]
        |                    |                  |                 |
  US-001 Email signup   US-003 Course list  US-006 Video player US-009 Completion cert
  US-002 Social login   US-004 Search/filter US-007 Progress tracking US-010 Transcript
                        US-005 Course detail US-008 Notes feature US-011 Badge system
─── MVP ───────────────────────────────────────────────────────────────
  [US-001]             [US-003,004,005]   [US-006,007]        [US-009]
```

---

## User Story Writing Standards

### INVEST Principle

Each User Story must satisfy:

| Principle | Description | Self-Check Question |
|-----------|-------------|-------------------|
| **I**ndependent | Stories should be as independent as possible | Can this story be delivered and tested independently? |
| **N**egotiable | Open to negotiation | Is this a feature description or a specific implementation approach? |
| **V**aluable | Valuable to the user | Does the user truly need this? |
| **E**stimable | Effort can be estimated | Can the team assess the time to completion? |
| **S**mall | Small enough | Can it be completed within a single Sprint? |
| **T**estable | Can be tested | Are the ACs specific enough to write automated tests? |

### User Story Template

```markdown
### US-{ID}: {Short Title}

**As a** {role},
**I want** {feature description},
**so that** {business value}.

**Acceptance Criteria (AC):**
- [ ] {Specific condition in Given/When/Then format 1}
- [ ] {Specific condition in Given/When/Then format 2}

**Priority:** P0 (Must) / P1 (Should) / P2 (Could)
**Estimate:** S(< 4h) / M(4h-1d) / L(1-2d) / XL(2-3d)
```

### AC Writing Standards (Given/When/Then)

```
- [ ] Given {precondition}, When {user action}, Then {expected result}

Examples:
- [ ] Given user is logged in, When they click "Add to Cart", Then item quantity +1 and a success message is displayed
- [ ] Given the cart is empty, When they click "Checkout", Then a "Cart is empty" message is displayed and the button is grayed out
```

---

## WBS Breakdown Standards

### Breakdown Principles

1. **Controlled Granularity**: No single task should exceed 1 day of work (maximum size L)
2. **Clear Downstream Roles**: Assign to a specific execution Owner
3. **Establish Topological Dependency Locks**: Frontend depends on backend API → Frontend task Dependencies must include backend task ID
4. **Clear Deliverables**: Each task must have a verifiable deliverable

### WBS Template

```markdown
## WBS — {Project/Feature Name}

| ID | Task | Owner | Dependencies | Estimate | Priority | Deliverable |
|----|------|-------|--------------|----------|----------|-------------|
| T-{N}01 | Database Schema Design | architect | — | M | P0 | SQL Migration Script |
| T-{N}02 | {Entity} CRUD API | backend | T-{N}01 | M | P0 | API Code + Tests |
| T-{N}03 | {Page} Static UI | frontend | — | S | P0 | Page Components |
| T-{N}04 | {Page} API Integration | frontend | T-{N}02, T-{N}03 | S | P0 | Integration Code |
| T-{N}05 | Integration Testing | qa | T-{N}04 | M | P1 | Test Report |
```

### Dependency Visualization (Mermaid)

```mermaid
graph LR
    T001[DB Schema] --> T002[CRUD API]
    T002 --> T004[Frontend Integration]
    T003[Static UI] --> T004
    T004 --> T005[Integration Testing]
```

### Common Dependency Patterns

| Pattern | Description | Example |
|---------|-------------|---------|
| **Sequential** | A must complete before B can start | DB Schema → API Development |
| **Parallel** | A and B can proceed simultaneously | Backend API Development ∥ Frontend Static UI |
| **Convergent** | C requires both A and B to complete | Frontend Integration ← Backend API + Static UI |
| **Fan-out** | A's completion triggers multiple parallel tasks | DB Schema → API Development + Data Migration |

---

## MoSCoW Priority Assessment Matrix

| Level | Meaning | Criteria | Enters TASK_BOARD |
|-------|---------|----------|-------------------|
| **Must Have** (P0) | Product is unusable without it | User cannot complete the core flow | Must enter Sprint |
| **Should Have** (P1) | Important but not critical | Improves experience but has workarounds | Include at discretion |
| **Could Have** (P2) | Nice to have | Minor improvement, doesn't affect core | Goes into Backlog |
| **Won't Have** | Explicitly excluded | Not in scope for this release | Documented in Out-of-Scope |

### Priority Decision Questions

For each User Story, ask these 3 questions:

1. **Is the product still usable without this feature?** → Not usable = Must Have
2. **Is there a workaround?** → Has workaround = Should Have or lower
3. **Would users abandon the product because it's missing?** → Would abandon = Must Have
