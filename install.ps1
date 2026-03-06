# Oh My Skills — Windows 安装脚本
# 通过 Junction（目录连接）将 skills/ 分发到各工具的用户级目录
#
# 用法：
#   .\install.ps1                           # 全局安装（用户级）
#   .\install.ps1 -Project C:\my\project     # 在指定项目中安装（Antigravity 等）
#   .\install.ps1 -Uninstall                 # 移除所有全局链接

param(
    [switch]$Uninstall,
    [string]$Project
)

$ErrorActionPreference = "Stop"
$SkillsSource = Join-Path $PSScriptRoot "skills"
$RulesSource = Join-Path $PSScriptRoot "rules"

# ── 工具目录映射 ──────────────────────────────────────────────────────────────

$ToolTargets = @(
    @{ Name = "Claude Code";     Path = "$HOME\.claude\skills" },
    @{ Name = "GitHub Copilot";  Path = "$HOME\.copilot\skills" },
    @{ Name = "Cursor";          Path = "$HOME\.cursor\skills" },
    @{ Name = "Gemini CLI";      Path = "$HOME\.gemini\skills" },
    @{ Name = "OpenAI Codex";    Path = "$HOME\.codex\skills" }
)

# ── 辅助函数 ──────────────────────────────────────────────────────────────────

function Write-Step($emoji, $message) {
    Write-Host "  $emoji $message"
}

function New-Junction($target, $source) {
    $parent = Split-Path $target -Parent
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    # 如果目标已存在
    if (Test-Path $target) {
        $item = Get-Item $target -Force
        if ($item.LinkType -eq "Junction") {
            # 已经是 Junction，检查是否指向正确位置
            $existingTarget = $item.Target
            if ($existingTarget -eq $source) {
                return "skip"
            }
            # 指向错误位置，删除重建
            $item.Delete()
        } else {
            # 是普通目录，备份后删除
            $backupPath = "$target.bak.$(Get-Date -Format 'yyyyMMddHHmm')"
            Move-Item $target $backupPath
            Write-Step "⚠️" "已有目录已备份到 $backupPath"
        }
    }
    cmd /c mklink /J "$target" "$source" | Out-Null
    return "created"
}

function Remove-Junction($target) {
    if (Test-Path $target) {
        $item = Get-Item $target -Force
        if ($item.LinkType -eq "Junction") {
            $item.Delete()
            return $true
        }
    }
    return $false
}

# ── 全局 Rules 合并函数 ──────────────────────────────────────────────────────

function Merge-Rules($targetFile) {
    $header = @"
# Oh My Skills — Global Rules
# 由 install.ps1 自动生成，请勿手动编辑此区块
# 源文件：$RulesSource
# ─────────────────────────────────────────────

"@
    $rulesContent = ""
    Get-ChildItem "$RulesSource\*.md" -ErrorAction SilentlyContinue | Sort-Object Name | ForEach-Object {
        $rulesContent += "## $($_.BaseName)`n`n"
        $rulesContent += (Get-Content $_.FullName -Raw -Encoding UTF8)
        $rulesContent += "`n`n"
    }

    $fullContent = $header + $rulesContent

    $parent = Split-Path $targetFile -Parent
    if (-not (Test-Path $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }

    # 如果目标文件已存在，保留非 oh_my_skills 的内容
    if (Test-Path $targetFile) {
        $existing = Get-Content $targetFile -Raw -Encoding UTF8
        $marker = "# Oh My Skills — Global Rules"
        $endMarker = "# ─── End Oh My Skills ───"
        
        if ($existing -match [regex]::Escape($marker)) {
            # 替换已有区块
            $pattern = "(?s)" + [regex]::Escape($marker) + ".*?" + [regex]::Escape($endMarker)
            $replacement = $fullContent + "`n$endMarker"
            $newContent = $existing -replace $pattern, $replacement
            Set-Content $targetFile $newContent -Encoding UTF8 -NoNewline
        } else {
            # 追加到文件末尾
            $newContent = $existing.TrimEnd() + "`n`n" + $fullContent + "`n$endMarker`n"
            Set-Content $targetFile $newContent -Encoding UTF8 -NoNewline
        }
    } else {
        $newContent = $fullContent + "`n$endMarker`n"
        Set-Content $targetFile $newContent -Encoding UTF8 -NoNewline
    }
}

# ── 主逻辑 ────────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "  ╔═══════════════════════════════════╗"
Write-Host "  ║     🎯 Oh My Skills Installer     ║"
Write-Host "  ╚═══════════════════════════════════╝"
Write-Host ""

if ($Uninstall) {
    Write-Host "  🗑️  正在卸载..."
    Write-Host ""
    
    foreach ($tool in $ToolTargets) {
        if (Remove-Junction $tool.Path) {
            Write-Step "✅" "$($tool.Name): 已移除 Junction"
        } else {
            Write-Step "⏭️" "$($tool.Name): 未找到 Junction，跳过"
        }
    }
    
    Write-Host ""
    Write-Host "  ✅ 卸载完成（全局 Rules 需手动清理）"
    Write-Host ""
    exit 0
}

# ── 安装 Skills ───────────────────────────────────────────────────────────────

Write-Host "  📦 分发 Skills..."
Write-Host ""

foreach ($tool in $ToolTargets) {
    $result = New-Junction $tool.Path $SkillsSource
    switch ($result) {
        "created" { Write-Step "✅" "$($tool.Name): Junction 已创建 → $($tool.Path)" }
        "skip"    { Write-Step "⏭️" "$($tool.Name): 已是最新，跳过" }
    }
}

# ── 安装 Rules ────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "  📜 分发 Rules..."
Write-Host ""

# Claude: ~/CLAUDE.md
if (Test-Path $RulesSource) {
    Merge-Rules (Join-Path $HOME "CLAUDE.md")
    Write-Step "✅" "Claude Code: Rules 已写入 ~/CLAUDE.md"
}

# ── 项目级安装（Antigravity / 工作区级 Agent 工具）────────────────────────────

if ($Project) {
    Write-Host ""
    Write-Host "  🎯 项目级安装: $Project"
    Write-Host ""
    
    $projectSkillsTarget = Join-Path $Project ".agents\skills"
    $result = New-Junction $projectSkillsTarget $SkillsSource
    switch ($result) {
        "created" { Write-Step "✅" "Antigravity: Junction 已创建 → $projectSkillsTarget" }
        "skip"    { Write-Step "⏭️" "Antigravity: 已是最新，跳过" }
    }
}

# ── 完成 ──────────────────────────────────────────────────────────────────────

Write-Host ""
Write-Host "  ╔═══════════════════════════════════╗"
Write-Host "  ║        ✅ 安装完成！               ║"
Write-Host "  ╚═══════════════════════════════════╝"
Write-Host ""
Write-Host "  Skills 源目录: $SkillsSource"
Write-Host "  修改 skills/ 后，各工具会自动看到最新版本"
if (-not $Project) {
    Write-Host ""
    Write-Host "  💡 提示: 在项目中使用 Antigravity 时，运行:"
    Write-Host "     .\install.ps1 -Project C:\path\to\your\project"
}
Write-Host ""
