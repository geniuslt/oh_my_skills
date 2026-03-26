---
name: oms-prompt-engineering
description: Specializes in writing, optimizing, and refactoring Prompts for various LLMs. Activated when generating complex instructions or building LLM-based workflows. Handles System Prompt design, Few-Shot arrangement, CoT (Chain of Thought) guidance, and multi-model adaptation. Activated when users need to write Prompts, optimize prompts, refactor instructions, design System Prompts, build Agent prompts, make AI output in specific formats, improve LLM output quality, or mention prompt, system prompt, few-shot, chain of thought, CoT, instruction engineering.
globs: ["prompt*.md", "rules/*.md", ".github/copilot-instructions.md", ".cursorrules", "CLAUDE.md", ".claude/**/*.md"]
---

# Skill: oms-prompt-engineering (Prompt Engineering)

Helps Agents write high-quality, controllable, low-hallucination Prompts for themselves or other AI systems. Whether generating a System Prompt or a single-turn User Prompt, follow the methodology provided by this Skill to ensure model output meets expectations.

> **Core Principle**: Show, don't just tell — a good example is worth ten paragraphs of description.

---

## Technical Stack & Constraints

- **Framework/Library Version**: General LLM best practices (Markdown, XML structured tags)
- **Mandatory Requirements**:
  1. Must provide `<example>` or Few-Shot examples to demonstrate expected output format.
  2. Constraints and negative instructions must be explicit and specific (avoid vague expressions like "don't ramble").
  3. Complex tasks must include Chain of Thought guidance.

---

## Advanced Reference Quick Lookup

Detailed example libraries and guides are available in the `references/` directory. Read the corresponding file when executing the relevant step.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Few-Shot Example Library | `references/few-shot-examples.md` | When writing Few-Shot examples in Step 5 |
| Prompt Evaluation Framework | `references/evaluation-framework.md` | When evaluating and iterating on Prompt quality |
| Multi-Model Adaptation Guide | `references/multi-model-guide.md` | When adjusting Prompts for different LLMs |

---

## Execution Steps

### Step 1: Role Setting (Role-playing)

Assign the model a specific expert identity. Identity setting activates the model's domain expertise and unifies the response tone.

**Instruction Generation Tip**: Guide the determination of role background, domain expertise, years of experience, and tone.

```
Example: You are a senior frontend architect with 10 years of experience, expert in React and performance optimization.
Your responses should be professional, rigorous, and always focused on code maintainability.
```

### Step 2: Task Definition & Context (Task & Context)

Clearly and unambiguously describe the task the model needs to complete, and provide necessary context.

- **Objective**: Clearly state what the final deliverable is
- **Context**: Provide constraints, historical information, or terminology explanations relevant to the task

> **Principle**: Do not assume the model knows anything not written in the Prompt.

### Step 3: Chain of Thought Design (Chain of Thought)

For complex logic, analysis, or decision tasks, require the model to show its reasoning process rather than jumping to conclusions.

**Instruction Patterns**:
- Simple CoT: `Think step-by-step`
- Structured CoT: Define the thinking steps framework directly

```
1. First, analyze the sentiment in the input text.
2. Then, list 3 key sentences supporting that sentiment.
3. Finally, provide an overall response strategy.
```

### Step 4: Structured Output & Constraints (Format & Constraints)

Ensure model output is parseable by downstream processes through explicit structure and constraints.

- **Output Format**: Provide a clear format declaration (JSON / XML / Markdown table)
- **Positive Constraints**: Prioritize stating "what to do"
- **Negative Constraints**: Clearly state "what not to do", but avoid excess (over-constraining degrades model performance)

### Step 5: Few-Shot Prompting

For tasks with strict format requirements or styles that are difficult to describe precisely in words, provide 1-3 complete input-output comparison examples.

**Key Points for Writing Few-Shot**:
1. Number of examples: 1 for simple tasks, 2-3 for complex tasks
2. Examples should be representative, covering common and edge cases
3. Include both positive and negative examples (annotate why they are negative)

For more Few-Shot writing patterns, see `references/few-shot-examples.md`.

---

## Prompt Output Template

After collecting and confirming information, use the following comprehensive template to output the final Prompt:

```markdown
# [Role or Goal Name] Prompt Template

## Role & Persona
You are...

## Context
The current situation is...

## Objective
Your task is...

## Instructions / Steps (Chain of Thought)
1. First...
2. Then...
3. Finally...

## Constraints (Limitations & Hallucination Prevention)
- Must follow...
- Never...
- If encountering [exceptional situation], please...

## Output Format
Please output in the following {JSON/Markdown} format:
...

## Examples (Reference Samples)
...
```

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Writing a System Prompt for a code review Agent

```xml
<instruction>
You are a senior code review expert. Please review the following code and output issues categorized by severity.
Your output must strictly follow the JSON format below and must not include any extra Markdown or preamble.
</instruction>

<output_format>
{
  "issues": [
    {"severity": "error|warning|info", "line": number, "rule": "rule name", "message": "description", "fix": "fix suggestion"}
  ],
  "summary": {"errors": number, "warnings": number, "score": "A/B/C/D"}
}
</output_format>

<example>
Input: function add(a, b) { return a + b; }
Output: {"issues": [], "summary": {"errors": 0, "warnings": 0, "score": "A"}}
</example>
```

**Analysis**: Clear role, output format isolated with XML tags, complete JSON Schema and example provided.

### Negative Example (Don't)

```
Just review my code, skip the fluff, give me json.
```

**Analysis**: Too colloquial, no precise format example or reinforcement tag isolation, model doesn't know which fields the JSON should contain, output is likely to go off track.

---

## Notes

- **Avoid verbosity**: A Prompt is not an essay; every sentence must have a substantive constraining effect on the output.
- **Defensive thinking**: Consider the possibility of model hallucination and restate key constraints at the end of the Prompt.
- **Over-constraint backlash**: Too many negative constraints may degrade model performance; prioritize positive instructions.
- **Version iteration**: Remind users that Prompt engineering is an iterative process that requires continuous adjustment based on bad cases.
- **Avoid overcomplication**: Simple tasks don't need CoT or Few-Shot; just describe the goal clearly.

---

## References

- [Anthropic Claude Prompt Engineering](https://docs.anthropic.com/en/docs/prompt-engineering)
- [OpenAI Prompt Engineering Guide](https://platform.openai.com/docs/guides/prompt-engineering)
