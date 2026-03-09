# scripts/generate-readme-index.ps1
# This script scans the skills/ and community/ directories for SKILL.md files
# and updates the README.md with an indexed list.

$ErrorActionPreference = "Stop"
$WorkingDir = Split-Path -Parent $PSScriptRoot
$readmePath = Join-Path $WorkingDir "README.md"
$startMarker = "<!-- SKILLS_INDEX_START -->"
$endMarker = "<!-- SKILLS_INDEX_END -->"

function Get-SkillList($dir, $type) {
    $fullDir = Join-Path $WorkingDir $dir
    if (-not (Test-Path $fullDir)) { return @() }
    
    $skills = Get-ChildItem -Path $fullDir -Directory | Where-Object { $_.Name -ne ".system" } | ForEach-Object {
        $skillPath = $_.FullName
        $skillMd = Join-Path $skillPath "SKILL.md"
        
        if (Test-Path $skillMd) {
            $content = Get-Content $skillMd -Raw -Encoding UTF8
            $title = ""
            if ($content -match '(?m)^#\s+(.+)$') {
                $title = $matches[1].Trim()
                # Remove "Skill: " prefix if exists
                $title = $title -replace "^Skill:\s*", ""
            } else {
                $title = $_.Name
            }
            
            # Extract description from frontmatter if possible
            $description = ""
            if ($content -match "(?s)^---\r?\n(.+?)\r?\n---") {
                 $frontmatter = $Matches[1]
                 $descMatch = [regex]::Match($frontmatter, "description:\s*(.+)")
                 if ($descMatch.Success) {
                     $description = $descMatch.Groups[1].Value.Trim()
                 }
            }
            
            # fallback to first non-empty line after title
            if ($description -eq "") {
                $lines = $content -split "`r?`n"
                foreach ($line in $lines) {
                    if ($line.Trim() -ne "" -and $line -notmatch '^#') {
                        $description = $line.Trim()
                        break
                    }
                }
            }
            
            [PSCustomObject]@{
                Title = $title
                Dir   = $_.Name
                Path  = "$dir/$($_.Name)"
                Type  = $type
                Desc  = $description
            }
        }
    }
    return $skills
}

Write-Host "Generating skill index..."

$coreSkills = Get-SkillList "skills" "Core"
$communitySkills = Get-SkillList "community" "Community"
$allSkills = $coreSkills + $communitySkills

if ($allSkills.Count -eq 0) {
    Write-Host "No skills found."
    exit
}

$markdown = @()
$markdown += "| 技能名称 | 类型 | 目录 | 描述 |"
$markdown += "| :--- | :--- | :--- | :--- |"

foreach ($skill in $allSkills) {
    $markdown += "| [$($skill.Title)]($($skill.Path)/SKILL.md) | $($skill.Type) | ``$($skill.Path)`` | $($skill.Desc) |"
}

$newIndex = $markdown -join "`n"

if (Test-Path $readmePath) {
    $readme = Get-Content $readmePath -Raw -Encoding UTF8
    if ($readme -match "(?s)$startMarker.*?$endMarker") {
        $updatedReadme = $readme -replace "(?s)$startMarker.*?$endMarker", "$startMarker`n`n$newIndex`n`n$endMarker"
        Set-Content -Path $readmePath -Value $updatedReadme -Encoding UTF8
        Write-Host "Successfully updated index in $readmePath"
    } else {
        # If markers don't exist, append to end
        $updatedReadme = $readme + "`n`n## 可用技能索引`n`n$startMarker`n`n$newIndex`n`n$endMarker"
        Set-Content -Path $readmePath -Value $updatedReadme -Encoding UTF8
        Write-Host "Appended Skill Index to $readmePath"
    }
} else {
    Write-Error "$readmePath not found."
}
