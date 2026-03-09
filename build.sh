#!/usr/bin/env bash

# Oh My Skills — 适配器构建脚本 (Adapter Build Script for macOS/Linux)
# 
# 用途：
# 将 rules/ 和 skills/ 目录下的内容编译并整理，输出到 adapters/ 目录中。
# 生成各个 AI 生态（Cursor、Copilot、Windsurf、Antigravity、Claude、Gemini）开箱即用的配置文件。
#
# 用法：
#   ./build.sh

set -e

WORKING_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_SOURCE="$WORKING_DIR/rules"
SKILLS_SOURCE="$WORKING_DIR/skills"
ADAPTERS_DIR="$WORKING_DIR/adapters"

write_step() {
    local emoji="$1"
    local message="$2"
    echo "  $emoji $message"
}

# ── 1. 清理并初始化 adapters/ 目录 ──────────────────────────────────────────

if [ -d "$ADAPTERS_DIR" ]; then
    rm -rf "$ADAPTERS_DIR"
fi
mkdir -p "$ADAPTERS_DIR"
write_step "🧹" "清理并初始化 adapters/ 目录"

# ── 2. 读取并合并全局 Rules ────────────────────────────────────────────────

GLOBAL_RULES_CONTENT="# Oh My Skills — Global Rules
# 由 build.sh 自动生成，核心内容始终生效
# ─────────────────────────────────────────────

"
HAS_RULES=false

if [ -d "$RULES_SOURCE" ]; then
    # find rules markdown files, sort them alphabetically
    while IFS= read -r file; do
        if [ -n "$file" ]; then
            basename_no_ext=$(basename "$file" .md)
            GLOBAL_RULES_CONTENT+="## ${basename_no_ext}\n\n"
            GLOBAL_RULES_CONTENT+="$(cat "$file" 2>/dev/null || true)\n\n"
            HAS_RULES=true
        fi
    done < <(find "$RULES_SOURCE" -maxdepth 1 -name "*.md" | sort)
fi

GLOBAL_RULES_CONTENT+="# ─── End Oh My Skills ───\n"

# Use printf to properly handle newlines in the variable when writing to files
write_global_rules() {
    local dest="$1"
    printf "%b" "$GLOBAL_RULES_CONTENT" > "$dest"
}

# ── 3. 生成各工具适配器 ───────────────────────────────────────────────────

echo -e "\n  📦 开始生成特定工具适配文件...\n"

# 3.1 Cursor
CURSOR_DIR="$ADAPTERS_DIR/cursor"
mkdir -p "$CURSOR_DIR"
if [ "$HAS_RULES" = true ]; then
    write_global_rules "$CURSOR_DIR/.cursorrules"
fi
if [ -d "$SKILLS_SOURCE" ]; then
    CURSOR_SKILLS_DIR="$CURSOR_DIR/.cursor/rules"
    mkdir -p "$CURSOR_SKILLS_DIR"
    cp -r "$SKILLS_SOURCE/"* "$CURSOR_SKILLS_DIR"/ 2>/dev/null || true
fi
write_step "✅" "Cursor 适配文件已生成"

# 3.2 Windsurf / Codeium
WINDSURF_DIR="$ADAPTERS_DIR/windsurf"
mkdir -p "$WINDSURF_DIR"
if [ "$HAS_RULES" = true ]; then
    write_global_rules "$WINDSURF_DIR/.windsurfrules"
fi
write_step "✅" "Windsurf 适配文件已生成 (暂不支持项目级Skills目录，仅输出 global rules)"

# 3.3 GitHub Copilot
COPILOT_DIR="$ADAPTERS_DIR/copilot"
mkdir -p "$COPILOT_DIR"
if [ "$HAS_RULES" = true ]; then
    COPILOT_RULES_DIR="$COPILOT_DIR/.github"
    mkdir -p "$COPILOT_RULES_DIR"
    write_global_rules "$COPILOT_RULES_DIR/copilot-instructions.md"
fi
write_step "✅" "GitHub Copilot 适配文件已生成"

# 3.4 Claude Code
CLAUDE_DIR="$ADAPTERS_DIR/claude"
mkdir -p "$CLAUDE_DIR"
if [ "$HAS_RULES" = true ]; then
    write_global_rules "$CLAUDE_DIR/CLAUDE.md"
fi
write_step "✅" "Claude Code 适配文件已生成"

# 3.5 Antigravity
ANTIGRAVITY_DIR="$ADAPTERS_DIR/antigravity"
mkdir -p "$ANTIGRAVITY_DIR"
AG_RULES_DIR="$ANTIGRAVITY_DIR/.agents/rules"
AG_SKILLS_DIR="$ANTIGRAVITY_DIR/.agents/skills"

mkdir -p "$AG_RULES_DIR"
mkdir -p "$AG_SKILLS_DIR"

if [ "$HAS_RULES" = true ]; then
    cp -r "$RULES_SOURCE/"* "$AG_RULES_DIR"/ 2>/dev/null || true
    write_global_rules "$AG_RULES_DIR/rules.md"
fi
if [ -d "$SKILLS_SOURCE" ]; then
    cp -r "$SKILLS_SOURCE/"* "$AG_SKILLS_DIR"/ 2>/dev/null || true
fi
write_step "✅" "Antigravity 适配文件已生成"

# 3.6 Gemini CLI
GEMINI_DIR="$ADAPTERS_DIR/gemini"
mkdir -p "$GEMINI_DIR"
if [ "$HAS_RULES" = true ]; then
    write_global_rules "$GEMINI_DIR/system_prompt.txt"
fi
write_step "✅" "Gemini CLI 适配文件已生成"

# ── 4. 清理测试文件（不应出现在 adapters 产物中）─────────────────────────

find "$ADAPTERS_DIR" -name "TEST_SCENARIOS.md" -type f -delete 2>/dev/null || true
write_step "🧹" "已清理 adapters 中的测试文件"

# ── 5. 完成 ─────────────────────────────────────────────────────────────────────

echo -e "\n  ╔═══════════════════════════════════╗"
echo -e "  ║        ✅ 编译生成完成！          ║"
echo -e "  ╚═══════════════════════════════════╝\n"
echo "  各个 AI 工具的开箱即用配置文件已生成至 adapters/ 目录。"
echo -e "  请参考 README.md 中的使用说明，将它们拖入您的工作区即可生效。\n"
