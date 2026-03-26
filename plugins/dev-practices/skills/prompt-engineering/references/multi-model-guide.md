# Multi-Model Prompt Adaptation Guide

This file is a reference for the `oms-prompt-engineering` Skill, helping adapt Prompts for different LLMs to achieve optimal results.

---

## Model Characteristics Comparison

| Feature | Claude (Anthropic) | GPT-4 (OpenAI) | Gemini (Google) |
|---------|-------------------|----------------|-----------------|
| Structured Tags | XML tags work best | Markdown works best | Both work |
| System Prompt | Highly followed | Highly followed | Moderately followed |
| CoT Trigger | `Think step-by-step` or extended thinking | `Let's think step by step` | `Please analyze step by step` |
| Few-Shot Effectiveness | Excellent (XML-wrapped) | Good | Good |
| JSON Output | Native support, reliable | JSON Mode reliable | Needs emphasis |
| Long Context | 200K tokens | 128K tokens | 1M+ tokens |
| Instruction Following | Very strong | Strong | Moderate |

---

## Claude (Anthropic) Best Practices

### Recommended Tag Format

Claude excels at parsing XML tags, recommended format:

```xml
<role>
You are a senior backend architect.
</role>

<context>
The current project uses a Node.js + PostgreSQL architecture.
</context>

<task>
Please review the following API design proposal.
</task>

<constraints>
- Focus only on architecture-level issues, don't nitpick code style
- Output format should use JSON
</constraints>

<output_format>
{
  "issues": [{"severity": "high|medium|low", "description": "..."}],
  "score": "A|B|C|D"
}
</output_format>

<examples>
<example>
<input>GET /users?page=1</input>
<output>{"issues": [], "score": "A"}</output>
</example>
</examples>
```

### Claude Special Techniques

1. **Response Prefilling**: Writing `{` at the beginning of the assistant message guides Claude to output JSON directly
2. **Role-playing**: Claude responds extremely well to role settings; you can provide very detailed personas
3. **Extended Thinking**: For complex reasoning tasks, enabling extended thinking mode significantly improves results
4. **CLAUDE.md**: Project-level Prompts placed in `CLAUDE.md` are automatically loaded by Claude Code

---

## GPT-4 (OpenAI) Best Practices

### Recommended Format

GPT-4 parses Markdown format best:

```markdown
# System Prompt

## Role
You are a senior backend architect.

## Context
The current project uses a Node.js + PostgreSQL architecture.

## Task
Please review the following API design proposal.

## Constraints
- Focus only on architecture-level issues
- Output format should use JSON

## Output Format
```json
{
  "issues": [{"severity": "high|medium|low", "description": "..."}],
  "score": "A|B|C|D"
}
```

## Examples
**Input:** GET /users?page=1
**Output:** {"issues": [], "score": "A"}
```

### GPT-4 Special Techniques

1. **JSON Mode**: Setting `response_format: { type: "json_object" }` in API calls ensures valid JSON output
2. **Function Calling**: For structured output, Function Calling is more reliable than Prompt constraints
3. **Delimiters**: Use `"""` or `---` to separate different content areas
4. **Custom Instructions**: Use Custom Instructions to set global preferences

---

## Gemini (Google) Best Practices

### Recommended Format

Gemini accepts both Markdown and XML, but requires more explicit instructions:

```markdown
# Instructions

You are a senior backend architect. Please strictly follow the steps below to review the API design proposal.

## Steps
1. Analyze RESTful compliance of the API
2. Check whether error handling is complete
3. Evaluate performance concerns

## Output Requirements
You must output only the following JSON format, do not include any other text:
{"issues": [...], "score": "A/B/C/D"}

## Example
Input: GET /users?page=1
Output: {"issues": [], "score": "A"}

Note: If you cannot determine the score, default to C and explain the reason in issues.
```

### Gemini Special Techniques

1. **Multimodal**: Gemini supports image, video, and audio input; you can ask for analysis of multiple media types in Prompts
2. **Context Window**: Gemini 1.5 Pro supports 1M+ tokens, allowing large amounts of reference documentation
3. **Grounding**: Supports search grounding; you can require responses based on the latest information in Prompts
4. **Repeated Emphasis**: Gemini's constraint adherence can be inconsistent; important constraints should be restated at the end

---

## Cross-Model Prompt Adaptation Strategy

### Greatest Common Denominator Approach

If the same Prompt needs to run across multiple models, use the following most compatible format:

```markdown
# [Role Name]

## Your Identity
{role description}

## Background
{contextual information}

## Task
{clear task objective}

## Steps
1. {step 1}
2. {step 2}
3. {step 3}

## Constraints
- Must: {positive constraints}
- Must not: {negative constraints}

## Output Format
{format description + JSON Schema}

## Example
Input: {example input}
Output: {example output}

## Important Reminder
{restate the most critical constraints}
```

### Model Switching Checklist

When switching from Model A to Model B:

- [ ] Check if tag format needs to change from XML to Markdown (or vice versa)
- [ ] Check if JSON output requires enabling a special mode (e.g., OpenAI JSON Mode)
- [ ] Check if CoT trigger words need adjustment
- [ ] Check if context length exceeds target model limits
- [ ] Check if Few-Shot quantity needs adjustment
- [ ] Re-run evaluation test cases on the target model
