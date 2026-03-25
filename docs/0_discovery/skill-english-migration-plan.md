# Skill English Migration Plan

## Goal

Migrate all SKILL.md files from Chinese to English to maximize global accessibility and LLM comprehension accuracy, while maintaining full functionality for Chinese-speaking users.

## Why English

1. **LLM comprehension**: English prompts are processed more precisely by Claude and other LLMs
2. **Trigger reliability**: English skills trigger equally well from Chinese user prompts (confirmed by real usage)
3. **Global reach**: English skills are accessible to the entire open-source community
4. **Consistency**: Anthropic's official skill-creator produces English skills by default

## Migration Scope

### 22 SKILL.md files to migrate

**Priority 1 — Eval-Verified (7 skills, migrate first)**
These have evaluation data so we can re-verify after migration:

| Skill | Assertions | Current Pass Rate |
|---|---|---|
| discovery-conceive | 18 | 100% |
| discovery-blueprint | 21 | 100% |
| discovery-architecture | 25 | 100% |
| orch-dispatch | 20 | 100% |
| orch-verify | 22 | 100% |
| orch-sprint-start | 20 | 100% |
| orch-status | 19 | 100% |

**Priority 2 — Scenario-Tested / Eval-Ready (6 skills)**
- prompt-engineering, supabase-patterns, vue-element-plus (Scenario-Tested)
- unity-development, add-role, discovery-architecture-web/game/mobile (Eval-Ready / Structured but related)

**Priority 3 — Structured (9 skills)**
- coding-standards, git-workflow, session-handoff, orch-init
- flutter-development, ios-development, miniprogram-development

## What Changes Per Skill

For each SKILL.md:

1. **Frontmatter** — `description` field → English (this is the trigger mechanism)
2. **Body instructions** — All Chinese instructions → English
3. **Examples** — Code examples stay as-is; Chinese example text in Do/Don't patterns → English
4. **references/*.md** — All reference files → English
5. **evals/evals.json** — `prompt` and `expected_output` fields → English (for re-evaluation consistency)

## What Does NOT Change

- File names and directory structure (no rename)
- Frontmatter `name` field (already English: `oms-discovery-conceive`)
- Frontmatter `globs` field (already file patterns)
- Code snippets within skills (language-agnostic)
- Evaluation workspace artifacts (historical records, keep as-is)
- README Skill Index links (paths unchanged)

## Migration Strategy

### Per-Skill Workflow

1. Read current Chinese SKILL.md + references
2. Translate to English, preserving structure and intent
3. Run existing evals against the English version (for Eval-Verified skills)
4. Compare pass rates — should remain 100%
5. If regression: investigate and fix before proceeding
6. Update README Language column: `ZH` → `EN`

### Batch Size

Migrate in batches of 3-4 skills to keep changes reviewable:

- Batch 1: conceive, blueprint, architecture (discovery chain)
- Batch 2: orch-dispatch, orch-verify, orch-status, orch-sprint-start (orch chain)
- Batch 3: prompt-engineering, coding-standards, git-workflow, session-handoff (dev-practices)
- Batch 4: orch-init, add-role (scaffold)
- Batch 5: vue-element-plus, supabase-patterns, unity-development (tech-stacks)
- Batch 6: flutter, ios, miniprogram, architecture-web/game/mobile (remaining)

### Timing

Best done **together with Plugin Market restructuring** (Phase 1 of plugin-market-restructure-plan.md). When copying skills into the new `plugins/` structure, translate at the same time. This avoids doing the file move twice.

## Verification Plan

For Eval-Verified skills:
- Re-run all 21 evals (3 per skill × 7 skills) after translation
- Target: maintain 100% with_skill pass rate
- If any assertion fails, it likely means a translation nuance was lost — fix the English version

For non-verified skills:
- Manual review of the translation quality
- Spot-check trigger reliability with Chinese prompts

## Risk Assessment

| Risk | Likelihood | Mitigation |
|---|---|---|
| Eval regression after translation | Low | Re-run evals; fix before merging |
| Chinese trigger degradation | Very Low | Claude handles cross-language triggering well; test with Chinese prompts |
| Translation loses domain nuance | Medium | Translate carefully; preserve methodology terms (JTBD, MoSCoW, WBS) |
| Large diff noise in PR | Medium | Batch by logical groups; use separate PRs per batch |
