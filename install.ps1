# Oh My Skills — 全局安装脚本 (Global Install Script)
# 
# 用途：
# 将 rules/ 和 skills/ 目录下的内容编译并整理，不仅输出到 adapters/ 目录中，
# 还会将其通过【安全融合（Merge-Add）】的方式分发到本机的各个 AI 助手全局目录。
#
# 用法：
#   .\install.ps1

$ErrorActionPreference = "Stop"
$WorkingDir = $PSScriptRoot
$RulesSource = Join-Path $WorkingDir "rules"
$PluginsSource = Join-Path $WorkingDir "plugins"
$SkillsSource = $PluginsSource  # backward compat alias
$BinDir = Join-Path $WorkingDir "bin"
$HomeDir = $env:USERPROFILE

function Write-Step($emoji, $message) {
    Write-Host "  $emoji $message"
}

# ── 0. 辅助函数 ──────────────────────────────────────────────────────────

function Merge-GlobalRules($TargetFile, $Content) {
    $startMarker = "# ─── Begin Oh My Skills ───"
    $endMarker = "# ─── End Oh My Skills ───"
    
    $fullContent = "$startMarker`n$Content`n$endMarker"
    
    $parentDir = Split-Path $TargetFile -Parent
    if (-not (Test-Path $parentDir)) {
        New-Item -ItemType Directory -Path $parentDir -Force | Out-Null
    }

    if (-not (Test-Path $TargetFile)) {
        New-Item -ItemType File -Path $TargetFile -Force | Out-Null
        Set-Content -Path $TargetFile -Value $fullContent -Encoding UTF8
        return
    }
    
    $original = Get-Content $TargetFile -Raw -Encoding UTF8
    if ($original -match "(?s)$startMarker.*?$endMarker") {
        $updated = $original -replace "(?s)$startMarker.*?$endMarker", $fullContent
        Set-Content -Path $TargetFile -Value $updated -Encoding UTF8
    } else {
        $updated = $original + "`n`n" + $fullContent
        Set-Content -Path $TargetFile -Value $updated -Encoding UTF8
    }
}

function Merge-Skills($TargetDir) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }
    # Scan plugins/*/skills/*/ and copy each skill directory
    Get-ChildItem -Path $PluginsSource -Directory | ForEach-Object {
        $skillsDir = Join-Path $_.FullName "skills"
        if (Test-Path $skillsDir) {
            Get-ChildItem -Path $skillsDir -Directory | ForEach-Object {
                $dest = Join-Path $TargetDir $_.Name
                if (Test-Path $dest) {
                    Remove-Item -Path $dest -Recurse -Force | Out-Null
                }
                Copy-Item -Path $_.FullName -Destination $dest -Recurse -Force
            }
        }
    }
}

function Merge-Skills-Flat($TargetDir) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }

    Get-ChildItem -Path $PluginsSource -Filter "SKILL.md" -Recurse | Where-Object {
        $_.Directory.Name -ne ".claude-plugin"
    } | ForEach-Object {
        $skillDir = $_.Directory
        $skillName = $skillDir.Name
        if ($skillName -ne "skills") {
            $dest = Join-Path $TargetDir $skillName
            if (Test-Path $dest) {
                Remove-Item -Path $dest -Recurse -Force | Out-Null
            }
            Copy-Item -Path $skillDir.FullName -Destination $dest -Recurse -Force
        }
    }
}

function Merge-Rules($TargetDir) {
    if (-not (Test-Path $TargetDir)) {
        New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    }
    Copy-Item -Path "$RulesSource\*" -Destination $TargetDir -Recurse -Force
}

# ── 1. 清理并初始化 bin/ 目录 ──────────────────────────────────────────

if (Test-Path $BinDir) {
    Remove-Item -Path $BinDir -Recurse -Force | Out-Null
}
New-Item -ItemType Directory -Path $BinDir -Force | Out-Null
Write-Step "🧹" "清理并初始化 bin/ 目录"

# ── 2. 读取并合并全局 Rules ────────────────────────────────────────────────

$GlobalRulesContent = @"
# Oh My Skills — Global Rules
# 由 install.ps1 自动生成，核心内容始终生效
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

# ── 3. 产物生成与全局安装 ───────────────────────────────────────────────────

Write-Host "`n  📦 开始生成特定工具适配文件并执行全局安装 (Global Install)...`n"

# 3.1 Cursor
$CursorAdapter = Join-Path $BinDir "cursor"
New-Item -ItemType Directory -Path $CursorAdapter -Force | Out-Null
if ($hasRules) { Set-Content -Path (Join-Path $CursorAdapter ".cursorrules") -Value $GlobalRulesContent -Encoding UTF8 }
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $CursorAdapter ".cursor\rules") }
# Global Install:
$CursorGlobal = Join-Path $HomeDir ".cursor"
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $CursorGlobal "skills") }
Write-Step "✅" "Cursor 适配文件已生成，全局 Skills 已合并"

# 3.2 Windsurf / Codeium
$WindsurfAdapter = Join-Path $BinDir "windsurf"
New-Item -ItemType Directory -Path $WindsurfAdapter -Force | Out-Null
if ($hasRules) { Set-Content -Path (Join-Path $WindsurfAdapter ".windsurfrules") -Value $GlobalRulesContent -Encoding UTF8 }
Write-Step "✅" "Windsurf 适配文件已生成"

# 3.3 GitHub Copilot
$CopilotAdapter = Join-Path $BinDir "copilot"
$CopilotGithub = Join-Path $CopilotAdapter ".github"
New-Item -ItemType Directory -Path $CopilotGithub -Force | Out-Null
if ($hasRules) { Set-Content -Path (Join-Path $CopilotGithub "copilot-instructions.md") -Value $GlobalRulesContent -Encoding UTF8 }
# Global Install:
$CopilotGlobal = Join-Path $HomeDir ".copilot"
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $CopilotGlobal "skills") }
Write-Step "✅" "GitHub Copilot 适配文件已生成，全局 Skills 已合并"

# 3.4 Claude Code
$ClaudeAdapter = Join-Path $BinDir "claude"
New-Item -ItemType Directory -Path $ClaudeAdapter -Force | Out-Null
if ($hasRules) { Set-Content -Path (Join-Path $ClaudeAdapter "CLAUDE.md") -Value $GlobalRulesContent -Encoding UTF8 }
# Global Install:
$ClaudeGlobal = Join-Path $HomeDir ".claude"
if ($hasRules) { Merge-GlobalRules (Join-Path $ClaudeGlobal "CLAUDE.md") $GlobalRulesContent }
if (Test-Path $PluginsSource) { Merge-Skills-Flat (Join-Path $ClaudeGlobal "skills") }
Write-Step "✅" "Claude Code 适配文件已生成，全局配置及 Skills 已合并 (Flattened 扁平化处理)"

# 3.5 Antigravity
$AntigravityAdapter = Join-Path $BinDir "antigravity\.agents"
if ($hasRules) { Merge-Rules (Join-Path $AntigravityAdapter "rules") }
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $AntigravityAdapter "skills") }
# Global Install:
$AntigravityGlobal = Join-Path $HomeDir ".agents"
if ($hasRules) { Merge-Rules (Join-Path $AntigravityGlobal "rules") }
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $AntigravityGlobal "skills") }
Write-Step "✅" "Antigravity 适配文件已生成，全局配置及 Skills 已合并"

# 3.6 Gemini CLI
$GeminiAdapter = Join-Path $BinDir "gemini"
New-Item -ItemType Directory -Path $GeminiAdapter -Force | Out-Null
if ($hasRules) { Set-Content -Path (Join-Path $GeminiAdapter "system_prompt.txt") -Value $GlobalRulesContent -Encoding UTF8 }
# Global Install:
$GeminiGlobal = Join-Path $HomeDir ".gemini"
if ($hasRules) { Merge-GlobalRules (Join-Path $GeminiGlobal "system_prompt.txt") $GlobalRulesContent }
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $GeminiGlobal "skills") }
Write-Step "✅" "Gemini CLI 适配文件已生成，全局配置及 Skills 已合并"

# 3.7 Roo Code / Codex
$CodexAdapter = Join-Path $BinDir "codex"
New-Item -ItemType Directory -Path $CodexAdapter -Force | Out-Null
if ($hasRules) { 
    Set-Content -Path (Join-Path $CodexAdapter ".roorules") -Value $GlobalRulesContent -Encoding UTF8
    
    $CodexAgentsDir = Join-Path $CodexAdapter ".codex"
    New-Item -ItemType Directory -Path $CodexAgentsDir -Force | Out-Null
    Set-Content -Path (Join-Path $CodexAgentsDir "AGENTS.md") -Value $GlobalRulesContent -Encoding UTF8
}

# Global Install (Roo Code):
$RooGlobal = Join-Path $HomeDir ".roo"
$RooRulesGlobal = Join-Path $RooGlobal "rules"
if (-not (Test-Path $RooRulesGlobal)) { New-Item -ItemType Directory -Path $RooRulesGlobal -Force | Out-Null }
if ($hasRules) { Set-Content -Path (Join-Path $RooRulesGlobal "oh_my_skills_global.md") -Value $GlobalRulesContent -Encoding UTF8 }
if (Test-Path $PluginsSource) { Merge-Skills (Join-Path $RooGlobal "skills") }

# Global Install (Codex plugin):
$CodexGlobal = Join-Path $HomeDir ".codex"
if (-not (Test-Path $CodexGlobal)) { New-Item -ItemType Directory -Path $CodexGlobal -Force | Out-Null }
if ($hasRules) { Merge-GlobalRules (Join-Path $CodexGlobal "AGENTS.md") $GlobalRulesContent }

Write-Step "✅" "Roo Code & Codex 适配文件已生成，全局配置及 Skills 已合并"

# ── 4. 清理测试文件 ────────────────────────────────────────────────────────
Get-ChildItem -Path $BinDir -Recurse -Filter "TEST_SCENARIOS.md" | Remove-Item -Force
Write-Step "🧹" "已清理 bin/ 中的测试文件"

# ── 5. 完成 ────────────────────────────────────────────────────────────────

Write-Host "`n  ╔═════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "  ║        🚀 Installation Complete! Global Updated!        ║" -ForegroundColor Green
Write-Host "  ╚═════════════════════════════════════════════════╝`n" -ForegroundColor Green
Write-Host "  各工具开箱即用配置文件生成至 bin/ 目录。"
Write-Host "  并已【合并式无感覆盖】本机用户态大模型配置目录: ~/.claude, ~/.copilot, ~/.cursor, ~/.gemini, ~/.agents, ~/.roo, ~/.codex 等`n"
