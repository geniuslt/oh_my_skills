# Oh My Skills — 适配器构建脚本 (Adapter Build Script)
# 
# 用途：
# 将 rules/ 和 skills/ 目录下的内容编译并整理，输出到 adapters/ 目录中。
# 生成各个 AI 生态（Cursor、Copilot、Windsurf、Antigravity、Claude、Gemini）开箱即用的配置文件。
#
# 用法：
#   .\build.ps1

$ErrorActionPreference = "Stop"
$WorkingDir = $PSScriptRoot
$RulesSource = Join-Path $WorkingDir "rules"
$SkillsSource = Join-Path $WorkingDir "skills"
$AdaptersDir = Join-Path $WorkingDir "adapters"

function Write-Step($emoji, $message) {
    Write-Host "  $emoji $message"
}

# ── 1. 清理并初始化 adapters/ 目录 ──────────────────────────────────────────

if (Test-Path $AdaptersDir) {
    Remove-Item -Path $AdaptersDir -Recurse -Force | Out-Null
}
New-Item -ItemType Directory -Path $AdaptersDir -Force | Out-Null
Write-Step "🧹" "清理并初始化 adapters/ 目录"

# ── 2. 读取并合并全局 Rules ────────────────────────────────────────────────

$GlobalRulesContent = @"
# Oh My Skills — Global Rules
# 由 build.ps1 自动生成，核心内容始终生效
# ─────────────────────────────────────────────

"@

$hasRules = $false
if (Test-Path $RulesSource) {
    Get-ChildItem "$RulesSource\*.md" -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object {
        $GlobalRulesContent += "## $($_.BaseName)`n`n"
        $GlobalRulesContent += (Get-Content $_.FullName -Raw -Encoding UTF8)
        $GlobalRulesContent += "`n`n"
        $hasRules = $true
    }
}

$GlobalRulesContent += "# ─── End Oh My Skills ───`n"

# ── 3. 生成各工具适配器 ───────────────────────────────────────────────────

Write-Host "`n  📦 开始生成特定工具适配文件...`n"

# 3.1 Cursor
$CursorDir = Join-Path $AdaptersDir "cursor"
New-Item -ItemType Directory -Path $CursorDir -Force | Out-Null
if ($hasRules) {
    Set-Content -Path (Join-Path $CursorDir ".cursorrules") -Value $GlobalRulesContent -Encoding UTF8
}
if (Test-Path $SkillsSource) {
    $CursorSkillsDir = Join-Path $CursorDir ".cursor\rules"
    New-Item -ItemType Directory -Path $CursorSkillsDir -Force | Out-Null
    Copy-Item -Path "$SkillsSource\*" -Destination $CursorSkillsDir -Recurse -Force
}
Write-Step "✅" "Cursor 适配文件已生成"

# 3.2 Windsurf / Codeium
$WindsurfDir = Join-Path $AdaptersDir "windsurf"
New-Item -ItemType Directory -Path $WindsurfDir -Force | Out-Null
if ($hasRules) {
    Set-Content -Path (Join-Path $WindsurfDir ".windsurfrules") -Value $GlobalRulesContent -Encoding UTF8
}
Write-Step "✅" "Windsurf 适配文件已生成 (暂不支持项目级Skills目录，仅输出 global rules)"

# 3.3 GitHub Copilot
$CopilotDir = Join-Path $AdaptersDir "copilot"
New-Item -ItemType Directory -Path $CopilotDir -Force | Out-Null
if ($hasRules) {
    $CopilotRulesDir = Join-Path $CopilotDir ".github"
    New-Item -ItemType Directory -Path $CopilotRulesDir -Force | Out-Null
    Set-Content -Path (Join-Path $CopilotRulesDir "copilot-instructions.md") -Value $GlobalRulesContent -Encoding UTF8
}
Write-Step "✅" "GitHub Copilot 适配文件已生成"

# 3.4 Claude Code
$ClaudeDir = Join-Path $AdaptersDir "claude"
New-Item -ItemType Directory -Path $ClaudeDir -Force | Out-Null
if ($hasRules) {
    Set-Content -Path (Join-Path $ClaudeDir "CLAUDE.md") -Value $GlobalRulesContent -Encoding UTF8
}
Write-Step "✅" "Claude Code 适配文件已生成"

# 3.5 Antigravity
$AntigravityDir = Join-Path $AdaptersDir "antigravity"
New-Item -ItemType Directory -Path $AntigravityDir -Force | Out-Null
$AgRulesDir = Join-Path $AntigravityDir ".agents\rules"
$AgSkillsDir = Join-Path $AntigravityDir ".agents\skills"

New-Item -ItemType Directory -Path $AgRulesDir -Force | Out-Null
New-Item -ItemType Directory -Path $AgSkillsDir -Force | Out-Null

if ($hasRules) {
    Copy-Item -Path "$RulesSource\*" -Destination $AgRulesDir -Recurse -Force
    # Antigravity 也能识别合并的单文件，为了保险也放一份 rules.md
    Set-Content -Path (Join-Path $AgRulesDir "rules.md") -Value $GlobalRulesContent -Encoding UTF8
}
if (Test-Path $SkillsSource) {
    Copy-Item -Path "$SkillsSource\*" -Destination $AgSkillsDir -Recurse -Force
}
Write-Step "✅" "Antigravity 适配文件已生成"

# 3.6 Gemini CLI
$GeminiDir = Join-Path $AdaptersDir "gemini"
New-Item -ItemType Directory -Path $GeminiDir -Force | Out-Null
if ($hasRules) {
    Set-Content -Path (Join-Path $GeminiDir "system_prompt.txt") -Value $GlobalRulesContent -Encoding UTF8
}
Write-Step "✅" "Gemini CLI 适配文件已生成"

# ── 4. 清理测试文件（不应出现在 adapters 产物中）─────────────────────────

Get-ChildItem -Path $AdaptersDir -Recurse -Filter "TEST_SCENARIOS.md" | Remove-Item -Force
Write-Step "🧹" "已清理 adapters 中的测试文件"

# ── 5. 完成 ─────────────────────────────────────────────────────────────────────

Write-Host "`n  ╔═══════════════════════════════════╗"
Write-Host "  ║        ✅ 编译生成完成！          ║"
Write-Host "  ╚═══════════════════════════════════╝`n"
Write-Host "  各个 AI 工具的开箱即用配置文件已生成至 adapters/ 目录。"
Write-Host "  请参考 README.md 中的使用说明，将它们拖入您的工作区即可生效。`n"
