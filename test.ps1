# Oh My Skills — Skill 结构验证脚本 (Skill Validation Script)
#
# 用途：
# 自动检查 skills/ 下所有 Skill 的结构合规性。
# Level 1 验证：YAML frontmatter、关键章节、触发关键词、测试场景文件等。
#
# 用法：
#   .\test.ps1

$ErrorActionPreference = "Stop"
$WorkingDir = $PSScriptRoot
$SkillsSource = Join-Path $WorkingDir "plugins"

$ErrorCount = 0
$WarnCount = 0
$PassCount = 0
$Results = @()

function Test-Skill($skillDir) {
    $skillName = Split-Path $skillDir -Leaf
    $skillFile = Join-Path $skillDir "SKILL.md"
    $testFile = Join-Path $skillDir "TEST_SCENARIOS.md"
    $errors = @()
    $warnings = @()

    # ── 检查 1: SKILL.md 是否存在 ──
    if (-not (Test-Path $skillFile)) {
        $errors += "缺少 SKILL.md"
        return @{ Name = $skillName; Errors = $errors; Warnings = $warnings }
    }

    $content = Get-Content $skillFile -Raw -Encoding UTF8

    # ── 检查 2: YAML frontmatter ──
    if ($content -notmatch "(?s)^---\r?\n(.+?)\r?\n---") {
        $errors += "缺少 YAML frontmatter (--- ... ---)"
    } else {
        $frontmatter = $Matches[1]

        # 检查 name 字段
        if ($frontmatter -notmatch "name:\s*\S+") {
            $errors += "YAML frontmatter 缺少 name 字段"
        }

        # 检查 description 字段
        if ($frontmatter -notmatch "description:\s*\S+") {
            $errors += "YAML frontmatter 缺少 description 字段"
        } else {
            # ── 检查 3: description 长度 ──
            $descMatch = [regex]::Match($frontmatter, "description:\s*(.+)")
            if ($descMatch.Success) {
                $descText = $descMatch.Groups[1].Value.Trim()
                if ($descText.Length -lt 30) {
                    $warnings += "description 过短 ($($descText.Length) 字符 < 30)，触发关键词可能不足"
                }
            }
        }
    }

    # ── 检查 4: 执行步骤章节 ──
    if ($content -notmatch "##\s*(执行|Step\s+\d|子命令|使用方式)") {
        $warnings += "未找到执行步骤章节 (## 执行... / ## Step ...)"
    }

    # ── 检查 5: TEST_SCENARIOS.md ──
    if (-not (Test-Path $testFile)) {
        $warnings += "缺少 TEST_SCENARIOS.md"
    } else {
        $testContent = Get-Content $testFile -Raw -Encoding UTF8
        if ($testContent -notmatch "##\s*场景") {
            $warnings += "TEST_SCENARIOS.md 中未找到测试场景 (## 场景 ...)"
        }
    }

    return @{ Name = $skillName; Errors = $errors; Warnings = $warnings }
}

# ── 主流程 ──────────────────────────────────────────────────────────────

Write-Host "`n  🧪 Oh My Skills — Skill 结构验证`n"

if (-not (Test-Path $SkillsSource)) {
    Write-Host "  ❌ skills/ 目录不存在" -ForegroundColor Red
    exit 1
}

$skillDirs = Get-ChildItem -Path $SkillsSource -Filter "SKILL.md" -Recurse | Select-Object -ExpandProperty Directory | Where-Object { $_.FullName -notmatch "\\\.system" } | Sort-Object Name -Unique

if ($skillDirs.Count -eq 0) {
    Write-Host "  ⚠️ skills/ 下没有找到任何 Skill 目录" -ForegroundColor Yellow
    exit 0
}

foreach ($dir in $skillDirs) {
    $result = Test-Skill $dir.FullName

    if ($result.Errors.Count -gt 0) {
        $ErrorCount++
        $icon = "❌"
        $color = "Red"
        $detail = ($result.Errors -join "; ")
    } elseif ($result.Warnings.Count -gt 0) {
        $WarnCount++
        $PassCount++
        $icon = "✅"
        $color = "Yellow"
        $detail = "结构合规 | ⚠️ " + ($result.Warnings -join "; ⚠️ ")
    } else {
        $PassCount++
        $icon = "✅"
        $color = "Green"
        $detail = "全部通过"
    }

    $line = "  $icon $($result.Name.PadRight(28)) — $detail"
    Write-Host $line -ForegroundColor $color
}

# ── 汇总 ──

Write-Host "`n  ────────────────────────────────────"
Write-Host "  总计: $($skillDirs.Count) 个 Skill | ✅ $PassCount 通过 | ⚠️ $WarnCount 警告 | ❌ $ErrorCount 错误"

if ($ErrorCount -gt 0) {
    Write-Host "`n  ❌ 验证未通过，请修复上述错误。`n" -ForegroundColor Red
    exit 1
} else {
    Write-Host "`n  ✅ 所有 Skill 结构验证通过！`n" -ForegroundColor Green
    exit 0
}
