# Few-Shot Example Library

This file is a reference for the `oms-prompt-engineering` Skill, providing Few-Shot writing patterns and examples for different scenarios.

---

## Few-Shot Basic Principles

### When to Use Few-Shot

| Scenario | Required? | Reason |
|----------|----------|--------|
| Strict output format (JSON/XML) | Must | Examples are more precise than descriptions |
| Special style/tone requirements | Must | Tone is hard to describe in words |
| Classification/labeling tasks | Strongly recommended | Examples define category boundaries |
| Simple Q&A | Not needed | Increases token consumption with no benefit |
| Code generation | Recommended | Reduces format deviation |

### Writing Rules

1. **Quantity**: 1 for simple tasks, 2 for medium tasks, 3 for complex tasks (diminishing returns beyond 3)
2. **Representativeness**: Cover common cases + at least 1 edge case
3. **Consistency**: All examples must follow exactly the same format
4. **Tag Isolation**: Use XML tags (`<example>`, `<input>`, `<output>`) to wrap examples
5. **Positive/Negative Pairing**: If emphasizing prohibitions, provide negative examples with annotations explaining why

---

## Pattern 1: Formatted Output

Applicable to scenarios requiring the model to output in strict JSON/XML format.

```xml
<instruction>
Analyze the sentiment of user reviews and output in the following JSON format.
</instruction>

<output_schema>
{
  "sentiment": "positive | negative | neutral",
  "confidence": 0.0-1.0,
  "keywords": ["keyword1", "keyword2"],
  "reason": "reasoning (one sentence)"
}
</output_schema>

<example>
<input>The coffee at this shop is so good, the atmosphere is amazing too, I'll definitely come back!</input>
<output>
{
  "sentiment": "positive",
  "confidence": 0.95,
  "keywords": ["so good", "amazing", "come back"],
  "reason": "User expressed clear positive evaluation of both product and environment, and indicated intent to return"
}
</output>
</example>

<example>
<input>It's okay I guess, the coffee is alright but the service attitude isn't great.</input>
<output>
{
  "sentiment": "neutral",
  "confidence": 0.65,
  "keywords": ["okay", "alright", "isn't great"],
  "reason": "User has neutral evaluation of product with slight dissatisfaction with service, overall leaning neutral"
}
</output>
</example>
```

---

## Pattern 2: Classification Labeling

Applicable to text classification, intent recognition, and similar tasks.

```xml
<instruction>
Determine the intent category of the user message. Output only the category name, no explanation.
Available categories: Order Inquiry | Return/Exchange | Complaint | Product Consultation | Other
</instruction>

<example>
<input>The shoes I bought last week are a bit small, can I exchange them for a size larger?</input>
<output>Return/Exchange</output>
</example>

<example>
<input>Do you still have that blue backpack in stock?</input>
<output>Product Consultation</output>
</example>

<example>
<input>My tracking number is SF123456, where is it now?</input>
<output>Order Inquiry</output>
</example>
```

---

## Pattern 3: Code Generation

Applicable to scenarios generating code in specific formats.

```xml
<instruction>
Generate TypeScript type definitions based on user descriptions. Output only code, no explanations.
</instruction>

<example>
<input>User information, including name, email, age (optional), and list of roles</input>
<output>
interface User {
  name: string;
  email: string;
  age?: number;
  roles: string[];
}
</output>
</example>

<example>
<input>API response, including status code, message, data (generic), and timestamp</input>
<output>
interface ApiResponse<T> {
  statusCode: number;
  message: string;
  data: T;
  timestamp: string;
}
</output>
</example>
```

---

## Pattern 4: Positive/Negative Comparison

Applicable to scenarios where quality standards need emphasis.

```xml
<instruction>
Write JSDoc comments for the given function. Follow the standards below.
</instruction>

<good_example>
<input>function calculateDiscount(price: number, rate: number): number</input>
<output>
/**
 * Calculates the discounted price.
 *
 * @param price - Original product price (in currency units), must be > 0
 * @param rate - Discount rate, range 0-1 (e.g., 0.8 means 20% off)
 * @returns Discounted price, rounded to 2 decimal places
 * @throws {RangeError} When price <= 0 or rate is not in 0-1 range
 *
 * @example
 * calculateDiscount(100, 0.8) // returns 80.00
 */
</output>
</good_example>

<bad_example>
<input>function calculateDiscount(price: number, rate: number): number</input>
<output>
/**
 * Calculate discount
 */
</output>
<reason>Missing parameter descriptions, return value description, boundary conditions, and usage example</reason>
</bad_example>
```

---

## Pattern 5: Multi-Step Reasoning (CoT + Few-Shot)

Applicable to complex analysis tasks, combining Chain of Thought with Few-Shot.

```xml
<instruction>
Analyze the given code snippet for security vulnerabilities. Analyze following these steps:
1. Identify user input sources in the code
2. Trace the data flow
3. Determine if unvalidated input directly participates in dangerous operations
4. Provide conclusions and fix suggestions
</instruction>

<example>
<input>
const name = req.query.name;
const html = `<h1>Welcome, ${name}!</h1>`;
res.send(html);
</input>
<analysis>
1. User input source: req.query.name (URL query parameter)
2. Data flow: name -> template literal -> HTML response
3. Risk assessment: User input embedded in HTML without escaping, can inject <script> tags
4. Conclusion: XSS (Cross-Site Scripting) vulnerability exists

Fix suggestion:
const name = escapeHtml(req.query.name);
const html = `<h1>Welcome, ${name}!</h1>`;
</analysis>
</example>
```

---

## Common Few-Shot Mistakes

| Mistake | Consequence | Fix |
|---------|------------|-----|
| Inconsistent example formats | Model gets confused, output format becomes random | Ensure all examples strictly follow the same format |
| Too many examples (> 5) | Wastes tokens, diminishing returns | Keep to 1-3 |
| Examples too simple | Model fails on complex inputs | Include at least 1 medium-complexity example |
| Examples contain errors | Model learns incorrect patterns | Carefully verify correctness of each example |
| Missing edge case examples | Model performs poorly on edge cases | Add empty input/extreme value/anomalous input examples |
