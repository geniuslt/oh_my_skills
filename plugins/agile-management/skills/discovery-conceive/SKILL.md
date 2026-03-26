---
name: oms-discovery-conceive
description: Conduct requirements discovery and brainstorming using the JTBD (Jobs-to-be-Done) deep interview framework and Amazon Working Backwards methodology. Collaborate with the Researcher role in the early stages of a project to transform vague ideas into a highly focused PR/FAQ vision document. Activate when the user says "I have an idea," "help me analyze requirements," "do product research," "I want to build XX," "requirements discovery," "brainstorming," "user interviews," "product ideation," or when they need to conceive a product direction from scratch, validate the feasibility of an idea, or draft a vision document.
globs: ["README.md", "docs/*", "docs/0_discovery/*", "package.json"]
---

# Skill: oms-discovery-conceive (Conceive & Ideate)

Brainstorm with the Researcher role to transform vague ideas into an evidence-based product vision document (PR/FAQ format).

---

## Technical Stack & Constraints

- **Framework/Library Versions**: Applies the **Jobs-to-be-Done (JTBD)** exploration framework and the **Amazon Working Backwards (PR/FAQ)** document architecture.
- **Mandatory Requirements**:
  1. The session must guide the user to think about "target jobs" rather than "specific features."
  2. The final output document must strictly follow the PR/FAQ format.
  3. The JTBD exploration phase must cover all 5 core dimensions (Situation, The Job, Struggles, Emotional, Success Criteria).

---

## Execution Mode

> **This Skill is designed to assist early-stage ideation and must never overstep its boundaries.**
>
> - After each Step is executed, you **must pause** and wait for the user to confirm or provide additional input before proceeding to the next step
> - At points marked `CHECKPOINT`, it is **forbidden** to continue before the user responds
> - **Strict boundary red line**: Once the PR/FAQ vision document is fully output, you must stop immediately. It is **absolutely forbidden** to automatically proceed with subsequent product planning (Blueprint) or technical breakdown

---

## Advanced Reference Quick Lookup

For detailed templates and methodology guides, refer to the `references/` directory.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| JTBD Idea Evaluation Matrix & Summary Template | `references/jtbd-interview-guide.md` | When quantitative evaluation of multiple ideas is needed (optional) |
| PR/FAQ Detailed Writing Tips & Complete Example | `references/pr-faq-template.md` | When uncertain about the PR/FAQ format (optional) |

---

## Execution Steps

### Step 1: Initiate the JTBD Exploration Conversation

**Role Context (optional)**: If `.agents/profiles/researcher.md` exists, read it for role context; otherwise, start the interview directly from the Researcher perspective.

Conduct a deep interview using JTBD theory. **Ask only 1-2 questions at a time**, probe "why" at least 3 levels deep, focus on behavior rather than attitude, and guide the user to share specific experiences. Cover the following 5 dimensions in sequence:

#### 1. Trigger Situation (Situation)
"Let's go back to that initial moment — in what situation did you first realize you needed to solve this problem?"
- Probe: What exactly happened at that moment? What were you doing at the time?
- Probe: What made you feel the existing approach was no longer good enough?

#### 2. Core Job (The Job)
"If you could describe it in one sentence, what outcome do you ultimately want to achieve?"
- Probe: After completing this job, how would your life/work change?
- Watch out for users describing "solutions" instead of "jobs" → Probe: What problem does this feature solve for you?

#### 3. Pain Points & Alternatives (Struggles)
"How are you currently dealing with this problem? Can you walk me through your current workflow?"
- Probe: Which part frustrates you the most or wastes the most time?
- Probe: Have you tried other tools/methods? Why did you eventually give up on them?

#### 4. Social & Emotional Dimensions (Emotional)
"Beyond completing the task itself, what kind of feeling do you hope to get from this process?"
- Probe: When using this product, how would you want others to perceive you?
- Probe: After solving this problem, what psychological change are you most looking forward to?

#### 5. Success Criteria (Success)
"If this problem were perfectly solved, how would you know? What specific indicators would there be?"
- Probe: Can you describe it with numbers? (e.g., reduced from X minutes to Y minutes)
- Probe: What's the bottom line? What's the minimum level that would make you feel it's worth using?

**`CHECKPOINT` — Guide the user to answer the core questions above. Never guess the user's intent; proceeding to the next step is forbidden until all information is collected.**

---

### Step 2: Draft the Amazon PR/FAQ Vision Document

Based on the collected information, summarize strictly using the **Working Backwards** PR/FAQ format:

- **New project** → Generate `docs/0_discovery/vision_{project_name}.md`
- **New feature for existing project** → Generate `docs/0_discovery/vision_feature_{feature_name}.md` (**never overwrite** the global vision)

The PR/FAQ must include the following sections:

1. **Headline** — [Product Name] + [Verb] + [Core Value], summarized in one sentence
2. **Sub-Headline** — Supplement with target audience and core pain point
3. **Summary** — 2-3 sentence summary (assume the reader only reads this section: what it is → what it solves → core benefit)
4. **Problem** — Quantify pain points with specific numbers, describe user frustration, mention flaws in existing alternatives
5. **Solution** — Tie back to JTBD, highlight differentiation, avoid technical implementation details
6. **How it Works** — User flow in 3 steps or fewer (user does X → system responds with Y → user gains value Z)
7. **Leader Quote** — A message from the project leader expressing the vision
8. **Customer Quote** — A fictional quote from a typical user reflecting emotional/social value
9. **External FAQ** (3-4 items) — Anticipate user concerns: who it's for, how it differs from competitors, learning curve
10. **Internal FAQ** (3-4 items) — Expose risks: technical challenges, success metrics, what's explicitly out of scope, timeline

---

### Step 3: Confirmation & Handoff (Hard Stop)

After output is complete, **execution must terminate immediately**. Print the completion message:

```
Vision document (PR/FAQ format) generated: docs/0_discovery/vision_[feature_]{name}.md

[Phase Completion Lock] The Conceive & Ideate phase is now fully complete. Please review the press release above.
Next step: If this PR/FAQ has made you sufficiently excited about the product's future, start a new conversation or directly invoke oms-discovery-blueprint
to transform it into an actionable product plan (PRD).
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Exploring requirements for a team knowledge management tool

```
Step 1 JTBD Conversation:
Q: "In what situation did you first realize you needed to solve the knowledge management problem?"
A: "Last month a core developer left, and no one could take over the payment module they were responsible for..."

Q: "What outcome do you ultimately want to achieve?"
A: "New hires should be able to work independently within a week without repeatedly asking senior team members."

Q: "How are you currently dealing with it?"
A: "Entirely through Slack search and asking people, but there are too many messages to find key decisions."

Step 2 PR/FAQ Key Sections:
Headline: TeamBrain Launches Intelligent Knowledge Retrieval, Ensuring Team Knowledge No Longer "Lives Only in Someone's Head"
Problem: Critical technical decisions are scattered across Slack and Notion; knowledge is permanently lost when core members leave.
         Onboarding new members takes 3 weeks; senior members spend 30 minutes daily answering repetitive questions.
Solution: Automatically aggregate scattered team knowledge fragments and build a semantically searchable knowledge graph.
```

### Negative Example (Don't)

```
Wrong: User says "I want to build a knowledge management tool," and the AI immediately starts discussing tech stack and database design
Reason: Skipped JTBD exploration; failed to understand the problem the user truly wants to solve

Wrong: During JTBD interview, directly asking "What features do you want?"
Reason: Violates the core JTBD principle; should ask "What job do you want to get done" rather than "What features do you want"

Wrong: After PR/FAQ output, automatically continuing to write PRD and WBS task breakdown
Reason: Violates the Phase Completion Lock; Conceive and Blueprint must be executed in separate contexts
```
