#!/bin/bash
# scripts/generate-readme-index.sh

# Resolve directory
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
WORKING_DIR="$(dirname "$DIR")"
README_PATH="$WORKING_DIR/README.md"
START_MARKER="<!-- SKILLS_INDEX_START -->"
END_MARKER="<!-- SKILLS_INDEX_END -->"

get_skills() {
    local dir=$1
    local type=$2
    local full_dir="$WORKING_DIR/$dir"
    if [ ! -d "$full_dir" ]; then return; fi
    
    for d in "$full_dir"/*/; do
        local base_d=$(basename "$d")
        # Ignore system folders
        if [[ "$base_d" == "."* ]]; then continue; fi
        
        if [ -f "$d/SKILL.md" ]; then
            # Extract title
            local title=$(grep -m 1 "^# " "$d/SKILL.md" | sed 's/^# //')
            # Remove "Skill: " prefix if exists
            title=${title#Skill: }
            if [ -z "$title" ]; then title=$base_d; fi
            
            # Extract description using awk to grab frontmatter "description: "
            local desc=$(awk '/^---$/{ if(c++) exit } /^description:/ { sub(/^description:[ \t]*/, ""); print }' "$d/SKILL.md")
            
            # Fallback if no frontmatter description
            if [ -z "$desc" ]; then
                desc=$(grep -v "^#" "$d/SKILL.md" | grep -v "^$" | head -n 1)
            fi
            
            # Output markdown table row
            echo "| [$title]($dir/$base_d/SKILL.md) | $type | \`$dir/$base_d\` | $desc |"
        fi
    done
}

echo "Generating skill index..."
INDEX_CONTENT="| 技能名称 | 类型 | 目录 | 描述 |
| :--- | :--- | :--- | :--- |
$(get_skills "skills" "Core")
$(get_skills "community" "Community")"

if [ -f "$README_PATH" ]; then
    if grep -q "$START_MARKER" "$README_PATH"; then
        # Use perl for easier multi-line replacement across OS (macOS/Linux)
        perl -i -0777 -pe "s/$START_MARKER.*?$END_MARKER/$START_MARKER\n\n$INDEX_CONTENT\n\n$END_MARKER/s" "$README_PATH"
        echo "Successfully updated index in $README_PATH"
    else
        echo -e "\n\n## 可用技能索引\n\n$START_MARKER\n\n$INDEX_CONTENT\n\n$END_MARKER" >> "$README_PATH"
        echo "Appended Skill Index to $README_PATH"
    fi
else
    echo "Error: $README_PATH not found."
    exit 1
fi
