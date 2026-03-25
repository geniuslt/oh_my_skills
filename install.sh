#!/usr/bin/env bash
# Oh My Skills — 全局安装脚本 (Global Install Script for bash)
# 用途：编译并合并全局配置，增量投递到全局工具目录。
# 用法：./install.sh

set -e

WORKING_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RULES_SOURCE="$WORKING_DIR/rules"
PLUGINS_SOURCE="$WORKING_DIR/plugins"
SKILLS_SOURCE="$WORKING_DIR/plugins"  # backward compat alias
BIN_DIR="$WORKING_DIR/bin"
HOME_DIR="$HOME"

print_step() {
    echo -e "  $1 $2"
}

merge_global_rules() {
    local target_file="$1"
    local content="$2"
    local start_marker="# ─── Begin Oh My Skills ───"
    local end_marker="# ─── End Oh My Skills ───"
    
    mkdir -p "$(dirname "$target_file")"
    
    if [ ! -f "$target_file" ]; then
        echo -e "$start_marker\n$content\n$end_marker" > "$target_file"
        return
    fi
    
    if grep -q "$start_marker" "$target_file"; then
        # Replace the block
        local tmp=$(mktemp)
        awk -v s="$start_marker" -v e="$end_marker" -v c="$content" '
            $0 ~ s { print s; print c; print e; skip=1; next }
            $0 ~ e { skip=0; next }
            !skip { print }
        ' "$target_file" > "$tmp"
        mv "$tmp" "$target_file"
    else
        # Append
        echo -e "\n\n$start_marker\n$content\n$end_marker" >> "$target_file"
    fi
}

merge_skills() {
    local target_dir="$1"
    mkdir -p "$target_dir"
    if [ -d "$PLUGINS_SOURCE" ]; then
        # Scan plugins/*/skills/*/ and copy each skill directory
        for plugin_dir in "$PLUGINS_SOURCE"/*/; do
            local skills_dir="$plugin_dir/skills"
            if [ -d "$skills_dir" ]; then
                for skill_item in "$skills_dir"/*/; do
                    local item_name=$(basename "$skill_item")
                    local dest="$target_dir/$item_name"
                    if [ -d "$dest" ]; then rm -rf "$dest"; fi
                    cp -R "$skill_item" "$dest"
                done
            fi
        done
    fi
}

merge_skills_flat() {
    local target_dir="$1"
    mkdir -p "$target_dir"
    if [ -d "$PLUGINS_SOURCE" ]; then
        find "$PLUGINS_SOURCE" -name "SKILL.md" -not -path "*/.claude-plugin/*" | while read -r file; do
            local parent_dir=$(dirname "$file")
            local skill_name=$(basename "$parent_dir")
            if [ "$skill_name" != "skills" ]; then
                local dest="$target_dir/$skill_name"
                if [ -d "$dest" ]; then rm -rf "$dest"; fi
                cp -R "$parent_dir" "$dest"
            fi
        done
    fi
}

# ── 1. 清理并初始化 ────────────────────────────────────────────────────────

rm -rf "$BIN_DIR"
mkdir -p "$BIN_DIR"
print_step "🧹" "清理并初始化 bin/ 目录"

# ── 2. 读取并合并 Rules ────────────────────────────────────────────────────

GLOBAL_RULES_CONTENT="# Oh My Skills — Global Rules\n# 由 install.sh 自动生成，核心内容始终生效\n# ─────────────────────────────────────────────\n"
HAS_RULES=false

if [ -d "$RULES_SOURCE" ]; then
    for file in "$RULES_SOURCE"/*.md; do
        if [ -f "$file" ]; then
            filename=$(basename -- "$file")
            basename="${filename%.*}"
            GLOBAL_RULES_CONTENT+="\n## $basename\n\n"
            GLOBAL_RULES_CONTENT+=$(cat "$file")
            GLOBAL_RULES_CONTENT+="\n\n"
            HAS_RULES=true
        fi
    done
fi

# ── 3. 产物生成与全局安装 ──────────────────────────────────────────────────

echo -e "\n  📦 开始生成特定工具适配文件并执行全局安装 (Global Install)...\n"

# 3.1 Cursor
mkdir -p "$BIN_DIR/cursor/.cursor/rules"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/cursor/.cursorrules"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$BIN_DIR/cursor/.cursor/rules"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$HOME_DIR/.cursor/skills"; fi
print_step "✅" "Cursor 适配文件已生成，全局 Skills 已合并"

# 3.2 Windsurf
mkdir -p "$BIN_DIR/windsurf"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/windsurf/.windsurfrules"; fi
print_step "✅" "Windsurf 适配文件已生成"

# 3.3 Copilot
mkdir -p "$BIN_DIR/copilot/.github"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/copilot/.github/copilot-instructions.md"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$HOME_DIR/.copilot/skills"; fi
print_step "✅" "GitHub Copilot 适配文件已生成，全局 Skills 已合并"

# 3.4 Claude Code
mkdir -p "$BIN_DIR/claude"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/claude/CLAUDE.md"; fi
if [ "$HAS_RULES" = true ]; then merge_global_rules "$HOME_DIR/.claude/CLAUDE.md" "$GLOBAL_RULES_CONTENT"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills_flat "$HOME_DIR/.claude/skills"; fi
print_step "✅" "Claude Code 适配文件已生成，全局配置及 Skills 已合并 (Flattened 扁平化处理)"

# 3.5 Antigravity
mkdir -p "$BIN_DIR/antigravity/.agents/rules"
if [ "$HAS_RULES" = true ]; then cp -R "$RULES_SOURCE"/* "$BIN_DIR/antigravity/.agents/rules/" 2>/dev/null || true; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$BIN_DIR/antigravity/.agents/skills"; fi
mkdir -p "$HOME_DIR/.agents/rules"
if [ "$HAS_RULES" = true ]; then cp -R "$RULES_SOURCE"/* "$HOME_DIR/.agents/rules/" 2>/dev/null || true; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$HOME_DIR/.agents/skills"; fi
print_step "✅" "Antigravity 适配文件已生成，全局配置及 Skills 已合并"

# 3.6 Gemini CLI
mkdir -p "$BIN_DIR/gemini"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/gemini/system_prompt.txt"; fi
if [ "$HAS_RULES" = true ]; then merge_global_rules "$HOME_DIR/.gemini/system_prompt.txt" "$GLOBAL_RULES_CONTENT"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$HOME_DIR/.gemini/skills"; fi
print_step "✅" "Gemini CLI 适配文件已生成，全局配置及 Skills 已合并"

# 3.7 Roo Code / Codex
mkdir -p "$BIN_DIR/codex/.codex"
if [ "$HAS_RULES" = true ]; then 
    echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/codex/.roorules"
    echo -e "$GLOBAL_RULES_CONTENT" > "$BIN_DIR/codex/.codex/AGENTS.md"
fi
# Global Install (Roo Code):
mkdir -p "$HOME_DIR/.roo/rules"
if [ "$HAS_RULES" = true ]; then echo -e "$GLOBAL_RULES_CONTENT" > "$HOME_DIR/.roo/rules/oh_my_skills_global.md"; fi
if [ -d "$PLUGINS_SOURCE" ]; then merge_skills "$HOME_DIR/.roo/skills"; fi
# Global Install (Codex plugin):
mkdir -p "$HOME_DIR/.codex"
if [ "$HAS_RULES" = true ]; then merge_global_rules "$HOME_DIR/.codex/AGENTS.md" "$GLOBAL_RULES_CONTENT"; fi
print_step "✅" "Roo Code & Codex 适配文件已生成，全局配置及 Skills 已合并"

# ── 4. 清理 ────────────────────────────────────────────────────────────────
find "$BIN_DIR" -name "TEST_SCENARIOS.md" -type f -delete 2>/dev/null || true

# ── 5. 完成 ────────────────────────────────────────────────────────────────
echo -e "\n  ╔═════════════════════════════════════════════════╗"
echo -e "  ║        🚀 Installation Complete! Global Updated!        ║"
echo -e "  ╚═════════════════════════════════════════════════╝\n"
