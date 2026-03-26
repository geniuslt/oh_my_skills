# prompt-engineering — Test Scenarios

> Each Skill must define at least **1 test scenario**.
> Test scenarios are used to manually verify Skill behavior in a new conversation.

---

## Scenario 1: Basic Trigger & Standard Template Application

- **Trigger Prompt:** "I need to write a system prompt for a translation Agent, help me design it."
- **Expected Behavior:**
  - [ ] Agent should recognize the trigger intent and begin applying the `prompt-engineering` Skill.
  - [ ] Agent should first ask about the translation Agent's **domain expertise**, **specific task** (e.g., Chinese-to-English, English-to-Japanese), and **context**.
  - [ ] After gathering sufficient information, the Agent's final Prompt output should include: Role Setting (Role & Persona), Clear Objective, and Constraints.
- **Should NOT occur:**
  - [ ] Agent directly generates a short, casual prompt (e.g., "You are a translation machine, translate the following sentence") without structured guidance.

---

## Scenario 2: Complex Task & Boundary Constraint Verification

- **Trigger Prompt:** "Help me optimize a long-text summarization Prompt. It must absolutely not exceed 500 words and must output results in JSON."
- **Expected Behavior:**
  - [ ] Agent's output Prompt should fully leverage **Structured Output** techniques to define JSON key-value pairs.
  - [ ] Agent should remind the user that enforcing an exact 500-word limit is difficult for current LLMs to achieve strictly, and suggest constraining by sentence count or paragraph structure instead of absolute word count.
  - [ ] Agent should introduce **Hallucination Mitigation** constraints, such as "only extract summaries from the input text, strictly prohibit introducing external facts."
- **Should NOT occur:**
  - [ ] Agent ignores the fact that word count limits are a "hard constraint challenge" and instead produces a Prompt that is bound to fail.

---

## Scenario 3: Chain of Thought (CoT) & Few-Shot Application

- **Trigger Prompt:** "I want to write a prompt for checking security vulnerabilities in code. Since false positives are common, I want it to be more accurate."
- **Expected Behavior:**
  - [ ] Agent recognizes this as a "complex logical analysis or decision task" and proactively introduces **Chain of Thought (CoT)** techniques into the final Prompt (e.g., requiring analysis of code structure context first, then pointing out potential risks, and finally determining severity).
  - [ ] Agent should suggest the user provide 1-2 code snippets with false positives/real vulnerabilities as **Few-Shot** examples to include in the final Prompt to improve accuracy.
- **Should NOT occur:**
  - [ ] Agent's generated Prompt lacks step-by-step `Think step-by-step` guidance.
