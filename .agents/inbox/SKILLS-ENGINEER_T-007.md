# [Skills-Engineer] T-007: README 增加 Skill 目录索引 — 自动生成或手动维护

> **优先级:** P2
> **前置:** 无
> **分发时间:** 2026-03-09

---

## 任务目标
为了让用户更好地了解到 `oh_my_skills` 仓库中有哪些可用的 Skills，请在原有的 `README.md` 中增加一个清晰的「可用 Skill 目录」或「Skill 索引表」。考虑到后续会新增更多 Skill，如果你能编写一个自动化的索引生成脚本（如 `scripts/generate-readme-index.ps1` 和 `scripts/generate-readme-index.sh`）自动从 `skills/` 下各个目录的 `SKILL.md` 中提取 `name` 和 `description` 来更新 `README.md` 最好；如果觉得目前阶段成本较高，也可以直接在 `README.md` 中手工编写并维护这个列表。请二选一实施。

## 已有代码（勿修改，只读参考）
无特定的只读参考文件，你可以自由修改相关文件以实现目标。

## 后端 API / 接口约定
无相关 API。

## 需要创建 / 修改的文件
### `README.md`（修改）
- 在合适的位置（例如 "Directory Structure Overview" 后面或专门单独开一个 "Available Skills" 章节）增加当前的全部可用 Skill 及其一句话简介。

### (可选开发) `scripts/generate_index.(ps1|sh)`（取决于实现方式）
- 如果采用自动化生成方案，可以编写通过扫描 `skills/` 获取信息的脚本，并利用诸如 `<!-- INDEX_START -->` 到 `<!-- INDEX_END -->` 的标记替换 README 中的内容。

## 测试要求
无具体的单元测试要求，结构合法且能在原仓库正常查看即为成功。

## 验收标准 (AC)
- [ ] README.md 中出现明确的 Skill 列表 / 目录索引
- [ ] 列表中包含了目前 `skills/` 目录下现存的所有 Skills（比如 agent-orchestration, flutter-development, project-planning, prompt-engineering 等等）及其对应的一句话说明
- [ ] 如果开发了通过脚本自动化生成，必须提供跨平台的支持（ps1 / sh）或直接用通用环境（如 Node.js 脚本），且脚本可以运行通过。如果不采用脚本则 README 内容需手动补充完整。

## 注意事项
1. 不要破坏 README 原有的基础内容框架。
2. 提取 `description` 时可以复用我们在 YAML 前言 (frontmatter) 中定义的短语。
