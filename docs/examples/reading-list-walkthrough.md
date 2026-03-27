# Solo Project End-to-End Example: Personal Reading List

## Overview
This example walks through a common solo developer need — a "personal reading list" app: track books to read, currently reading, and finished, with short notes. The goal is not to teach you how to build a complete product, but to show first-time visitors how this Skill system chains "idea → requirements → project management → development → testing → launch" into a reusable pipeline in about 30 minutes. Recommended reading order: start with `README.md`'s `Quick Start`, then enter this page from the `Example` link, and refer back to individual Skills as needed.

## Phase 1: Idea Conception
- Skill: `plugins/agile-management/skills/discovery-conceive/SKILL.md`
- Input: A one-line idea, e.g., "I want to build a small tool to manage my reading list"
- Key output:
  ```text
  PR/FAQ Draft
  - What is the problem
  - Who will use it
  - What is the key Job
  - Current assumptions and risks
  ```
- Output / Next step: A structured vision document, serving as input for the next phase

## Phase 2: Product Blueprint
- Skill: `plugins/agile-management/skills/discovery-blueprint/SKILL.md`
- Input: Vision document from Phase 1
- Key output:
  ```text
  Lean PRD
  - User Story Map
  - MoSCoW priorities
  - MVP scope
  - TASK_BOARD draft
  ```
- Output / Next step: Converge the vague vision into executable requirements and task sequence

## Phase 3: Technical Architecture
- Skill: `plugins/agile-management/skills/discovery-architecture/SKILL.md`
- Input: Lean PRD from Phase 2
- Key output:
  ```text
  Architecture Draft
  - Data model sketch
  - Module topology
  - Core API contracts
  - Directory responsibility boundaries
  ```
- Output / Next step: A clear enough architecture outline to guide task dispatch and constrain implementation boundaries

## Phase 4: Task Dispatch
- Skill: `plugins/agile-management/skills/orch-dispatch/SKILL.md`
- Input: Prioritized TASK_BOARD items
- Key output:
  ```text
  Inbox Briefing
  - Task objective
  - Acceptance criteria
  - Test requirements
  - Handoff constraints
  ```
- Output / Next step: Break tasks into executable work orders and assign to corresponding roles

## Phase 5: Development
- Skills:
  - `plugins/tech-stacks/skills/flutter-development/SKILL.md`
  - `plugins/tech-stacks/skills/ios-development/SKILL.md`
  - `plugins/tech-stacks/skills/miniprogram-development/SKILL.md`
  - `plugins/tech-stacks/skills/unity-development/SKILL.md`
  - `plugins/dev-practices/skills/coding-standards/SKILL.md`
  - `plugins/dev-practices/skills/git-workflow/SKILL.md`
- Input: Specific development tasks from the Inbox briefing
- Key output:
  ```text
  Development Package
  - Pick a tech stack Skill as the implementation anchor
  - Use coding-standards for consistent naming, structure, and error handling
  - Use git-workflow to standardize branches, commits, and PR narratives
  - Produce traceable, small-step code changes
  ```
- Output / Next step: Code commits that meet constraints, providing checkable artifacts for the verification phase

## Phase 6: Task Verification
- Skill: `plugins/agile-management/skills/orch-verify/SKILL.md`
- Input: Code commits, Inbox acceptance criteria, related test results
- Key output:
  ```text
  Verification Record
  - PASS / FAIL / BLOCKED verdict
  - Evidence and issue list
  - TASK_BOARD status update
  ```
- Output / Next step: Confirm whether the delivery passes; if not, explicitly carry issues back to the development phase

## Phase 7: Sprint Iteration
- Skill: `plugins/agile-management/skills/orch-sprint-start/SKILL.md`
- Input: Current Sprint's TASK_BOARD status
- Key output:
  ```text
  Sprint Closeout Package
  - Archive completed tasks
  - Carry over incomplete tasks
  - Starting context for the new Sprint
  ```
- Output / Next step: Complete a full cycle, enter the next iteration or new task dispatch

## Recap
This walkthrough covers 12 Skill entry points: `discovery-conceive`, `discovery-blueprint`, `discovery-architecture`, `orch-dispatch`, 4 optional tech stack Skills, `coding-standards`, `git-workflow`, `orch-verify`, and `orch-sprint-start`. Its value lies in connecting the most fragile links in a solo project, so readers know at each phase: who handles it, what goes in, what comes out, and where to go next. After reading, if you want to dive deeper into any phase, the most natural next step is to open the corresponding `SKILL.md` rather than jumping to a full implementation.
