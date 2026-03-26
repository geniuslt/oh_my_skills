# Lean PRD Template and Writing Guide

This file is a reference for the `oms-discovery-blueprint` Skill, loaded during Step 5 (Output Standardized Artifacts).

---

## Lean PRD Full Template

Store the following template at `docs/1_prd/prd_[feature_]{name}.md`:

```markdown
# [Product/Feature Name] Lean PRD

> **Status:** Draft / In Review / Approved
> **Owner:** {Product Manager}
> **Date:** {today's date}
> **Related Vision:** docs/0_discovery/vision_{name}.md

---

## 1. Objective & Value
*Revisit the Conceive phase: What Job is the user hiring us to do? What value does this bring to the company?*

- **Problem**: {Core pain point to solve — describe the user's struggle in one paragraph}
- **Value Proposition**: {One sentence describing the core value}
- **Key Assumptions**:
  1. {Assumption 1 — We believe XX holds true}
  2. {Assumption 2 — We believe XX holds true}

## 2. Target Personas
*Who will use this feature? In what context?*

### Persona 1: {Role Name}
- **Background**: {Professional/identity description}
- **Core Need**: {The most urgent task they need to accomplish}
- **Pain Point**: {What frustrates them most about the current solution}
- **Success Indicator**: {After using the product, what metric indicates they succeeded}

### Persona 2: {Role Name}
- (Same structure as above)

## 3. Story Mapping Backbone
*The core path (Activities) a user follows through the product.*

```
[Activity 1: {action}] → [Activity 2: {action}] → [Activity 3: {action}] → [Activity 4: {action}]
       |                       |                       |                       |
   [Task 1.1]             [Task 2.1]             [Task 3.1]             [Task 4.1]
   [Task 1.2]             [Task 2.2]             [Task 3.2]             [Task 4.2]
                           [Task 2.3]
```

*Tasks under each Activity are ranked by priority from top to bottom — top is Must-Have, bottom is Nice-to-Have.*

## 4. Functional Requirements

### FR-001: {Feature Name}
- **Description**: {What this feature does}
- **Trigger Condition**: {When it is triggered}
- **Input/Output**: {Input → Output}
- **Priority**: Must / Should / Could
- **Related User Story**: US-{ID}

### FR-002: {Feature Name}
- (Same structure as above)

## 5. Non-Functional Requirements

| Category | Requirement | Metric |
|----------|-------------|--------|
| Performance | {e.g., page load time} | {e.g., < 2 seconds} |
| Availability | {e.g., system uptime} | {e.g., 99.9%} |
| Security | {e.g., data encryption} | {e.g., AES-256} |
| Compatibility | {e.g., browser support} | {e.g., Chrome/Safari/Firefox last 2 versions} |

## 6. Success Metrics (KPIs)
*How do we know this feature is successful? Must be quantifiable with real evidence.*

| Metric | Current Baseline | Target | Measurement Method |
|--------|-----------------|--------|-------------------|
| {Core Metric 1} | {Current Value} | {Target Value} | {How to collect} |
| {Core Metric 2} | {Current Value} | {Target Value} | {How to collect} |

## 7. Out-of-Scope / Non-Goals
*Clearly define what appears related but is absolutely off-limits for this MVP.*

- ❌ **Out of Scope**: {Feature A} — Reason: {Why excluded}
- ❌ **Out of Scope**: {Scope B} — Reason: {Why excluded}
- ⏳ **Future Consideration**: {Feature C} — Plan: {When it might be included}

## 8. Risk Assessment

| Risk | Impact | Likelihood | Mitigation |
|------|--------|------------|------------|
| {Risk 1} | High/Medium/Low | High/Medium/Low | {Mitigation plan} |
| {Risk 2} | High/Medium/Low | High/Medium/Low | {Mitigation plan} |
```

---

## Lean PRD Writing Principles

### 1. Lean and Focused
The PRD focuses only on "why we're building this" and "what value it delivers." Specific technical implementation (how to build it) belongs to the architecture design phase and should not be elaborated in the PRD.

### 2. Assumption-Driven
Explicitly list key assumptions that can later be validated through the MVP. If an assumption is disproven, the product direction needs to be adjusted promptly.

### 3. Verifiable Metrics
Each success metric must have:
- **Baseline** (current state)
- **Target** (desired level)
- **Measurement Method** (how to collect data)

### 4. Clear Boundaries
"What we won't do" is more important than "what we will do." The core of an MVP is cutting requirements, not piling on features.

---

## Lean PRD Example: E-Commerce Order Management System

```markdown
# E-Commerce Order Management System Lean PRD

> **Status:** Approved
> **Owner:** PM
> **Date:** 2026-03-13

## 1. Objective & Value
- **Problem**: Merchants currently rely on Excel to manage orders. When volume exceeds 100 orders/day, frequent errors occur (missed orders, wrong shipments), resulting in approximately 5% monthly refund rate.
- **Value Proposition**: Provide a one-stop order management system to reduce order error rate from 5% to below 0.5%.

## 2. Target Personas
### Persona 1: Small-to-Medium E-Commerce Store Owner
- Average 50-500 orders/day
- Pain point: Manual order entry is inefficient and error-prone

## 3. Story Mapping Backbone
[Login] → [View Orders] → [Process Orders] → [Ship] → [After-Sales]

## 6. Success Metrics
| Metric | Baseline | Target | Measurement |
|--------|----------|--------|-------------|
| Order Error Rate | 5% | < 0.5% | Refund reason statistics |
| Daily Processing Efficiency | 80 orders/person | 200 orders/person | System logs |

## 7. Out-of-Scope
- ❌ Financial reconciliation module — Reason: Requires third-party payment integration, high complexity
- ❌ Smart recommendations — Reason: MVP phase prioritizes core workflows
```
