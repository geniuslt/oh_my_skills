# 优质 GitHub 开源项目准备度与发布基线调研

**任务**: T-022  
**角色**: Researcher  
**日期**: 2026-03-18  
**范围**: `oh_my_skills` 开源发布准备度、GitHub 社区健康文件、同类优质开源项目对标

## 调研目标

本次调研只回答一个问题：`oh_my_skills` 什么时候才算达到了「适合公开开源」的最低发布基线。

我关注的不是「是否值得开源」这种泛问题，而是开源项目第一次被陌生用户点开时，能不能快速理解、快速跑起来、快速相信、快速开始贡献。

## 样本选择标准

本次对标的 6 个项目满足以下条件：

1. 都是公开 GitHub 项目，并且有官方 README 或文档主页。
2. 至少 3 个属于 AI Agent、开发者工具或工作流工具。
3. 至少 3 个属于成熟的通用开源项目，用来抽象社区健康文件、文档结构和发布惯例。
4. 都能在官方来源中找到安装、快速开始、贡献、社区或安全相关信息。

## 对标样本

| 项目 | 类型 | 选择理由 | 一手来源 |
|---|---|---|---|
| OpenHands | AI Agent / 开发者工具 | 覆盖 CLI、GUI、Headless、SDK，多入口且有完整社区与安全文档 | [GitHub](https://github.com/All-Hands-AI/OpenHands), [Docs](https://docs.all-hands.dev/) |
| Continue | AI 编码助手 / 工作流工具 | README、Quick Start、贡献文档、社区讨论和安全策略都很完整 | [GitHub](https://github.com/continuedev/continue), [Docs](https://docs.continue.dev/) |
| Aider | AI Pair Programming 工具 | 安装和命令行体验极简，且有明确的 conventions / lint / test 文档 | [GitHub](https://github.com/Aider-AI/aider), [Docs](https://aider.chat/docs/) |
| Next.js | 通用开源框架 | 大型开源项目的社区健康文件、贡献入口和安全披露做得很成熟 | [GitHub](https://github.com/vercel/next.js), [Docs](https://nextjs.org/docs/community) |
| Docusaurus | 文档网站框架 | 典型的 docs-first 开源项目，README、社区标准和安全入口都很完整 | [GitHub](https://github.com/facebook/docusaurus) |
| FastAPI | 通用 API 框架 | 教程式文档、交互式 API Docs、安全政策和贡献流程都非常清晰 | [GitHub](https://github.com/fastapi/fastapi), [Docs](https://fastapi.tiangolo.com/tutorial/) |

## 对标维度矩阵

| 维度 | 样本中的强信号 | 对 `oh_my_skills` 的启示 |
|---|---|---|
| 定位表达 | OpenHands 强调「像人类开发者一样工作」；Continue 强调「Ship faster」；FastAPI 强调「ready for production」 | 首页必须先说清楚「一人项目全流程」，而不是先列工具名 |
| 快速上手 | Continue 和 Aider 都把安装 / 启动收敛到很短路径；OpenHands 把 Cloud / CLI / Local 分层 | 必须给新用户一条最短可跑通路径，最好 10 分钟内看到结果 |
| 示例与演示 | FastAPI 的 `Hello World` + `/docs`；Continue 的交互式 Quick Start；OpenHands 的 repo customization | 需要至少 1 个端到端示例，展示从点子到上线的完整链路 |
| 文档结构 | Docusaurus 和 FastAPI 都是 docs-first，教程、进阶、社区入口分层明确 | 文档要按「开始使用 / 深入理解 / 贡献 / 维护」分层，而不是散落式说明 |
| 贡献入口 | Next.js 提供 `good first issue`；Continue 有 contributing guide 和 Discord；OpenHands 有 CONTRIBUTING 和 Slack | 开源后必须让潜在贡献者知道「从哪里开始帮忙」 |
| 社区支持 | OpenHands 的 Slack + Discord + GitHub Issues；Next.js 的 Discussions + Discord；FastAPI 的安全邮箱 | 需要明确支持渠道，不然用户只能在 Issue 里碰运气 |
| 安全策略 | Next.js / FastAPI / Continue / OpenHands 都有 SECURITY 指引；OpenHands 还明确本地 runtime 风险 | 开源仓库必须有可见的安全报告入口和风险说明 |
| License 合规 | Next.js、Docusaurus、FastAPI、Continue、Aider 都能在仓库页直接看到 license | 没有 License 的仓库，不适合进入公开发布阶段 |
| 发布节奏 / 信任感 | Next.js 显示大量 releases；FastAPI 和 Continue 都有稳定文档与版本故事 | 需要让外部用户感受到项目不是「一次性玩具」，而是可持续维护的产品 |

## 关键观察

### 1. GitHub 的社区健康文件不是加分项，而是开源底线

GitHub 官方文档把 `README`、`LICENSE`、`CONTRIBUTING`、`CODE_OF_CONDUCT`、`SECURITY`、Issue / PR 模板都纳入了社区健康检查。对一个准备公开的仓库来说，这些文件不是「有空再补」，而是公开前就应该尽量齐的第一层门槛。

### 2. 优秀开源项目都在压缩认知负担

OpenHands、Continue、Aider 的共同点不是「功能很多」，而是「新用户知道从哪一步开始」。

- OpenHands 用 Cloud、CLI、Local、Headless 分层。
- Continue 用 Quick Start 把 Autocomplete、Chat、Agent Mode 拆成可体验步骤。
- Aider 用极短的安装和命令行路径把第一次成功压缩到最小成本。

### 3. 成熟项目都把「贡献」当成产品的一部分

Next.js、Continue、FastAPI、Docusaurus 都不是只把 README 当广告页，而是把贡献入口、问题模板、社区频道、安全入口一起放进项目体验里。

### 4. Aider 提供了一个很重要的反例

Aider 在功能和文档体验上很强，但 GitHub 的 `security` 页明确显示「No security policy detected」。这说明一个项目即使很受欢迎，如果没有清晰的安全政策，也会在「可公开协作」这件事上被扣分。

## `oh_my_skills` 当前差距分析

### P0 差距

| 差距 | 现状 | 风险 | 优先级 |
|---|---|---|---|
| 缺少 `LICENSE` | 当前仓库未检测到可见 License 文件 | 外部用户不知道能否合法使用、修改、分发 | P0 |
| 缺少 `CONTRIBUTING.md` | 当前仓库未检测到贡献指南 | 想贡献的人不知道流程 | P0 |
| 缺少 `SECURITY.md` | 当前仓库未检测到安全入口 | 安全问题没有私下披露通道 | P0 |
| 缺少 `CODE_OF_CONDUCT.md` | 当前仓库未检测到行为规范 | 社区协作边界不清晰 | P0 |
| README 缺少完整开源首访闭环 | 当前 README 已有项目介绍，但缺少「谁适合用、先做什么、成功长什么样」的完整首访路径 | 新用户会理解为「技能仓库」，但不一定能理解「如何用它做一人项目」 | P0 |

### P1 差距

| 差距 | 现状 | 建议 |
|---|---|---|
| 快速开始路径不够短 | 现在更多是工具说明和目录说明 | 增加一条最短可运行路径，最好能 10 分钟出结果 |
| 缺少完整示例 | 现有 README 没有完整的一人项目示例流程 | 增加「从点子到上线」的示例故事 |
| 贡献入口不够显眼 | 没有公开的 issue 模板、label 体系、good first issue 说明 | 补齐贡献导航，让新贡献者知道从哪开始 |
| 缺少发布节奏叙事 | 没有 changelog / release notes / roadmap | 补一条轻量 roadmap，增强持续维护感 |

### P2 差距

| 差距 | 现状 | 建议 |
|---|---|---|
| 社区讨论机制 | 目前偏内部协作风格 | 视开源效果再引入 Discussions / 社区 FAQ |
| 视觉化示例 | 以文字说明为主 | 后续可补截图、动图、流程图 |
| 开源治理 | 尚未明确维护节奏和决策方式 | 后续可补维护者策略、版本策略、弃用策略 |

## 开源前必须项

1. 补齐 `LICENSE`。
2. 补齐 `CONTRIBUTING.md`。
3. 补齐 `SECURITY.md`。
4. 补齐 `CODE_OF_CONDUCT.md`。
5. 给 README 增加明确的一句话定位、目标用户、最短 Quick Start、典型一人项目示例和支持入口。
6. 补齐 Issue / PR 模板。
7. 确保安装脚本和 Quick Start 可以从干净环境复现。

## 开源后可迭代项

1. `good first issue` 和标签体系。
2. Discussions / FAQ / 社区支持频道。
3. Roadmap / Changelog / Release notes。
4. 截图、动图、流程图和示例仓库。
5. 更明确的维护者规范和版本治理。

## 结论

`oh_my_skills` 目前已经具备一个很好的「内部可用」基础，但离「公开开源并让普通用户放心使用」还差一层社区健康文件和首访体验设计。

如果把开源准备度拆成两层，当前项目的核心瓶颈不是功能不足，而是：

1. 还没有把「能不能合法用、怎么提问、怎么贡献、怎么报告安全问题」讲清楚。
2. 还没有把「如何用这套 Skill 跑通一人项目」压缩成一个陌生用户能立即理解并执行的路径。

## Sources

- [GitHub Docs: About community profiles for public repositories](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/about-community-profiles-for-public-repositories?apiVersion=2022-11-28)
- [GitHub Docs: Accessing a project's community profile](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/accessing-a-projects-community-profile)
- [GitHub Docs: Adding a license to a repository](https://docs.github.com/en/communities/setting-up-your-project-for-healthy-contributions/adding-a-license-to-a-repository)
- [GitHub Docs: Setting up your project for healthy contributions](https://docs.github.com/github/building-a-strong-community/setting-up-your-project-for-healthy-contributions)
- [GitHub Docs: Creating a default community health file](https://docs.github.com/en/github/building-a-strong-community/creating-a-default-community-health-file)
- [OpenHands GitHub Repository](https://github.com/All-Hands-AI/OpenHands)
- [OpenHands Documentation](https://docs.all-hands.dev/)
- [Continue GitHub Repository](https://github.com/continuedev/continue)
- [Continue Quick Start](https://docs.continue.dev/getting-started/quick-start)
- [Continue Contributing Docs](https://docs.continue.dev/CONTRIBUTING)
- [Aider GitHub Repository](https://github.com/Aider-AI/aider)
- [Aider Conventions Docs](https://aider.chat/docs/usage/conventions.html)
- [Aider Lint / Test Docs](https://aider.chat/docs/usage/lint-test.html)
- [Next.js GitHub Repository](https://github.com/vercel/next.js)
- [Next.js Community Docs](https://nextjs.org/docs/community)
- [Next.js Contribution Guide](https://github.com/vercel/next.js/contribute)
- [Docusaurus GitHub Repository](https://github.com/facebook/docusaurus)
- [Docusaurus Security Policy](https://github.com/facebook/docusaurus/security)
- [FastAPI GitHub Repository](https://github.com/fastapi/fastapi)
- [FastAPI First Steps](https://fastapi.tiangolo.com/tutorial/first-steps/)
- [FastAPI Security Policy](https://github.com/fastapi/fastapi/security)
