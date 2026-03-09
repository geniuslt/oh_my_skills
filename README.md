# 🎯 Oh My Skills

> 个人 Agent Skills 体系 — 一处编写，到处复用

基于 [Agent Skills 开放标准](https://agentskills.io)，构建的个人可复用 AI Agent 技能库。

## 支持的工具

| 工具 | 用户级 Skills 路径 | 状态 |
|------|---|---|
| **Claude Code** | `~/.claude/skills/` | ✅ |
| **GitHub Copilot** | `~/.copilot/skills/` | ✅ |
| **Cursor** | `~/.cursor/skills/` | ✅ |
| **Gemini CLI** | `~/.gemini/skills/` | ✅ |
| **Antigravity** | `.agents/skills/` | ✅ |

## 使用方法

由于不同 AI 助手对全局规则和技能字典库的读取机制各不相同，本项目采取了“源文件 + 预制编译”的方式：

### 1. 编译生成适配文件

在项目根目录下运行构建脚本，它会读取 `rules/` 和 `skills/` 的源文件，并为你合并打包出各大工具直接可用（开箱即用）的配置文件。

```powershell
# Windows
.\build.ps1
```

> 编译成功后，所有结果将输出到 **`adapters/`** 目录中。

### 2. 导入到你的项目中

进入 `adapters/` 目录，找到你正在使用的 AI 工具对应的文件夹，里面存放了合并好的全套魔法。你只需要把它们**复制/拖拽**到你的目标项目中即可：

| AI 助手 | 操作方法 |
|---------|----------|
| **Cursor** | 把 `adapters/cursor/.cursorrules` 文件 和 `.cursor/` 目录复制到你的工程根目录 |
| **Windsurf** | 把 `adapters/windsurf/.windsurfrules` 文件复制到你的工程根目录 |
| **Antigravity** | 把 `adapters/antigravity/.agents/` 目录复制到你的工程根目录 |
| **GitHub Copilot** | 把 `adapters/copilot/.github/` 目录复制到你的工程根目录 |
| **Claude Code** | 把 `adapters/claude/CLAUDE.md` 文件复制到你的工程根目录（全局配置请参考官方教程修改 `~/.claude/CLAUDE.md`） |
| **Gemini CLI** | 把 `adapters/gemini/system_prompt.txt` 内容作为上下文传入，或写入特定的预设中 |

## 目录结构

```
oh_my_skills/
├── rules/          # 全局 Rules 源文件（始终生效的行为约束）
├── skills/         # 通用 Skills 源文件（按需激活的专业知识）
├── adapters/       # 编译产物，各AI助手现成配置文件
├── community/      # 项目模板/可选 Skills
└── templates/      # 新建 Skill 的模板
```

### Rules vs Skills

- **Rules** = 人格/底线，始终生效（如"用中文回复"、"不硬编码凭据"）
- **Skills** = 武器库，按需激活（如"Flutter 开发"、"Agent 团队编排"）

## 新建 Skill

你可以参考 `templates/SKILL.template.md`，在 `skills/` 下新建目录并定制你自己的特有技能：

```bash
mkdir skills/my-new-skill
cp templates/SKILL.template.md skills/my-new-skill/SKILL.md
```

完成后，别忘了重新运行一次 `.\build.ps1`，把你的新魔法烧录进 `adapters/` 产物里！
