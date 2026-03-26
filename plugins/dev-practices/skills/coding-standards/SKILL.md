---
name: oms-coding-standards
description: Invoked at any time during development to provide project-level or language-level code style review and formatting suggestions, ensuring code submissions comply with team conventions. Handles code review, naming convention checks, code smell identification, and function design optimization. Activated when users need Code Review, check coding standards, optimize code style, identify code smells, review naming conventions, format code, get refactoring suggestions, or mention review, lint, code review, naming conventions, code style, code quality, code smell.
globs: ["src/**/*.{ts,tsx,js,jsx}", "lib/**/*.dart", "app/**/*.swift", "**/*.{py,go,java,kt,cs}"]
---

# Skill: oms-coding-standards (Coding Standards)

Helps developers and Agents follow unified coding standards, including naming conventions, function design, error handling, code organization, and security practices. Provides specific violation identification and fix suggestions during code review, ensuring code quality is quantifiable and traceable.

> **Core Principle**: Good code is written for humans to read, and incidentally for machines to execute.

---

## Technical Stack & Constraints

- **Framework/Library Version**: Mainstream Linter specifications for each language (ESLint, Prettier, SwiftLint, dart analyze, etc.)
- **Mandatory Requirements**:
  1. Must specify the exact line number and rule name of violations.
  2. Must provide modified code snippets; no text-only lectures.
  3. Review findings must be categorized by severity: Error (must fix) > Warning (should fix) > Info (optional).

---

## Advanced Reference Quick Lookup

Detailed checklists and guides are available in the `references/` directory. Read the corresponding file when executing the relevant step.

| Topic | Reference File | When to Read |
|-------|----------------|--------------|
| Multi-Language Code Review Checklists | `references/code-review-checklists.md` | When performing code review, select the checklist for the target language |
| Naming Convention Quick Reference | `references/naming-conventions.md` | When checking naming conventions, consult the multi-language naming comparison |
| Code Smell Identification Guide | `references/code-smell-guide.md` | When identifying code smells and providing refactoring suggestions |

---

## Execution Steps

### Step 1: Determine Review Scope

1. Confirm the target code's **programming language** and **project tech stack**
2. Read the project's Linter configuration (e.g., `.eslintrc`, `analysis_options.yaml`, etc.)
3. Confirm review type: full review / PR incremental review / single file review

### Step 2: Naming Convention Check

Check naming consistency according to language conventions:

| Element | Style | Example |
|---------|-------|---------|
| Variable / Function | camelCase | `userName`, `getUserById` |
| Class / Type | PascalCase | `UserService`, `AuthState` |
| Constant | UPPER_SNAKE | `MAX_RETRY_COUNT`, `API_BASE_URL` |
| File name | kebab-case or snake_case | Unified per project convention |
| Directory name | kebab-case | `user-profile`, `api-client` |

**Naming Principles**:
- Functions start with a **verb**: `getUserById`, `calculateTotal`, `isValid`
- Variables and classes use **nouns**: `user`, `orderList`, `AuthService`
- Booleans use `is`/`has`/`can`/`should` prefix: `isLoading`, `hasPermission`
- No meaningless abbreviations: `btn` -> `button`, `msg` -> `message` (but common abbreviations like `id`, `url`, `api` are acceptable)

For more multi-language naming comparisons, see `references/naming-conventions.md`.

### Step 3: Function Design Review

Follow these 4 principles:

1. **Single Responsibility** -- A function does only one thing
2. **No more than 3 parameters** -- Use objects/config classes for more
3. **Function body no longer than 30 lines** -- Split into sub-functions if exceeded
4. **Return early (Guard Clause)** -- Reduce nesting levels

### Step 4: Code Smell Identification

Identify the following common code smells and provide refactoring suggestions:

- **Magic numbers/strings** -- Extract into named constants
- **Deep nesting (> 3 levels)** -- Use Guard Clause or Strategy pattern
- **Long functions (> 30 lines)** -- Split into sub-functions
- **Duplicated code** -- Extract common methods or use template methods
- **Swallowed exceptions** -- At minimum, log the error

For more code smell types and refactoring techniques, see `references/code-smell-guide.md`.

### Step 5: Output Review Report

Output review results in the following format:

```
## Code Review Report

### Error (Must Fix)
1. `src/service.ts:45` -- [Magic Number] Hardcoded `3` lacks semantic meaning
   Fix: Extract as `const MAX_RETRY_COUNT = 3;`

### Warning (Should Fix)
1. `src/utils.ts:12` -- [Deep Nesting] 3-level if nesting impacts readability
   Suggestion: Refactor using Guard Clause

### Info (Optional)
1. `src/types.ts:8` -- [Naming] `data` is too generic
   Suggestion: Rename to `userData` or `orderPayload`
```

---

## Error Handling Standards

- **Don't swallow exceptions**: At minimum, log the error
- **Use specific error types**: Don't just `catch (error) {}`
- **Provide meaningful error messages to users**: `"Order not found"` instead of `"Error 404"`
- **Distinguish expected errors from unexpected errors**: Handle expected errors gracefully, report unexpected errors

---

## Comment Standards

**When comments are needed**:
- **Why** -- Explain non-obvious decision rationale
- **Warning** -- Mark non-intuitive behavior or known limitations
- **TODO** -- Format: `TODO(owner): description -- due date`

**When comments are NOT needed**: When the code itself clearly expresses intent. `i++; // increment i` is noise.

---

## Security Standards

- **Don't hardcode credentials** -- Use environment variables for API Keys, passwords, and Tokens
- **Input validation** -- Never trust user input
- **SQL injection prevention** -- Use parameterized queries
- **XSS prevention** -- Escape user input
- **Dependency security** -- Regularly update dependencies, monitor security advisories

---

## Few-Shot Examples

### Positive Example (Do)

**Scenario**: Reviewing code containing a magic number

```
Review Input:
if (retryCount >= 3) {
  throw new Error('Max retries reached');
}

Review Output:
## Error (Must Fix)
- Line 1: [Magic Number] Hardcoded `3` lacks business semantics, making it impossible for future maintainers to understand the threshold's meaning.

Fix Suggestion:
const MAX_RETRY_COUNT = 3;
if (retryCount >= MAX_RETRY_COUNT) {
  throw new RetryExhaustedError(`Max retries (${MAX_RETRY_COUNT}) reached`);
}
```

**Analysis**: Clearly identifies line number and rule name, provides directly replaceable fix code, explains why the fix is needed.

### Negative Example (Don't)

```
Review Output:
Code looks fine, suggest optimizing it a bit.
```

**Analysis**: No specific line number or rule name identified, no fix code provided, "looks fine" and "optimize it a bit" are vague and unactionable suggestions.

---

## Notes

- Don't get caught up in "single quotes vs double quotes" debates that Prettier/Formatter already handles.
- Focus on **logical readability**, **magic numbers**, **excessive nesting**, and **error handling mechanisms**.
- Stay objective and professional during reviews; focus on the code, not the person.
