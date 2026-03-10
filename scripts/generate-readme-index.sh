#!/bin/bash
# scripts/generate-readme-index.sh

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKING_DIR="$(dirname "$DIR")"
README_PATH="$WORKING_DIR/README.md"
START_MARKER="<!-- SKILLS_INDEX_START -->"
END_MARKER="<!-- SKILLS_INDEX_END -->"

get_table_rows() {
    local target_dir=$1
    if [ ! -d "$target_dir" ]; then return; fi
    
    find "$target_dir" -name "SKILL.md" | grep -v "/\.system" | sort | while read skill_md; do
        local d=$(dirname "$skill_md")
        local rel_path=${d#"$WORKING_DIR/"}
        
        local title=$(grep -m 1 "^# " "$skill_md" | sed 's/^# //')
        title=${title#Skill: }
        if [ -z "$title" ]; then title=$(basename "$d"); fi
        
        local desc=$(awk '/^---$/{ if(c++) exit } /^description:/ { sub(/^description:[ \t]*/, ""); print }' "$skill_md")
        if [ -z "$desc" ]; then
            desc=$(grep -v "^#" "$skill_md" | grep -v "^$" | head -n 1)
        fi
        
        echo "| [$title]($rel_path/SKILL.md) | \`$rel_path\` | $desc |"
    done
}

echo "Generating skill index..."
INDEX_CONTENT=""

# Skills Categories
if [ -d "$WORKING_DIR/skills" ]; then
    for cat_dir in "$WORKING_DIR/skills"/*/; do
        if [ ! -d "$cat_dir" ]; then continue; fi
        cat_name=$(basename "$cat_dir")
        if [[ "$cat_name" == "."* ]]; then continue; fi
        
        # Only if there are SKILL.md files inside
        if find "$cat_dir" -name "SKILL.md" | grep -q .; then
            pretty_cat=$(echo "$cat_name" | sed 's/-/ /g' | awk '{for(i=1;i<=NF;i++)sub(/./,toupper(substr($i,1,1)),$i)}1')
            INDEX_CONTENT+=$'### '"$pretty_cat"$'\n\n'
            INDEX_CONTENT+=$'| 技能名称 | 目录 | 描述 |\n| :--- | :--- | :--- |\n'
            INDEX_CONTENT+=$(get_table_rows "$cat_dir")
            INDEX_CONTENT+=$'\n\n'
        fi
    done
fi

# Community
if [ -d "$WORKING_DIR/community" ]; then
    if find "$WORKING_DIR/community" -name "SKILL.md" | grep -q .; then
        INDEX_CONTENT+=$'### Community Skills\n\n'
        INDEX_CONTENT+=$'| 技能名称 | 目录 | 描述 |\n| :--- | :--- | :--- |\n'
        INDEX_CONTENT+=$(get_table_rows "$WORKING_DIR/community")
        INDEX_CONTENT+=$'\n\n'
    fi
fi

if [ -f "$README_PATH" ]; then
    if grep -q "$START_MARKER" "$README_PATH"; then
        perl -i -0777 -pe "s/$START_MARKER.*?$END_MARKER/$START_MARKER\n\n$INDEX_CONTENT$END_MARKER/s" "$README_PATH"
        echo "Successfully updated index in $README_PATH"
    else
        echo -e "\n\n## 可用技能索引\n\n$START_MARKER\n\n$INDEX_CONTENT$END_MARKER" >> "$README_PATH"
        echo "Appended Skill Index to $README_PATH"
    fi
else
    echo "Error: $README_PATH not found."
    exit 1
fi
