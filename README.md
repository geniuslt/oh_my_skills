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

## 安装

### Windows

```powershell
.\install.ps1
```

### macOS / Linux

```bash
chmod +x install.sh && ./install.sh
```

安装脚本会在各工具的用户级 Skills 目录创建**符号链接（Junction）**，指向本仓库的 `skills/` 目录。

## 目录结构

```
oh_my_skills/
├── rules/          # 全局 Rules（始终生效的行为约束）
├── skills/         # 通用 Skills（按需激活的专业知识）
├── community/      # 项目模板/可选 Skills（不自动分发）
└── templates/      # 新建 Skill 的模板
```

### Rules vs Skills

- **Rules** = 人格/底线，始终生效（如"用中文回复"、"不硬编码凭据"）
- **Skills** = 武器库，按需激活（如"Flutter 开发"、"Agent 团队编排"）

### skills/ vs community/

- **`skills/`** — 所有项目通用，通过符号链接自动分发
- **`community/`** — 项目特定模板，需要时手动复制到项目内

## 新建 Skill

```bash
cp -r templates/SKILL.template.md skills/my-new-skill/SKILL.md
```

参考 `templates/SKILL.template.md` 模板编写。

## 更新

修改本仓库内容后，由于使用符号链接，所有工具会立即看到最新版本，无需重新安装。
