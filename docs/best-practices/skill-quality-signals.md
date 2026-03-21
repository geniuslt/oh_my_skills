# Skill Quality Signals

这个仓库对外展示 Skill 质量时，采用的是“透明证据模型”，而不是“全绿 badge 墙”。

目标很简单：让首次访问者能快速判断一个 Skill 目前有多少证据支撑，而不是只能相信作者的口头描述。

## Public Quality Tiers

仓库首页和 Skill 索引使用三层公开质量信号：

- `Structured`
  说明 Skill 具备规范的 `SKILL.md` 结构，至少包含基础 frontmatter 和主体说明。
- `Scenario-Tested`
  说明 Skill 额外提供 `TEST_SCENARIOS.md`，仓库里已经沉淀了至少一组可复用场景。
- `Eval-Backed`
  说明 Skill 额外提供 `evals/` 或 `eval_assessment.md` 之类的评估工件，可以追溯到更强的验证证据。

这三个层级是递进关系，不是主观评分：

- `Structured` 不等于“质量差”，只表示当前公开证据还停留在结构层。
- `Scenario-Tested` 不等于“已经完美”，只表示它比纯结构描述多了一层可复用场景。
- `Eval-Backed` 也不表示“官方认证”，只是说明仓库里已经保留了更强的质量工件。

## Evidence Rules

仓库当前的对外质量展示尽量由文件结构自动推导：

- `Language`
  - `ZH`: 以中文为主
  - `EN`: 以英文为主
  - `Bilingual`: 明确同时维护中英文内容
- `Quality`
  - 基于 `SKILL.md`、`TEST_SCENARIOS.md`、`evals/`、`eval_assessment.md` 的存在性自动判定
- `Evidence`
  - 直接链接到 `TEST_SCENARIOS.md`、`evals/` 或 `eval_assessment.md`

这个模型刻意避免了：

- 人工“五星评分”
- 模糊的“专家级”“生产可用”宣称
- 没有证据支撑的“官方认证”措辞

## Why This Model

这样设计有两个原因：

1. 仓库当前已经有结构校验、测试场景和部分评估工件，但覆盖率还在成长中。直接做全仓统一 badge 很容易过度承诺。
2. 外部用户真正需要的不是漂亮标签，而是判断“这个 skill 我现在能信到什么程度”。

因此首页会优先展示：

- Skill 总数
- `TEST_SCENARIOS.md` 覆盖数
- Eval 证据覆盖数
- 安装 / 结构 smoke 的公开入口

## Anthropic Alignment

这个仓库的 Skill 设计与质量表达，参考的是 Anthropic 官方公开文档中和 Claude 使用方式直接相关的部分：

- [Prompt engineering overview](https://docs.anthropic.com/en/docs/prompt-engineering)
- [Use XML tags](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/use-xml-tags)
- [Use examples (multishot prompting)](https://docs.anthropic.com/en/docs/build-with-claude/prompt-engineering/multishot-prompting)
- [Define your success criteria](https://docs.anthropic.com/en/docs/test-and-evaluate/define-success)
- [Create strong empirical evaluations](https://docs.anthropic.com/en/docs/build-with-claude/develop-tests)
- [Manage Claude's memory](https://docs.anthropic.com/en/docs/claude-code/memory)

这里强调的是“对齐公开最佳实践”，不是“Anthropic 官方背书”。

更准确的对外措辞是：

`aligned with Anthropic best-practice workflow`

而不是：

- “Anthropic certified”
- “Claude 官方认证”
- “Anthropic 官方 Skill 标准”

## Maintenance Notes

如果后续要提升某个 Skill 的公开可信度，优先顺序建议是：

1. 先补 `TEST_SCENARIOS.md`
2. 再补 `evals/` 或 `eval_assessment.md`
3. 最后再讨论是否需要额外的人类 walkthrough 或 benchmark 摘要

这样做可以让仓库的质量信号始终和真实证据保持一致。
