# scripts/generate-readme-index.ps1

$ErrorActionPreference = "Stop"
$WorkingDir = Split-Path -Parent $PSScriptRoot
$readmePath = Join-Path $WorkingDir "README.md"
$startMarker = "<!-- SKILLS_INDEX_START -->"
$endMarker = "<!-- SKILLS_INDEX_END -->"

function Get-SkillList($dir) {
    $fullDir = Join-Path $WorkingDir $dir
    if (-not (Test-Path $fullDir)) { return @() }
    
    $skills = Get-ChildItem -Path $fullDir -Filter "SKILL.md" -Recurse | Where-Object { $_.FullName -notmatch '[\\/]\.system' } | ForEach-Object {
        $skillMd = $_.FullName
        $content = Get-Content $skillMd -Raw -Encoding UTF8
        
        $title = ""
        if ($content -match '(?m)^#\s+(.+)$') {
            $title = $matches[1].Trim() -replace "^Skill:\s*", ""
        } else {
            $title = $_.Directory.Name
        }
        
        $description = ""
        if ($content -match "(?s)^---\r?\n(.+?)\r?\n---") {
             $frontmatter = $Matches[1]
             $descMatch = [regex]::Match($frontmatter, "description:\s*(.+)")
             if ($descMatch.Success) {
                 $description = $descMatch.Groups[1].Value.Trim()
             }
        }
        
        if ($description -eq "") {
            $lines = $content -split "`r?`n"
            foreach ($line in $lines) {
                if ($line.Trim() -ne "" -and $line -notmatch '^#') {
                    $description = $line.Trim()
                    break
                }
            }
        }

        # Calculate relative path components
        $relPath = $_.Directory.FullName.Substring($WorkingDir.Length + 1) -replace '\\', '/'
        $parts = $relPath -split '/'
        
        # Category is the first subfolder under 'skills' or 'community'
        $category = "Uncategorized"
        if ($parts.Length -ge 2) {
            $category = $parts[1]
        } elseif ($parts[0] -eq "community") {
            $category = "community"
        }
        
        [PSCustomObject]@{
            Title    = $title
            Category = $category
            Path     = $relPath
            Desc     = $description
            Root     = $parts[0]
        }
    }
    return $skills
}

Write-Host "Generating skill index..."

$skills = Get-SkillList "skills"
$community = Get-SkillList "community"
$allSkills = $skills + $community

if ($allSkills.Count -eq 0) {
    Write-Host "No skills found."
    exit
}

$groupedSkills = $allSkills | Group-Object Category | Sort-Object Name

$markdown = @()

foreach ($group in $groupedSkills) {
    $categoryName = $group.Name
    $tempName = $categoryName -replace '-', ' '
    $prettyCategory = (Get-Culture).TextInfo.ToTitleCase($tempName)
    if ($group.Group[0].Root -eq "community") {
        $prettyCategory = "Community Skills"
    }

    $markdown += "### $prettyCategory"
    $markdown += ""
    $markdown += "| 技能名称 | 目录 | 描述 |"
    $markdown += "| :--- | :--- | :--- |"
    
    $sortedItems = $group.Group | Sort-Object Title
    foreach ($skill in $sortedItems) {
        $markdown += "| [$($skill.Title)]($($skill.Path)/SKILL.md) | ``$($skill.Path)`` | $($skill.Desc) |"
    }
    $markdown += ""
}

$newIndex = $markdown -join "`n"

if (Test-Path $readmePath) {
    $readme = Get-Content $readmePath -Raw -Encoding UTF8
    if ($readme -match "(?s)$startMarker.*?$endMarker") {
        $updatedReadme = $readme -replace "(?s)$startMarker.*?$endMarker", "$startMarker`n`n$newIndex`n$endMarker"
        Set-Content -Path $readmePath -Value $updatedReadme -Encoding UTF8
        Write-Host "Successfully updated index in $readmePath"
    } else {
        $updatedReadme = $readme + "`n`n## 可用技能索引`n`n$startMarker`n`n$newIndex`n$endMarker"
        Set-Content -Path $readmePath -Value $updatedReadme -Encoding UTF8
        Write-Host "Appended Skill Index to $readmePath"
    }
} else {
    Write-Error "$readmePath not found."
}
