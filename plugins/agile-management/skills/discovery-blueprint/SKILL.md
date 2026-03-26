---
name: oms-discovery-blueprint
description: Rigorously transforms early-stage vision documents and ambiguous requirements into a Lean PRD (Lean Product Requirements Document) and TASK_BOARD (project task board). Organizes requirements using User Story Mapping, defines MVP boundaries through MoSCoW prioritization, and breaks down into actionable tasks via WBS (Work Breakdown Structure). Activated when a user needs to write a PRD, plan product requirements, break down tasks, create a project plan, organize user stories, define a scheduling plan, scope an MVP, or enter product planning after completing the Conceive phase.
globs: ["docs/planning/*.md", "docs/0_discovery/*.md", "docs/master/TASK_BOARD.md", "architecture.md"]
---

# Skill: oms-discovery-blueprint (Finalize the Product Blueprint)

Helps the Agent (typically in a PM role) rigorously transform early-stage ambiguous requirements or prior vision documents into a clear, actionable Product Requirements Document (PRD) with dependency locks and an initial project plan task board (WBS).

---

## Technical Stack & Constraints

- **Framework/Library Versions**: No specific language dependency; applicable to all full-stack engineering projects.
- **Mandatory Requirements**:
  1. The planning document must include a dedicated Risk Assessment section.
  2. Never jump straight to generating code; consensus must first be reached through text + Mermaid diagrams (optional).
  3. Must include YAML state machine markers (e.g., `oms:status: READY_FOR_DEV`).
  4. All tasks generated for the TASK_BOARD must be initialized with status `TODO`.

---

## Execution Mode

> **This Skill is an interactive planning process; never act beyond your authority.**
>
> - After each Step, you **must pause** and wait for user confirmation or supplementary input before proceeding to the next step
> - At locations marked `CHECKPOINT`, it is **forbidden** to continue before the user responds
> - **Hard boundary against overreach**: Once the PRD and TASK BOARD outputs are complete, you must stop working immediately. It is **strictly forbidden** to automatically proceed with subsequent technical architecture design or in-depth code development

---

## Advanced Reference Quick Lookup

Detailed templates and examples are available in the `references/` directory. No need to read them during routine execution; refer to them only when uncertain about format or methodology.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Lean PRD full template and examples | `references/lean-prd-template.md` | When uncertain about PRD section format (optional) |
| User Story Mapping and WBS detailed guide | `references/user-story-mapping.md` | When uncertain about Story Map or dependency patterns (optional) |

---

## Execution Steps

### Step 1: Read Prior Discovery Artifacts and Clarify Requirements

**Role Context (optional)**: If `.agents/profiles/pm.md` exists, read it for role context; otherwise, begin planning directly from a PM perspective.

1. Scan the `docs/0_discovery/` directory for vision documents. If found, read them thoroughly and extract core objectives, user scenarios, and project constraints
2. Use the following framework to confirm key information with the user:

| Dimension | Core Question |
|-----------|---------------|
| **Objective** | What problem are we solving? What is the core value? |
| **Users** | Who are the users? What are the core usage scenarios? |
| **Scope** | What must the first version include? What is explicitly out of scope? |
| **Constraints** | Time, tech stack, team, budget limitations? |

**`CHECKPOINT` — Wait for the user's response before continuing.**

---

### Step 2: User Stories and Story Map

Transform requirements into a User Story Map:

1. **Build the Backbone**: Along the horizontal axis, list the Activities a user performs to complete core tasks
2. **Populate User Stories**: Under each Activity, fill in stories from top to bottom by priority
3. **Define the MVP Slice**: Draw a horizontal line to cut the map, ensuring each Activity has at least one Story within the MVP (Walking Skeleton principle)

User Story format (following the INVEST principle — Independent, Negotiable, Valuable, Estimable, Small, Testable):
```markdown
### US-{ID}: {Short Title}
**As a** {role}, **I want** {feature description}, **so that** {business value}.
**AC:**
- [ ] Given {precondition}, When {user action}, Then {expected result}
**Priority:** P0/P1/P2 | **Estimate:** S(<4h)/M(4h-1d)/L(1-2d)/XL(2-3d)
```

Use the **MoSCoW** method to prioritize:
- **Must Have (P0)** — Product is unusable without it → Must enter the Sprint
- **Should Have (P1)** — Important but has workarounds → Include at discretion
- **Could Have (P2)** — Nice to have → Goes into Backlog
- **Won't Have** — Explicitly excluded → Documented in Out-of-Scope

---

### Step 3: WBS Breakdown and Topological Dependencies

Break down user stories into concrete development tasks:

1. **Controlled Granularity**: No single task should exceed 1 day of work
2. **Clear Owner**: Assign to a specific role (architect/backend/frontend/qa)
3. **Establish Dependency Locks**: Frontend integration depends on backend API → Dependencies must be set
4. **Clear Deliverables**: Each task must have a verifiable deliverable

```markdown
| ID | Task | Owner | Dependencies | Estimate | Priority | Deliverable |
|----|------|-------|--------------|----------|----------|-------------|
| T-101 | DB Schema Design | architect | — | M | P0 | SQL Migration |
| T-102 | CRUD API | backend | T-101 | M | P0 | API + Tests |
| T-103 | Page UI | frontend | — | S | P0 | Page Components |
| T-104 | Frontend Integration | frontend | T-102, T-103 | S | P0 | Integration Code |
```

Common dependency patterns: Sequential (A→B), Parallel (A∥B), Convergent (C←A+B), Fan-out (A→B+C)

**`CHECKPOINT` — Present the Story Map + WBS + schedule to the user. Wait for confirmation before producing the final documents.**

---

### Step 4: Output Standardized Artifacts (PRD and Task Board)

#### 4.1 Output Lean PRD

Generate `docs/1_prd/prd_[feature_]{name}.md`, keeping it lean and focused — only addressing "why we're building this" and "what value it delivers."

The PRD must include the following 8 sections:
1. **Objective & Value** — Problem, value proposition, key assumptions
2. **Target Personas** — Role background, core needs, pain points, success indicators
3. **Story Map Backbone** — Activity flow + MVP slice
4. **Functional Requirements** — Description, trigger conditions, input/output, related US
5. **Non-Functional Requirements** — Performance, security, compatibility metrics
6. **Success Metrics (KPIs)** — Baseline → Target → Measurement method
7. **Out-of-Scope** — Explicitly excluded items and reasons
8. **Risk Assessment** — Risk, impact, likelihood, mitigation measures

#### 4.2 Update TASK_BOARD

Write Must Have + Should Have tasks to `docs/master/TASK_BOARD.md`:

- **New project**: Create the TASK_BOARD and write tasks in the Backlog section
- **Existing project**: **Append** new task rows to the bottom of the Backlog section. **Absolutely do not overwrite or delete existing tasks**

---

### Step 5: Identify Required Roles and Handoff (Hard Stop)

Scan the Owner column of tasks in the TASK_BOARD and check whether `.agents/profiles/{role}.md` exists. If any roles are missing, list them with a prompt to create them.

After output is complete, **you must immediately stop execution** and print the completion message:

```
Blueprint planning has been finalized and committed.
Review paths: docs/1_prd/ and docs/master/TASK_BOARD.md

[Phase Completion Lock] The product planning phase is now complete.
Recommendation: Clear the current context or start a new conversation, and use oms-discovery-architecture for technology selection and architecture design.
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Product blueprint planning for an e-commerce order management system

```
Step 1 Output:
- Vision document: docs/0_discovery/vision_order_mgmt.md read
- Core problem: Merchants rely on Excel for order management; frequent errors occur at 100+ orders/day
- Target users: Small-to-medium e-commerce store owners, 50-500 orders/day

Step 2 User Story Map:
[Login] → [View Orders] → [Process Orders] → [Ship] → [After-Sales]
  |          |            |           |         |
US-001    US-003      US-005      US-007    US-009
US-002    US-004      US-006      US-008
─── MVP ───────────────────────────────────────────
US-001    US-003,004  US-005,006  US-007

Step 3 WBS:
| T-101 | DB Schema | architect | — | M |
| T-102 | Order CRUD API | backend | T-101 | L |
| T-103 | Order List Page | frontend | — | M |
| T-104 | Order List Integration | frontend | T-102, T-103 | S |
```

### Negative Example (Don't)

```
Error: Skipping Step 1 requirement clarification and jumping straight to writing the PRD
Reason: Without confirming actual user needs, the output is likely to be disconnected from reality

Error: All tasks in the WBS have Dependencies = none
Reason: Ignoring dependencies causes the Orchestrator to dispatch conflicting tasks concurrently

Error: Automatically starting to write code or design database architecture after PRD output is complete
Reason: Violates the phase completion lock; product planning and technical implementation must be executed in separate contexts
```
