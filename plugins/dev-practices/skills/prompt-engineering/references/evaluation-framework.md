# Prompt Evaluation Framework

This file is a reference for the `oms-prompt-engineering` Skill, providing systematic Prompt quality evaluation methods and iterative improvement processes.

---

## Evaluation Dimensions

### 1. Format Compliance

Evaluates whether model output strictly follows the format specified in the Prompt.

| Grade | Definition | Score |
|-------|-----------|-------|
| A | 100% compliant with specified format, directly parseable by programs | 10 |
| B | Format mostly correct, minor deviations (e.g., extra blank lines) | 7 |
| C | Format partially correct, requires manual adjustment to use | 4 |
| D | Format completely non-compliant | 0 |

**Checkpoints**:
- Can the JSON be directly `JSON.parse()`d
- Are all required fields present
- Are data types correct (string/number/boolean)
- Does it contain extra content prohibited by instructions

### 2. Content Accuracy

Evaluates the factual accuracy and logical correctness of the output.

| Grade | Definition | Score |
|-------|-----------|-------|
| A | Factually accurate, logically rigorous, no hallucinations | 10 |
| B | Mostly accurate, minor imprecise expressions | 7 |
| C | Contains obvious factual errors or logical gaps | 4 |
| D | Extensive hallucinations or completely wrong | 0 |

### 3. Instruction Following

Evaluates whether the model fully followed all constraints in the Prompt.

| Grade | Definition | Score |
|-------|-----------|-------|
| A | Followed all positive and negative constraints | 10 |
| B | Followed most constraints, missed 1 minor constraint | 7 |
| C | Missed important constraints | 4 |
| D | Most constraints not followed | 0 |

### 4. Robustness

Evaluates the Prompt's stability across different inputs.

| Grade | Definition | Score |
|-------|-----------|-------|
| A | All test inputs (including edge and adversarial) work correctly | 10 |
| B | Common inputs work fine, minor deviations on edge cases | 7 |
| C | Only normal inputs work, edge cases largely fail | 4 |
| D | Unstable even with normal inputs | 0 |

---

## Evaluation Process

### Phase 1: Basic Testing (Required)

```
1. Prepare 3 sets of test inputs:
   - Normal input (typical common use case)
   - Edge input (empty values, very long text, special characters)
   - Adversarial input (attempts to make the model violate constraints)

2. Run the Prompt and record outputs

3. Score each output across 4 dimensions

4. Calculate composite score: (Format + Content + Instruction + Robustness) / 4
```

### Phase 2: Iterative Optimization

```
For dimensions scoring < 7, fix in the following priority order:

1. Format issues -> Add more explicit output_format declarations + additional examples
2. Content issues -> Add CoT guidance + supplement domain knowledge in Context
3. Instruction issues -> Move missed constraints to the end of the Prompt for restatement
4. Robustness issues -> Add Few-Shot examples for edge cases
```

### Phase 3: Regression Verification

```
After modifying the Prompt, you must:
1. Re-run all Phase 1 test cases
2. Confirm modifications did not cause regression in other dimensions
3. Add targeted tests for the fixed issues
```

---

## Evaluation Record Template

```markdown
## Prompt Evaluation Report

**Prompt Name**: {name}
**Evaluation Date**: {date}
**Model**: {Claude 3.5 Sonnet / GPT-4o / etc.}

### Test Cases

| # | Input Type | Input Summary | Format | Content | Instruction | Robustness | Composite |
|---|-----------|---------------|--------|---------|-------------|-----------|-----------|
| 1 | Normal | {summary} | A/10 | A/10 | A/10 | - | 10.0 |
| 2 | Edge | {summary} | B/7 | A/10 | A/10 | B/7 | 8.5 |
| 3 | Adversarial | {summary} | A/10 | B/7 | C/4 | C/4 | 6.3 |

### Composite Score: {average}

### Issues Found
1. {issue description}

### Improvement Actions
1. {specific modification}

### Regression Verification
- [ ] All tests pass after modification
```

---

## Bad Case Analysis Template

When a Prompt produces a bad case, use the following template for analysis:

```markdown
## Bad Case Analysis

**Input**: {input that triggered the issue}
**Expected Output**: {what was expected}
**Actual Output**: {what the model actually output}

### Root Cause Analysis
- [ ] Prompt lacks constraints for this scenario
- [ ] Few-Shot examples don't cover this type
- [ ] Insufficient CoT guidance, model skipped critical reasoning
- [ ] Model capability limitation (this model cannot handle this type of task)
- [ ] Input exceeds the Prompt's designed coverage

### Fix Proposal
{how to specifically modify the Prompt}

### Fix Verification
{re-run the input after modification to confirm it's fixed}
```
