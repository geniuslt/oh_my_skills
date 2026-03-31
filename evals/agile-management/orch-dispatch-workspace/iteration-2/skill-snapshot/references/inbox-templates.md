# Inbox Brief Template Library

This file is reference material for the `oms-orch-dispatch` Skill, containing Inbox brief templates for different task types. Select the corresponding template based on task type when dispatching tasks.

---

## 1. Code Development Task Template

Applicable to tasks requiring code writing or modification (e.g., API development, page development, component development).

```markdown
---
oms:status: IN_PROGRESS
---

# [{role_name}] {Task_ID}: {Task_Name}

> **Priority:** {P0/P1/P2}
> **Prerequisites:** {prerequisite_task_ID} ✅ / None
> **Dispatch Time:** {today's date}

---

## Task Objective
{Describe what needs to be implemented in 2-4 sentences, including business context}

## Existing Code (Do Not Modify, Read-Only Reference)
### {file_path}
- {Brief description of current state and key interfaces}

## Backend API / Interface Contracts
### {Interface Name}
{HTTP Method} {Path}
Body: {Request body structure}
Response: {Response structure}

## Files to Create / Modify
### {file_path} (New/Modify)
{Describe what the file should implement, including key class/function signatures}

## Test Requirements
- Create >= {N} tests under `{test_directory}/`
- Coverage: {List core paths that must be covered}
- Edge cases: {List boundary conditions to test}

## Guidelines to Follow
Before starting to code, **make sure to use your tools to read** the following relevant guidelines:
- `skills/dev-practices/coding-standards/SKILL.md` (Required: general code guidelines)
- `skills/dev-practices/git-workflow/SKILL.md` (Required: Git commit and branch guidelines)
- `skills/tech-stacks/{relevant_stack}/SKILL.md` (If applicable to the current task)

## Acceptance Criteria (AC)
- [ ] {Quantifiable acceptance condition 1}
- [ ] {Quantifiable acceptance condition 2}
- [ ] All tests pass
- [ ] Code conforms to coding-standards guidelines

## Notes
1. {Important constraints — technical limitations or performance requirements}
2. **Do not modify** `{other Agent's working directory}`
3. {Data security considerations}
```

---

## 2. Skill Development/Upgrade Task Template

Applicable to Skill creation or upgrade tasks within the Oh My Skills repository itself.

```markdown
---
oms:status: IN_PROGRESS
---

# [{role_name}] {Task_ID}: {Task_Name}

> **Priority:** {P0/P1/P2}
> **Prerequisites:** {prerequisite_task_ID} ✅ / None
> **Dispatch Time:** {today's date}

---

## Task Objective
{Describe the Skill upgrade/creation goal and expected benefits in 2-4 sentences}

### Upgrade Target List (If Applicable)
| # | Skill | Path | Current Lines | Upgrade Focus |
|---|-------|------|---------------|---------------|
| 1 | `{skill-name}` | `{path}` | {N} lines | {Specific upgrade content} |

## Existing Code (Do Not Modify, Read-Only Reference)
### `~/.claude/skills/skill-creator/SKILL.md`
- Anthropic's official Skill-Creator complete workflow, **must be read in full**

### Already-Upgraded Benchmark Skills (Follow Their Upgrade Patterns)
- `{benchmark_path_1}` + `references/`
- `{benchmark_path_2}` + `references/`

## Backend API / Interface Contracts
Not applicable

## Files to Create / Modify
### Files to Modify/Create for Each Skill
1. **Modify `SKILL.md`** — Optimize Description trigger keywords, enhance execution step guidance depth, add Few-Shot positive and negative examples
2. **Create `references/` directory** — Split detailed templates and examples following Progressive Disclosure

## Test Requirements
For each Skill, execute:
1. Create >= 2 test cases (Eval scenarios)
2. Create 20 trigger eval queries (10 positive + 10 negative)

## Guidelines to Follow
Before starting to code, **make sure to use your tools to read** the following relevant guidelines:
- `skills/dev-practices/coding-standards/SKILL.md` (Required: general code guidelines)
- `skills/dev-practices/git-workflow/SKILL.md` (Required: Git commit and branch guidelines)
- `~/.claude/skills/skill-creator/SKILL.md` (**Required** — Skill-Creator's complete improvement workflow)

## Acceptance Criteria (AC)
- [ ] All {N} Skills have completed the upgrade cycle
- [ ] Each Skill has a `references/` directory containing detailed templates and examples
- [ ] Each Skill's SKILL.md < 300 lines
- [ ] Each Skill has positive and negative Few-Shot examples
- [ ] Git commits follow Conventional Commits format

## Notes
1. **Must first read the Skill-Creator workflow in full** to understand the improvement process
2. **Do not modify** already-upgraded benchmark Skills
3. **Do not modify** `.agents/profiles/` or other Agents' working directories
4. Keep each Skill's core design philosophy unchanged; focus on adding depth and templates
```

---

## 3. Documentation/Planning Task Template

Applicable to pure documentation output tasks such as PRD writing, architecture design, and research reports.

```markdown
---
oms:status: IN_PROGRESS
---

# [{role_name}] {Task_ID}: {Task_Name}

> **Priority:** {P0/P1/P2}
> **Prerequisites:** {prerequisite_task_ID} ✅ / None
> **Dispatch Time:** {today's date}

---

## Task Objective
{Describe the documentation output goal and target audience in 2-4 sentences}

## Existing Code (Do Not Modify, Read-Only Reference)
### {reference_document_path}
- {Brief description of current state and referenceable content}

## Backend API / Interface Contracts
Not applicable (or list interfaces that need to be documented)

## Files to Create / Modify
### `docs/{directory}/{filename}.md` (New/Modify)
{Describe the core content structure the document should contain}

## Test Requirements
- Document structural completeness self-check
- Cross-reference consistency check

## Guidelines to Follow
Before starting to code, **make sure to use your tools to read** the following relevant guidelines:
- `skills/dev-practices/coding-standards/SKILL.md` (Required: general code guidelines)
- `skills/dev-practices/git-workflow/SKILL.md` (Required: Git commit and branch guidelines)

## Acceptance Criteria (AC)
- [ ] {Document covers all necessary sections}
- [ ] {Terminology and formatting are consistent}
- [ ] Git commits follow Conventional Commits format

## Notes
1. {Incremental principle — do not overwrite existing documents}
2. **Do not modify** `{other Agent's working directory}`
```

---

## 4. Infrastructure/Tooling Task Template

Applicable to infrastructure tasks such as script writing, CI/CD configuration, and build systems.

```markdown
---
oms:status: IN_PROGRESS
---

# [{role_name}] {Task_ID}: {Task_Name}

> **Priority:** {P0/P1/P2}
> **Prerequisites:** {prerequisite_task_ID} ✅ / None
> **Dispatch Time:** {today's date}

---

## Task Objective
{Describe the problem the tool/infrastructure aims to solve in 2-4 sentences}

## Existing Code (Do Not Modify, Read-Only Reference)
### {existing_script/config_path}
- {Brief description of current state and interfaces to maintain compatibility with}

## Backend API / Interface Contracts
Not applicable

## Files to Create / Modify
### {script/config_path} (New/Modify)
{Describe the file's input, output, and core logic}

## Test Requirements
- Verify the script runs correctly on {platform}
- Test {N} edge case scenarios (empty input, repeated runs, nonexistent paths, etc.)

## Guidelines to Follow
Before starting to code, **make sure to use your tools to read** the following relevant guidelines:
- `skills/dev-practices/coding-standards/SKILL.md` (Required: general code guidelines)
- `skills/dev-practices/git-workflow/SKILL.md` (Required: Git commit and branch guidelines)

## Acceptance Criteria (AC)
- [ ] {Script runs successfully on the target platform}
- [ ] {Idempotency — repeated runs produce no side effects}
- [ ] {Backward compatibility — does not break existing behavior}

## Notes
1. {Cross-platform compatibility requirements}
2. {Security — do not hardcode credentials}
3. **Do not modify** `{other Agent's working directory}`
```
