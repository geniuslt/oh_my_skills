# PR/FAQ Vision Document Template & Example

This file is a reference resource for the `oms-discovery-conceive` Skill, loaded during Step 3 (Draft the Amazon PR/FAQ Vision Document).

---

## PR/FAQ Methodology Background

**Working Backwards** is Amazon's core product methodology: **Write the future press release first, then work backwards to determine what needs to be done now.**

Core value:
1. Forces you to think from the user's perspective, not the technical perspective
2. "Rehearsing the future" reveals fuzzy areas in current thinking
3. The FAQ section surfaces risks and challenges early

---

## Complete PR/FAQ Template

### New Project Template

File path: `docs/0_discovery/vision_{project_name}.md`

```markdown
# [Project Name] Vision: PR/FAQ

> **Status:** Draft / Confirmed
> **Date:** {date}
> **Author:** {Researcher / PM}

---

## Press Release (Future Product Launch Press Release)

**[Headline]**
{Summarize the product and its core benefit in one sentence. Format: [Product Name] + [Verb] + [Core Value]}
Example: "OhMySkills Launches Intelligent Planning Flow, Ensuring AI Development Never Oversteps Again"

**[Sub-Headline]**
{Supplement with target audience and the core pain point being solved, no more than one sentence}
Example: "For full-stack engineers using AI-assisted development, ending requirements gaps and task chaos"

**[Date & Location]**
{Expected future release date} | {Release channel/platform}

**[Summary]**
{2-3 sentence summary of what the product is and its primary benefit. Assume the reader only reads this section.}

Key points:
- First sentence: What the product is
- Second sentence: What problem it solves
- Third sentence: What core benefit it delivers

**[Problem]**
{Describe the problem users currently face and the pain points of existing solutions}

Writing tips:
- Quantify pain points with specific numbers (e.g., "wastes X hours per month")
- Describe user frustration (connect to the emotional dimension)
- Mention existing alternatives and their shortcomings

**[Solution]**
{Describe how the product elegantly solves the problem}

Writing tips:
- Tie back to JTBD — explain how the product completes the job the user "hired" it for
- Highlight differentiation — why it's better than existing solutions
- Keep it concise — avoid technical implementation details

**[Leader Quote]**
{A statement from the project leader expressing the vision and expectations}

Format: "{Quote content}" — {Name}, {Title}

**[How it Works]**
{In very simple language, describe a typical scenario where a user achieves success through a few interactions}

Format:
1. User performs {action 1}
2. System responds with {result 1}
3. User gains {value}

**[Customer Quote]**
{A fictional quote from a typical user reflecting the emotional/social value they gained}

Format: "{Quote content}" — {Fictional user name}, {Identity description}

**[Call to Action]**
{Guide the reader on where to experience or learn more}

---

## FAQ (Frequently Asked Questions)

### External FAQ

1. **Q: Is this product right for me?**
   A: {Answer audience positioning, clearly define who it's for and who it's not for}

2. **Q: How is it different from [competitor/alternative] on the market?**
   A: {Answer with core differentiators; a comparison table works best}

3. **Q: Is there a steep learning curve? What prerequisites are needed?**
   A: {Answer onboarding difficulty and prerequisites}

4. **Q: [Challenging question users might ask]?**
   A: {Provide a reassuring answer}

### Internal FAQ

1. **Q: What are the biggest technical challenges and risks?**
   A: {Candidly address technical difficulties or resource constraints}

2. **Q: How do we know we've succeeded? (Core metrics)**
   A: {List 2-3 quantifiable success criteria}

3. **Q: What are we explicitly "not doing"? (Scope boundaries)**
   A: {List excluded requirements}

4. **Q: What's the expected timeline and resource investment?**
   A: {Rough milestones and staffing estimates}
```

### New Feature for Existing Project Template

File path: `docs/0_discovery/vision_feature_{feature_name}.md`

```markdown
# [Feature Name] Feature Vision: PR/FAQ

> **Status:** Draft / Confirmed
> **Date:** {date}
> **Related Project:** {project name}
> **Global Vision:** docs/0_discovery/vision_{project_name}.md

---

## Press Release (Feature Launch Press Release)

**[Headline]**: {Project Name} Adds {Feature Name}, {One-Sentence Core Value}
**[Summary]**: {2 sentences explaining what the feature is and why it's being built}
**[Problem]**: {New pain points users encounter when using the existing product}
**[Solution]**: {How the new feature solves this pain point}
**[How it Works]**: {Brief usage flow description}

---

## FAQ

### External FAQ
1. **Q: How does this feature relate to the existing {certain functionality}?**
   A: {Explain feature positioning and its relationship to existing functionality}

### Internal FAQ
1. **Q: Will this feature affect existing functionality?**
   A: {Assess compatibility and scope of impact}

2. **Q: Why build this now instead of {other feature}?**
   A: {Explain the rationale behind the prioritization decision}
```

---

## Complete PR/FAQ Example

### Example: Team Knowledge Management Tool

```markdown
# TeamBrain Vision: PR/FAQ

> **Status:** Confirmed
> **Date:** 2026-03-13

## Press Release

**[Headline]** TeamBrain Launches Intelligent Knowledge Retrieval Engine, Ensuring Team Knowledge No Longer "Lives Only in Someone's Head"

**[Sub-Headline]** For technical teams of 10-100 people, transforming tacit knowledge scattered across Slack, Notion, and code comments into searchable, traceable team assets

**[Date]** 2026 Q3 | Product Hunt Launch

**[Summary]** TeamBrain is a team knowledge management tool that automatically aggregates decisions and knowledge fragments scattered across chat logs, documents, and code, building a semantically searchable knowledge graph. After adoption, average onboarding time for new members drops from 3 weeks to 3 days.

**[Problem]** In fast-iterating technical teams, critical technical decisions and business context are often scattered across Slack messages, Notion documents, and code comments. When the person who originally made the decision leaves or forgets, that knowledge is permanently lost. New members spend 2-4 weeks repeatedly asking questions during onboarding, and senior members spend 30+ minutes daily answering repetitive "why was it designed this way" questions.

**[Solution]** TeamBrain connects a team's existing tools (Slack, Notion, GitHub), automatically extracting and linking knowledge fragments to build a semantic knowledge graph. Team members can ask questions in natural language, and TeamBrain finds the most relevant historical decisions and context, citing sources and timelines.

**[Leader Quote]** "Every technical team has a 'walking encyclopedia' — that one person who knows everything. What TeamBrain aims to do is turn that person's knowledge into the entire team's asset." — Founder

**[How it Works]**
1. New member searches "Why PostgreSQL instead of MongoDB"
2. TeamBrain returns a summary of the August 2025 Slack discussion + architecture review document link
3. New member understands the complete background of the technology choice in 5 minutes

**[Customer Quote]** "I used to spend half a day each week explaining history to new hires. Now they can just search for it themselves. I can finally focus on writing code." — Xiao Li, Backend Tech Lead

## FAQ

### External FAQ
1. **Q: Which tool integrations are supported?**
   A: MVP supports Slack + Notion + GitHub. Future plans include support for Confluence, Linear, etc.

### Internal FAQ
1. **Q: What's the biggest technical risk?**
   A: Semantic search accuracy. The MVP target is a Top-3 hit rate > 80%.

2. **Q: What are the success metrics?**
   A: Reduce new member onboarding time from 3 weeks to 1 week; reduce daily interruptions for senior members by 50%.

3. **Q: What are we not doing?**
   A: Not building real-time collaborative editing (Notion already does this); not building project management (Linear/Jira already does this).
```

---

## Common PR/FAQ Writing Mistakes

| Mistake | Problem | Correct Approach |
|---------|---------|-----------------|
| Title too technical | "RAG-Based Knowledge Graph System" | Use language users can understand; emphasize value, not technology |
| Summary too long | More than 5 sentences | Keep it to 2-3 sentences; assume the reader only reads this section |
| Problem description too abstract | "Low efficiency" | Use specific numbers and scenarios, e.g., "wastes 40 hours per month" |
| FAQ self-Q&A too soft | "It doesn't really matter" | FAQ should confront tough challenges head-on with convincing answers |
| Skipping Internal FAQ | Only writing External FAQ | Internal FAQ is critical for surfacing risks and aligning the team |
