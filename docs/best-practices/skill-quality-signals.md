# Skill Quality Signals

这个仓库对外展示 Skill 质量时，采用的是“透明证据模型”，而不是“全绿 badge 墙”。

目标很简单：让首次访问者能快速判断一个 Skill 目前有多少证据支撑，而不是只能相信作者的口头描述。

## Public Quality Tiers

仓库首页和 Skill 索引使用四层公开质量信号：

- `Structured`
  说明 Skill 具备规范的 `SKILL.md` 结构，至少包含基础 frontmatter 和主体说明。
- `Scenario-Tested`
  说明 Skill 额外提供 `TEST_SCENARIOS.md`，仓库里已经沉淀了至少一组可复用场景。
- `Eval-Ready`
  说明 Skill 已具备 `evals/` 等评估规格，可以进入正式评估流程。
- `Eval-Verified`
  说明仓库里已经保留真实跑出的评估结果工件，例如 `benchmark.*`、`grading.json`、`timing.json` 或 `feedback.json`。

这四个层级是递进关系，不是主观评分：

- `Structured` 不等于“质量差”，只表示当前公开证据还停留在结构层。
- `Scenario-Tested` 不等于“已经完美”，只表示它比纯结构描述多了一层可复用场景。
- `Eval-Ready` 不等于“已经验证通过”，只表示这个 Skill 已经准备好进入正式评估。
- `Eval-Verified` 也不表示“官方认证”，只表示仓库里已经保留了真实运行产物。

## Evidence Rules

仓库当前的对外质量展示尽量由文件结构自动推导：

- `Language`
  - `ZH`: 以中文为主
  - `EN`: 以英文为主
  - `Bilingual`: 明确同时维护中英文内容
- `Quality`
  - 基于 `SKILL.md`、`TEST_SCENARIOS.md`、`evals/evals.json` 和真实结果工件自动判定
- `Evidence`
  - 统一用证据类型标签展示，而不是直接暴露内部文件命名
  - `Scenarios`: 测试场景文件（`TEST_SCENARIOS.md`）
  - `Eval Spec`: 评估规格（`evals/evals.json`，遵循 Skill-Creator 标准 schema，包含 prompt、expected_output、assertions）
  - `Review`: 人工评审或静态评估说明
  - `Verified Report`: 真实跑出的评估结果工件，遵循 Skill-Creator 标准格式：
    - `benchmark.json`: 聚合对比数据（with_skill vs without_skill 的 pass_rate、time、tokens）
    - `grading.json`: 每条断言的 `text`/`passed`/`evidence` 判定
    - `timing.json`: token 消耗与耗时
    - `feedback.json`: 人工评审反馈（可选）

这个模型刻意避免了：

- 人工“五星评分”
- 模糊的“专家级”“生产可用”宣称
- 没有证据支撑的“官方认证”措辞

## Why This Model

这样设计有两个原因：

1. 仓库当前已经有结构校验、测试场景和部分评估工件，但覆盖率还在成长中。直接做全仓统一 badge 很容易过度承诺。
2. 外部用户真正需要的不是漂亮标签，而是判断“这个 skill 现在是结构完整、场景完备、准备评估，还是已经有真实验证结果”。

因此首页会优先展示：

- Skill 总数
- `TEST_SCENARIOS.md` 覆盖数
- `Eval-Ready` 覆盖数
- `Eval-Verified` 覆盖数
- 安装 / 结构 smoke 的公开入口

## Anthropic Alignment

这个仓库的 Skill 设计与质量表达，参考的是 Anthropic 官方公开文档中和 Claude 使用方式直接相关的部分：

- [Prompt engineering overview](https://docs.anthropic.com/en/docs/prompt-engineering)
- [Use XML tags](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/use-xml-tags)
- [Use examples (multishot prompting)](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/multishot-prompting)
- [Define your success criteria](https://docs.anthropic.com/en/docs/test-and-evaluate/define-success)
- [Create strong empirical evaluations](https://docs.anthropic.com/en/docs/build-with-claude/develop-tests)
- [Manage Claude's memory](https://docs.anthropic.com/en/docs/claude-code/memory)

对外表述建议保持直接：

- `Skill 设计参考 Anthropic 公开最佳实践`
- `评估方法参考 Anthropic 公开文档`

避免使用容易引发误解的说法，例如：

- “Anthropic certified”
- “Claude 官方认证”
- “Anthropic 官方 Skill 标准”
- “已获 Anthropic 背书”

## Maintenance Notes

如果后续要提升某个 Skill 的公开可信度，优先顺序建议是：

1. 先补 `TEST_SCENARIOS.md`
2. 再补 `evals/`
3. 再补真实跑出的 `Verified Report`
4. 视情况补充人工 walkthrough 或 benchmark 摘要

这样做可以让仓库的质量信号始终和真实证据保持一致。
