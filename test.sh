#!/usr/bin/env bash

# Oh My Skills — Skill 结构验证脚本 (Skill Validation Script for macOS/Linux)
#
# 用途：
# 自动检查 skills/ 下所有 Skill 的结构合规性。
# Level 1 验证：YAML frontmatter、关键章节、触发关键词、测试场景文件等。
#
# 用法：
#   ./test.sh

set -e

WORKING_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_SOURCE="$WORKING_DIR/plugins"

ERROR_COUNT=0
WARN_COUNT=0
PASS_COUNT=0

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m' # No Color

test_skill() {
    local skill_dir="$1"
    local skill_name
    skill_name=$(basename "$skill_dir")
    local skill_file="$skill_dir/SKILL.md"
    local test_file="$skill_dir/TEST_SCENARIOS.md"
    local errors=()
    local warnings=()

    # ── 检查 1: SKILL.md 是否存在 ──
    if [ ! -f "$skill_file" ]; then
        errors+=("缺少 SKILL.md")
        print_result "$skill_name" 1 0 "缺少 SKILL.md" ""
        return
    fi

    local content
    content=$(cat "$skill_file")

    # ── 检查 2: YAML frontmatter ──
    if ! echo "$content" | head -1 | grep -q "^---"; then
        errors+=("缺少 YAML frontmatter (--- ... ---)")
    else
        # Extract frontmatter
        local frontmatter
        frontmatter=$(echo "$content" | sed -n '/^---$/,/^---$/p' | sed '1d;$d')

        # 检查 name 字段
        if ! echo "$frontmatter" | grep -q "name:"; then
            errors+=("YAML frontmatter 缺少 name 字段")
        fi

        # 检查 description 字段
        if ! echo "$frontmatter" | grep -q "description:"; then
            errors+=("YAML frontmatter 缺少 description 字段")
        else
            # ── 检查 3: description 长度 ──
            local desc_text
            desc_text=$(echo "$frontmatter" | grep "description:" | sed 's/description:\s*//')
            local desc_len=${#desc_text}
            if [ "$desc_len" -lt 30 ]; then
                warnings+=("description 过短 (${desc_len} 字符 < 30)，触发关键词可能不足")
            fi
        fi
    fi

    # ── 检查 4: 执行步骤章节 ──
    if ! echo "$content" | grep -qE "##\s*(执行|Step\s+[0-9]|子命令|使用方式)"; then
        warnings+=("未找到执行步骤章节 (## 执行... / ## Step ...)")
    fi

    # ── 检查 5: TEST_SCENARIOS.md ──
    if [ ! -f "$test_file" ]; then
        warnings+=("缺少 TEST_SCENARIOS.md")
    else
        if ! grep -q "##.*场景" "$test_file"; then
            warnings+=("TEST_SCENARIOS.md 中未找到测试场景 (## 场景 ...)")
        fi
    fi

    local error_count=${#errors[@]}
    local warning_count=${#warnings[@]}
    local error_detail=""
    local warning_detail=""
    local warning

    if [ "$error_count" -gt 0 ]; then
        error_detail=$(IFS="; "; echo "${errors[*]}")
    fi

    if [ "$warning_count" -gt 0 ]; then
        warning_detail="结构合规"
        for warning in "${warnings[@]}"; do
            warning_detail="${warning_detail} | ⚠️ ${warning}"
        done
    fi

    print_result "$skill_name" "$error_count" "$warning_count" "$error_detail" "$warning_detail"
}

print_result() {
    local name="$1"
    local err_count="${2:-0}"
    local warn_count="${3:-0}"
    local err_detail="${4:-}"
    local warn_detail="${5:-}"

    local padded_name
    padded_name=$(printf "%-28s" "$name")

    if [ "$err_count" -gt 0 ]; then
        ((ERROR_COUNT++))
        echo -e "  ${RED}❌ ${padded_name} — ${err_detail}${NC}"
    elif [ "$warn_count" -gt 0 ]; then
        ((WARN_COUNT++))
        ((PASS_COUNT++))
        echo -e "  ${YELLOW}✅ ${padded_name} — ${warn_detail}${NC}"
    else
        ((PASS_COUNT++))
        echo -e "  ${GREEN}✅ ${padded_name} — 全部通过${NC}"
    fi
}

# ── 主流程 ──────────────────────────────────────────────────────────────

echo ""
echo "  🧪 Oh My Skills — Skill 结构验证"
echo ""

if [ ! -d "$SKILLS_SOURCE" ]; then
    echo -e "  ${RED}❌ plugins/ 目录不存在${NC}"
    exit 1
fi

skill_dirs=()
while IFS= read -r dir; do
    [ -n "$dir" ] && skill_dirs+=("$dir")
done < <(find "$SKILLS_SOURCE" -name "SKILL.md" -exec dirname {} \; | grep -v "/\.system" | sort -u)

if [ ${#skill_dirs[@]} -eq 0 ]; then
    echo -e "  ${YELLOW}⚠️ plugins/ 下没有找到任何 Skill 目录${NC}"
    exit 0
fi

for dir in "${skill_dirs[@]}"; do
    test_skill "$dir"
done

# ── 汇总 ──

TOTAL=${#skill_dirs[@]}
echo ""
echo "  ────────────────────────────────────"
echo "  总计: ${TOTAL} 个 Skill | ✅ ${PASS_COUNT} 通过 | ⚠️ ${WARN_COUNT} 警告 | ❌ ${ERROR_COUNT} 错误"

if [ "$ERROR_COUNT" -gt 0 ]; then
    echo -e "\n  ${RED}❌ 验证未通过，请修复上述错误。${NC}\n"
    exit 1
else
    echo -e "\n  ${GREEN}✅ 所有 Skill 结构验证通过！${NC}\n"
    exit 0
fi
