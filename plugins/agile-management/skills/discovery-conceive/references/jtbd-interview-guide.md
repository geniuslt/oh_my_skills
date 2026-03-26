# JTBD Interview Guide Template & Idea Evaluation Matrix

This file is a reference resource for the `oms-discovery-conceive` Skill, loaded during Step 2 (JTBD Exploration Conversation).

---

## JTBD Theory Overview

### Core Concept

The core of Jobs-to-be-Done (JTBD) theory: **Users are not "buying a product"; they are "hiring a product" to complete a specific job.**

Classic examples:
- Users buy a drill not because they want a drill, but because they want a hole in the wall
- Users buy a milkshake not because they're hungry, but because they need something to pass the time during their commute

### JTBD Formula

```
When I [am in a certain situation],
I want to [complete a certain job],
So that I can [achieve a certain outcome/feeling].
```

---

## JTBD Deep Interview Guide Template

### Interview Principles

1. **Ask only 1-2 questions at a time**, giving the user space to think
2. **Probe "why"**, at least 3 levels deep (a condensed version of 5 Whys)
3. **Focus on behavior, not attitude** — "How did you handle it last time?" is better than "How do you think it should be done?"
4. **Listen for stories** — Guide the user to share specific experiences rather than abstract summaries

### Complete Interview Flow

#### Phase 1: Trigger Situation Exploration (Situation)

**Goal**: Find the "trigger moment" when the user became aware of the need

```
Opening Prompt:
"Let's go back to that initial moment — in what situation did you first realize you needed to solve this problem?"

Probing Directions:
- "What exactly happened at that moment?"
- "What were you doing at the time? Who were you with?"
- "What made you feel the existing approach was no longer good enough?"
- "Before that, how did you put up with this problem?"
```

#### Phase 2: Core Job Discovery (The Job)

**Goal**: Find the job the user truly wants to "hire" a product to complete

```
Core Question:
"If you could describe it in one sentence, what outcome do you ultimately want to achieve?"

Probing Directions:
- "After completing this job, how would your life/work change?"
- "If this problem were perfectly solved, what would you do with the time/energy you save?"
- "Is this something you do occasionally or frequently?"

Warning Signals — The user may be describing a "solution" rather than a "job":
- "I need an XX button" → Probe: "What could you accomplish with that button?"
- "I want XX feature" → Probe: "What problem does this feature solve for you?"
```

#### Phase 3: Pain Points & Alternatives (Struggles & Alternatives)

**Goal**: Understand existing solutions and their shortcomings

```
Core Question:
"How are you currently dealing with this problem? Can you walk me through your current workflow?"

Probing Directions:
- "Which part of this process frustrates you the most or wastes the most time?"
- "Have you tried other tools/methods? Why did you eventually give up on them?"
- "If you rated this pain on a scale of 1-10, what score would you give it?"
- "How much money/time do you think this problem is worth spending to solve?"

Alternatives Analysis Table:
| Alternative | What the User Is Doing | What's Frustrating | Switching Cost |
|-------------|----------------------|-------------------|---------------|
| {Option 1} | {Specific approach} | {Pain point} | {High/Medium/Low} |
| {Option 2} | {Specific approach} | {Pain point} | {High/Medium/Low} |
```

#### Phase 4: Social & Emotional Dimensions (Emotional/Social)

**Goal**: Uncover emotional and social motivations beyond functional needs

```
Core Question:
"Beyond completing the task itself, what kind of feeling do you hope to get from this process?"

Probing Directions:
- "When using this product, how would you want others to perceive you? (professional/efficient/cutting-edge)"
- "After solving this problem, what psychological change are you most looking forward to? (peace of mind/confidence/sense of control)"
- "Would you recommend it to colleagues/friends? If so, how would you describe it?"

Emotional Dimension Categories:
- Functional emotions: sense of efficiency, sense of control, certainty
- Social emotions: professional image, team recognition, industry leadership
- Personal emotions: sense of achievement, peace of mind, confidence
```

#### Phase 5: Success Criteria Definition (Success Criteria)

**Goal**: Have the user define what "perfectly completed job" looks like

```
Core Question:
"If this problem were perfectly solved, how would you know? What specific indicators would there be?"

Probing Directions:
- "Can you describe it with numbers? (e.g., reduced from X minutes to Y minutes)"
- "Is there an ideal scenario you dream of?"
- "What's the bottom line? What's the minimum level that would make you feel it's worth using?"
```

---

## Idea Evaluation Matrix

When multiple product ideas or feature directions have been collected, use the following matrix for objective evaluation:

### Four-Dimension Evaluation Model

| Evaluation Dimension | Weight | Scoring Criteria (1-5) |
|---------------------|--------|----------------------|
| **User Value** | 40% | 5=Solves a core pain point, 3=Helpful but not essential, 1=Nice-to-have |
| **Market Size** | 20% | 5=Millions of users, 3=Thousands in a vertical, 1=Extremely niche |
| **Technical Feasibility** | 25% | 5=Team has experience and can deliver quickly, 3=Requires learning but manageable, 1=Extremely high technical risk |
| **Competitive Moat** | 15% | 5=Strong differentiated moat, 3=Some differentiation but can be replicated, 1=No differentiation |

### Evaluation Table Template

```markdown
## Idea Evaluation Matrix

| Idea | User Value (40%) | Market Size (20%) | Technical Feasibility (25%) | Competitive Moat (15%) | Total | Rank |
|------|:---:|:---:|:---:|:---:|:---:|:---:|
| {Idea A} | 4 (1.6) | 3 (0.6) | 5 (1.25) | 3 (0.45) | 3.90 | 1 |
| {Idea B} | 5 (2.0) | 2 (0.4) | 2 (0.50) | 4 (0.60) | 3.50 | 2 |
| {Idea C} | 3 (1.2) | 4 (0.8) | 4 (1.00) | 2 (0.30) | 3.30 | 3 |
```

### Quick Elimination Rules

- User Value < 3 → Eliminate immediately (not solving a real problem)
- Technical Feasibility = 1 → Shelve for now (wait for technology maturity or team capability improvement)
- Total Score < 2.5 → Eliminate
- Total Score > 3.5 → Worth exploring further

---

## JTBD Output Summary Template

After completing all 5 interview phases, use the following template to summarize findings:

```markdown
## JTBD Exploration Summary

### Core Job Statement
When I [{situation}], I want to [{job}], so that I can [{desired outcome}].

### Forces Diagram
Forces driving the user to change:
- "Push" (Push): {Dissatisfaction with the status quo} — Intensity: ★★★★☆
- "Pull" (Pull): {Expectation for a new solution} — Intensity: ★★★★★

Forces hindering the user from changing:
- "Inertia" (Habit): {Dependence on existing habits} — Intensity: ★★★☆☆
- "Anxiety" (Anxiety): {Concerns about a new solution} — Intensity: ★★☆☆☆

### Key Findings
1. {Most important user insight}
2. {Second most important finding}
3. {Unexpected finding}
```
