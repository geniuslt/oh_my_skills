# Skill Quality Signals

This repository presents Skill quality using a "transparent evidence model" rather than a "wall of green badges."

The goal is simple: let first-time visitors quickly assess how much evidence backs a given Skill, rather than having to take the author's word for it.

## Public Quality Tiers

The repository homepage and Skill index use four progressive quality tiers:

- `Structured`
  The Skill has a well-formed `SKILL.md` with at least basic frontmatter and a body description.
- `Scenario-Tested`
  The Skill additionally provides a `TEST_SCENARIOS.md` with at least one reusable test scenario.
- `Eval-Ready`
  The Skill has evaluation specifications (e.g., `evals/`) and is ready to enter a formal evaluation process.
- `Eval-Verified`
  The repository contains real evaluation result artifacts, such as `benchmark.json`, `grading.json`, `timing.json`, or `feedback.json`.

These four tiers are progressive, not subjective scores:

- `Structured` does not mean "low quality" — it only means the publicly available evidence is at the structural level.
- `Scenario-Tested` does not mean "perfect" — it only means there is one more layer of reusable scenarios beyond pure structural description.
- `Eval-Ready` does not mean "verified" — it only means the Skill is ready to enter formal evaluation.
- `Eval-Verified` does not mean "officially certified" — it only means real evaluation artifacts are preserved in the repository.

## Evidence Rules

Quality display is derived from file structure as much as possible:

- `Language`
  - `ZH`: Primarily in Chinese
  - `EN`: Primarily in English
  - `Bilingual`: Explicitly maintains both Chinese and English content
- `Quality`
  - Automatically determined based on the presence of `SKILL.md`, `TEST_SCENARIOS.md`, `evals/evals.json`, and real result artifacts
- `Evidence`
  - Displayed using evidence type labels rather than exposing internal file names
  - `Scenarios`: Test scenario file (`TEST_SCENARIOS.md`)
  - `Eval Spec`: Evaluation specification (`evals/evals.json`, following the Skill-Creator standard schema with prompt, expected_output, and assertions)
  - `Review`: Human review or static assessment notes
  - `Verified Report`: Real evaluation result artifacts following the Skill-Creator standard format:
    - `benchmark.json`: Aggregated comparison data (with_skill vs without_skill pass_rate, time, tokens)
    - `grading.json`: Per-assertion `text`/`passed`/`evidence` verdicts
    - `timing.json`: Token consumption and timing
    - `feedback.json`: Human review feedback (optional)

This model deliberately avoids:

- Subjective "five-star ratings"
- Vague claims like "expert-level" or "production-ready"
- "Officially certified" language without supporting evidence

## Why This Model

Two reasons:

1. The repository already has structure validation, test scenarios, and some evaluation artifacts, but coverage is still growing. A uniform badge wall would easily over-promise.
2. What external users actually need is not pretty labels, but the ability to judge: "Is this Skill structurally complete, scenario-tested, evaluation-ready, or already verified with real results?"

Therefore, the homepage prioritizes displaying:

- Total Skill count
- `TEST_SCENARIOS.md` coverage
- `Eval-Ready` coverage
- `Eval-Verified` coverage

## Anthropic Alignment

The Skill design and quality presentation in this repository references Anthropic's publicly available documentation related to Claude usage:

- [Prompt engineering overview](https://docs.anthropic.com/en/docs/prompt-engineering)
- [Use XML tags](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/use-xml-tags)
- [Use examples (multishot prompting)](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/multishot-prompting)
- [Define your success criteria](https://docs.anthropic.com/en/docs/test-and-evaluate/define-success)
- [Create strong empirical evaluations](https://docs.anthropic.com/en/docs/build-with-claude/develop-tests)
- [Manage Claude's memory](https://docs.anthropic.com/en/docs/claude-code/memory)

Recommended external phrasing:

- "Skill design follows Anthropic's public best practices"
- "Evaluation methodology follows Anthropic's public documentation"

Avoid misleading statements such as:

- "Anthropic certified"
- "Officially certified by Claude"
- "Official Anthropic Skill standard"
- "Endorsed by Anthropic"

## Maintenance Notes

To improve the public credibility of a Skill, the recommended priority order is:

1. Add `TEST_SCENARIOS.md` first
2. Then add `evals/`
3. Then add a real `Verified Report`
4. Optionally add a human walkthrough or benchmark summary

This ensures the repository's quality signals always stay aligned with real evidence.
