# scripts/generate-readme-index.ps1

$ErrorActionPreference = "Stop"
$WorkingDir = Split-Path -Parent $PSScriptRoot
$readmePath = Join-Path $WorkingDir "README.md"
$qualityStartMarker = "<!-- QUALITY_SNAPSHOT_START -->"
$qualityEndMarker = "<!-- QUALITY_SNAPSHOT_END -->"
$startMarker = "<!-- SKILLS_INDEX_START -->"
$endMarker = "<!-- SKILLS_INDEX_END -->"

function Get-PrettyCategory($categoryName) {
    $tempName = $categoryName -replace '-', ' '
    return (Get-Culture).TextInfo.ToTitleCase($tempName)
}

function Get-WorkspaceAssessmentPath($skillDir) {
    $workspaceName = "$($skillDir.Name)-workspace"
    $workspaceDir = Join-Path $skillDir.Parent.FullName $workspaceName
    return Join-Path $workspaceDir "eval_assessment.md"
}

function Get-WorkspaceDir($skillDir) {
    $workspaceName = "$($skillDir.Name)-workspace"
    return Join-Path $skillDir.Parent.FullName $workspaceName
}

function Test-HasEvalSpec($skillDir) {
    $workspaceDir = Get-WorkspaceDir $skillDir
    return (Test-Path (Join-Path $skillDir.FullName "evals")) -or (Test-Path (Join-Path $workspaceDir "evals"))
}

function Get-VerifiedReportPath($skillDir) {
    $workspaceDir = Get-WorkspaceDir $skillDir
    $candidates = @(
        (Join-Path $skillDir.FullName "benchmark.md"),
        (Join-Path $skillDir.FullName "benchmark.json"),
        (Join-Path $skillDir.FullName "grading.json"),
        (Join-Path $skillDir.FullName "feedback.json"),
        (Join-Path $skillDir.FullName "timing.json"),
        (Join-Path $workspaceDir "benchmark.md"),
        (Join-Path $workspaceDir "benchmark.json"),
        (Join-Path $workspaceDir "grading.json"),
        (Join-Path $workspaceDir "feedback.json"),
        (Join-Path $workspaceDir "timing.json")
    )

    foreach ($candidate in $candidates) {
        if (Test-Path $candidate) {
            return $candidate
        }
    }

    return $null
}

function Get-Language($content) {
    if ($content -match '(?m)(English Summary|^##\s+English|^##\s+中文|Bilingual|双语)') {
        return "Bilingual"
    }
    if ($content -match '\p{IsCJKUnifiedIdeographs}') {
        return "ZH"
    }
    return "EN"
}

function Get-Quality($skillDir) {
    $verifiedReport = Get-VerifiedReportPath $skillDir
    if ($verifiedReport) {
        return "Eval-Verified"
    }
    if (Test-HasEvalSpec $skillDir) {
        return "Eval-Ready"
    }
    if (Test-Path (Join-Path $skillDir.FullName "TEST_SCENARIOS.md")) {
        return "Scenario-Tested"
    }
    return "Structured"
}

function Get-Evidence($skillDir, $relPath) {
    $evidence = @()
    $testsPath = Join-Path $skillDir.FullName "TEST_SCENARIOS.md"
    if (Test-Path $testsPath) {
        $evidence += "[Scenarios]($relPath/TEST_SCENARIOS.md)"
    }

    $evalsDir = Join-Path $skillDir.FullName "evals"
    if (Test-Path $evalsDir) {
        $evidence += "[Eval Spec]($relPath/evals/)"
    } else {
        $workspaceDir = Get-WorkspaceDir $skillDir
        $workspaceEvals = Join-Path $workspaceDir "evals"
        if (Test-Path $workspaceEvals) {
            $workspaceEvalsRel = $workspaceEvals.Substring($WorkingDir.Length + 1) -replace '\\', '/'
            $evidence += "[Eval Spec]($workspaceEvalsRel/)"
        }
    }

    $assessmentPath = Get-WorkspaceAssessmentPath $skillDir
    if (Test-Path $assessmentPath) {
        $assessmentRel = $assessmentPath.Substring($WorkingDir.Length + 1) -replace '\\', '/'
        $evidence += "[Review]($assessmentRel)"
    }

    $verifiedReport = Get-VerifiedReportPath $skillDir
    if ($verifiedReport) {
        $verifiedRel = $verifiedReport.Substring($WorkingDir.Length + 1) -replace '\\', '/'
        $evidence += "[Verified Report]($verifiedRel)"
    }

    if ($evidence.Count -eq 0) {
        return "-"
    }

    return ($evidence -join " · ")
}

function Escape-TableText($text) {
    return (($text -replace '\r?\n', ' ') -replace '\|', '\|' -replace '\s+', ' ').Trim()
}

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

        $relPath = $_.Directory.FullName.Substring($WorkingDir.Length + 1) -replace '\\', '/'
        $parts = $relPath -split '/'
        $category = "Uncategorized"
        if ($parts.Length -ge 2) {
            $category = $parts[1]
        }

        [PSCustomObject]@{
            Title    = Escape-TableText $title
            Category = $category
            Path     = $relPath
            Language = Get-Language $content
            Quality  = Get-Quality $_.Directory
            Evidence = Get-Evidence $_.Directory $relPath
        }
    }
    return $skills
}

function Get-QualitySnapshot() {
    $skills = Get-SkillList "skills"
    $total = $skills.Count
    $scenarioCount = ($skills | Where-Object {
        $skillRoot = Join-Path $WorkingDir $_.Path
        Test-Path (Join-Path $skillRoot "TEST_SCENARIOS.md")
    }).Count
    $evalReadyCount = ($skills | Where-Object { $_.Quality -eq "Eval-Ready" -or $_.Quality -eq "Eval-Verified" }).Count
    $evalVerifiedCount = ($skills | Where-Object { $_.Quality -eq "Eval-Verified" }).Count
    $scenarioRate = if ($total -gt 0) { [math]::Floor(($scenarioCount * 100) / $total) } else { 0 }
    $evalReadyRate = if ($total -gt 0) { [math]::Floor(($evalReadyCount * 100) / $total) } else { 0 }
    $evalVerifiedRate = if ($total -gt 0) { [math]::Floor(($evalVerifiedCount * 100) / $total) } else { 0 }

    return @(
        "- Total Skills: ``$total``"
        "- Scenario-Tested: ``$scenarioCount / $total`` (``$scenarioRate%``)"
        "- Eval-Ready: ``$evalReadyCount / $total`` (``$evalReadyRate%``)"
        "- Eval-Verified: ``$evalVerifiedCount / $total`` (``$evalVerifiedRate%``)"
        "- Smoke Signals: [CI Workflow](.github/workflows/ci.yml)"
    ) -join "`n"
}

Write-Host "Generating skill index..."

$skills = Get-SkillList "skills"
$allSkills = $skills

if ($allSkills.Count -eq 0) {
    Write-Host "No skills found."
    exit
}

$groupedSkills = $allSkills | Group-Object Category | Sort-Object Name

$markdown = @()

foreach ($group in $groupedSkills) {
    $categoryName = $group.Name
    $prettyCategory = Get-PrettyCategory $categoryName

    $markdown += "### $prettyCategory"
    $markdown += ""
    $markdown += "| 技能名称 | Language | Quality | Evidence |"
    $markdown += "| :--- | :--- | :--- | :--- |"
    
    $sortedItems = $group.Group | Sort-Object Title
    foreach ($skill in $sortedItems) {
        $markdown += "| [$($skill.Title)]($($skill.Path)/SKILL.md) | ``$($skill.Language)`` | ``$($skill.Quality)`` | $($skill.Evidence) |"
    }
    $markdown += ""
}

$newIndex = $markdown -join "`n"
$qualitySnapshot = Get-QualitySnapshot

if (Test-Path $readmePath) {
    $readme = Get-Content $readmePath -Raw -Encoding UTF8
    if ($readme -match "(?s)$qualityStartMarker.*?$qualityEndMarker") {
        $readme = $readme -replace "(?s)$qualityStartMarker.*?$qualityEndMarker", "$qualityStartMarker`n`n$qualitySnapshot`n$qualityEndMarker"
    }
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
