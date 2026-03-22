#!/bin/bash
# scripts/generate-readme-index.sh

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKING_DIR="$(dirname "$DIR")"
README_PATH="$WORKING_DIR/README.md"
QUALITY_START_MARKER="<!-- QUALITY_SNAPSHOT_START -->"
QUALITY_END_MARKER="<!-- QUALITY_SNAPSHOT_END -->"
START_MARKER="<!-- SKILLS_INDEX_START -->"
END_MARKER="<!-- SKILLS_INDEX_END -->"

get_pretty_category() {
    local cat_name="$1"
    printf '%s\n' "$cat_name" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++)sub(/./,toupper(substr($i,1,1)),$i)}1'
}

escape_table_text() {
    printf '%s' "$1" | tr '\n' ' ' | sed 's/^ *//; s/ *$//; s/|/\\|/g'
}

get_title() {
    local skill_md="$1"
    local skill_dir
    skill_dir=$(dirname "$skill_md")
    local title
    title=$(grep -m 1 "^# " "$skill_md" | sed 's/^# //')
    title=${title#Skill: }
    if [ -z "$title" ]; then
        title=$(basename "$skill_dir")
    fi
    printf '%s\n' "$title"
}

get_description() {
    local skill_md="$1"
    local desc
    desc=$(awk '/^---$/{ if(c++) exit } /^description:/ { sub(/^description:[ \t]*/, ""); print }' "$skill_md")
    if [ -z "$desc" ]; then
        desc=$(grep -v "^#" "$skill_md" | grep -v "^$" | head -n 1)
    fi
    escape_table_text "$desc"
}

detect_language() {
    local skill_md="$1"
    if grep -Eq '(^|[[:space:]])(English Summary|## English|## 中文|Bilingual|双语)([[:space:]]|$)' "$skill_md"; then
        printf '%s\n' "Bilingual"
    elif grep -q '[一-龥]' "$skill_md"; then
        printf '%s\n' "ZH"
    else
        printf '%s\n' "EN"
    fi
}

get_workspace_dir() {
    local skill_dir="$1"
    local parent_dir
    parent_dir=$(dirname "$skill_dir")
    local skill_name
    skill_name=$(basename "$skill_dir")
    printf '%s\n' "$parent_dir/${skill_name}-workspace"
}

has_eval_spec() {
    local skill_dir="$1"
    local workspace_dir
    workspace_dir=$(get_workspace_dir "$skill_dir")

    if [ -d "$skill_dir/evals" ] || [ -d "$workspace_dir/evals" ]; then
        return 0
    fi

    return 1
}

find_verified_report() {
    local skill_dir="$1"
    local workspace_dir
    workspace_dir=$(get_workspace_dir "$skill_dir")
    local candidates=(
        "$skill_dir/benchmark.md"
        "$skill_dir/benchmark.json"
        "$skill_dir/grading.json"
        "$skill_dir/feedback.json"
        "$skill_dir/timing.json"
        "$workspace_dir/benchmark.md"
        "$workspace_dir/benchmark.json"
        "$workspace_dir/grading.json"
        "$workspace_dir/feedback.json"
        "$workspace_dir/timing.json"
    )
    local candidate

    for candidate in "${candidates[@]}"; do
        if [ -f "$candidate" ]; then
            printf '%s\n' "$candidate"
            return 0
        fi
    done

    return 1
}

detect_quality() {
    local skill_dir="$1"
    if find_verified_report "$skill_dir" >/dev/null; then
        printf '%s\n' "Eval-Verified"
    elif has_eval_spec "$skill_dir"; then
        printf '%s\n' "Eval-Ready"
    elif [ -f "$skill_dir/TEST_SCENARIOS.md" ]; then
        printf '%s\n' "Scenario-Tested"
    else
        printf '%s\n' "Structured"
    fi
}

get_evidence_links() {
    local skill_dir="$1"
    local rel_path=${skill_dir#"$WORKING_DIR/"}
    local workspace_dir
    workspace_dir=$(get_workspace_dir "$skill_dir")
    local workspace_rel=${workspace_dir#"$WORKING_DIR/"}
    local verified_report
    verified_report=$(find_verified_report "$skill_dir" 2>/dev/null || true)
    local evidence=()

    if [ -f "$skill_dir/TEST_SCENARIOS.md" ]; then
        evidence+=("[Scenarios]($rel_path/TEST_SCENARIOS.md)")
    fi
    if [ -d "$skill_dir/evals" ]; then
        evidence+=("[Eval Spec]($rel_path/evals/)")
    elif [ -d "$workspace_dir/evals" ]; then
        evidence+=("[Eval Spec]($workspace_rel/evals/)")
    fi
    if [ -f "$workspace_dir/eval_assessment.md" ]; then
        evidence+=("[Review]($workspace_rel/eval_assessment.md)")
    fi
    if [ -n "$verified_report" ]; then
        evidence+=("[Verified Report](${verified_report#"$WORKING_DIR/"})")
    fi

    if [ ${#evidence[@]} -eq 0 ]; then
        printf '%s\n' "-"
    else
        local joined="${evidence[0]}"
        local i
        for ((i = 1; i < ${#evidence[@]}; i++)); do
            joined+=" · ${evidence[$i]}"
        done
        printf '%s\n' "$joined"
    fi
}

get_table_rows() {
    local target_dir=$1
    if [ ! -d "$target_dir" ]; then return; fi

    find "$target_dir" -name "SKILL.md" | grep -v "/\.system" | sort | while read -r skill_md; do
        local skill_dir
        skill_dir=$(dirname "$skill_md")
        local title
        title=$(escape_table_text "$(get_title "$skill_md")")
        local language
        language=$(detect_language "$skill_md")
        local quality
        quality=$(detect_quality "$skill_dir")
        local evidence
        evidence=$(get_evidence_links "$skill_dir")

        echo "| [$title](${skill_dir#"$WORKING_DIR/"}/SKILL.md) | \`$language\` | \`$quality\` | $evidence |"
    done
}

build_quality_snapshot() {
    local total_skills
    total_skills=$(find "$WORKING_DIR/skills" -name "SKILL.md" | grep -v "/\.system" | wc -l | tr -d ' ')
    local tests_count
    tests_count=$(find "$WORKING_DIR/skills" -name "TEST_SCENARIOS.md" | wc -l | tr -d ' ')
    local eval_ready_count
    eval_ready_count=$(
        {
            find "$WORKING_DIR/skills" -name "SKILL.md" | grep -v "/\.system" | sort | while read -r skill_md; do
                local skill_dir
                skill_dir=$(dirname "$skill_md")
                if has_eval_spec "$skill_dir"; then
                    echo "$skill_dir"
                fi
            done
        } | sort -u | wc -l | tr -d ' '
    )
    local eval_verified_count
    eval_verified_count=$(
        {
            find "$WORKING_DIR/skills" -name "SKILL.md" | grep -v "/\.system" | sort | while read -r skill_md; do
                local skill_dir
                skill_dir=$(dirname "$skill_md")
                if find_verified_report "$skill_dir" >/dev/null; then
                    echo "$skill_dir"
                fi
            done
        } | sort -u | wc -l | tr -d ' '
    )

    local tests_percent=0
    local eval_ready_percent=0
    local eval_verified_percent=0
    if [ "$total_skills" -gt 0 ]; then
        tests_percent=$((tests_count * 100 / total_skills))
        eval_ready_percent=$((eval_ready_count * 100 / total_skills))
        eval_verified_percent=$((eval_verified_count * 100 / total_skills))
    fi

    cat <<EOF
- Total Skills: \`$total_skills\`
- Scenario-Tested: \`$tests_count / $total_skills\` (\`$tests_percent%\`)
- Eval-Ready: \`$eval_ready_count / $total_skills\` (\`$eval_ready_percent%\`)
- Eval-Verified: \`$eval_verified_count / $total_skills\` (\`$eval_verified_percent%\`)
- Smoke Signals: [CI Workflow](.github/workflows/ci.yml)
EOF
}

replace_block() {
    local file_path="$1"
    local start_marker="$2"
    local end_marker="$3"
    local replacement="$4"

    FILE_PATH="$file_path" START_MARKER_VALUE="$start_marker" END_MARKER_VALUE="$end_marker" REPLACEMENT_VALUE="$replacement" python3 - <<'PY'
from pathlib import Path
import os
import sys

file_path = Path(os.environ["FILE_PATH"])
start_marker = os.environ["START_MARKER_VALUE"]
end_marker = os.environ["END_MARKER_VALUE"]
replacement = os.environ["REPLACEMENT_VALUE"].rstrip("\n")

text = file_path.read_text(encoding="utf-8")
start_index = text.find(start_marker)
if start_index == -1:
    sys.exit(2)

end_index = text.find(end_marker, start_index)
if end_index == -1:
    sys.exit(2)

end_index += len(end_marker)
updated = (
    text[:start_index]
    + start_marker
    + "\n\n"
    + replacement
    + "\n\n"
    + end_marker
    + text[end_index:]
)
file_path.write_text(updated, encoding="utf-8")
PY
}

echo "Generating skill index..."
INDEX_CONTENT=""
QUALITY_CONTENT=$(build_quality_snapshot)

if [ -d "$WORKING_DIR/skills" ]; then
    for cat_dir in "$WORKING_DIR/skills"/*/; do
        if [ ! -d "$cat_dir" ]; then continue; fi
        cat_name=$(basename "$cat_dir")
        if [[ "$cat_name" == "."* ]]; then continue; fi

        if find "$cat_dir" -name "SKILL.md" | grep -q .; then
            pretty_cat=$(get_pretty_category "$cat_name")
            INDEX_CONTENT+=$'### '"$pretty_cat"$'\n\n'
            INDEX_CONTENT+=$'| 技能名称 | Language | Quality | Evidence |\n| :--- | :--- | :--- | :--- |\n'
            INDEX_CONTENT+=$(get_table_rows "$cat_dir")
            INDEX_CONTENT+=$'\n\n'
        fi
    done
fi

if [ -f "$README_PATH" ]; then
    if grep -q "$QUALITY_START_MARKER" "$README_PATH"; then
        replace_block "$README_PATH" "$QUALITY_START_MARKER" "$QUALITY_END_MARKER" "$QUALITY_CONTENT"
    fi
    if grep -q "$START_MARKER" "$README_PATH"; then
        replace_block "$README_PATH" "$START_MARKER" "$END_MARKER" "$INDEX_CONTENT"
        echo "Successfully updated index in $README_PATH"
    else
        echo -e "\n\n## 可用技能索引\n\n$START_MARKER\n\n$INDEX_CONTENT$END_MARKER" >> "$README_PATH"
        echo "Appended Skill Index to $README_PATH"
    fi
else
    echo "Error: $README_PATH not found."
    exit 1
fi
