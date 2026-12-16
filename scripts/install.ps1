<#
.SYNOPSIS
    Vibe Engineer Kit — Safe Windows PowerShell Installer for Antigravity IDE.
.EXAMPLE
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app"
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app" -WithTemplates
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetDir = "",
    [switch]$WithTemplates
)

$ErrorActionPreference = "Stop"
try {
    $KitRoot = Split-Path -Parent $PSScriptRoot

    if ([string]::IsNullOrWhiteSpace($TargetDir)) {
        $TargetDir = Read-Host "Enter your project/workspace folder path (or '.' for current dir)"
    }

    if ([string]::IsNullOrWhiteSpace($TargetDir)) {
        $TargetDir = "."
    }

    if (-not (Test-Path -Path $TargetDir -PathType Container)) {
        Write-Error "Target directory does not exist or is not a directory: $TargetDir"
        exit 1
    }

    $TargetDir = (Resolve-Path $TargetDir).Path
    $Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
    $BackupDir = Join-Path $TargetDir ".agents\.backup-vibe-kit-$Timestamp"
    $BackedUp = $false

    function Backup-IfExists {
        param([string]$SourcePath, [string]$RelativeName)
        if (Test-Path $SourcePath) {
            $DestPath = Join-Path $BackupDir $RelativeName
            $DestParent = Split-Path -Parent $DestPath
            if (-not (Test-Path $DestParent)) {
                New-Item -ItemType Directory -Force -Path $DestParent | Out-Null
            }
            Move-Item -Path $SourcePath -Destination $DestPath -Force
            $script:BackedUp = $true
            Write-Host "  [backed up] Existing '$RelativeName' safely moved to $DestPath" -ForegroundColor Yellow
        }
    }

    Write-Host "Installing Vibe Engineer Kit into: $TargetDir" -ForegroundColor Cyan

    # 1. AGENTS.md
    Backup-IfExists -SourcePath (Join-Path $TargetDir "AGENTS.md") -RelativeName "AGENTS.md"
    Copy-Item -Path (Join-Path $KitRoot "AGENTS.md") -Destination (Join-Path $TargetDir "AGENTS.md") -Force

    # 2. 5 Modular Skills
    $SkillsTarget = Join-Path $TargetDir ".agents\skills"
    if (-not (Test-Path $SkillsTarget)) {
        New-Item -ItemType Directory -Force -Path $SkillsTarget | Out-Null
    }

    $Skills = @(
        "vps-quick-fix",
        "vps-full-stack-architect",
        "vps-security-hardening",
        "ui-craft-anti-slop",
        "docs-latex-pdf-studio"
    )

    foreach ($skill in $Skills) {
        $DestSkill = Join-Path $SkillsTarget $skill
        Backup-IfExists -SourcePath $DestSkill -RelativeName "skills\$skill"
        Copy-Item -Path (Join-Path $KitRoot ".agents\skills\$skill") -Destination $DestSkill -Recurse -Force
    }

    # 3. Optional cursor-rules/ synchronization
    $CursorRulesKit = Join-Path $KitRoot "cursor-rules"
    if (Test-Path $CursorRulesKit) {
        $CursorRulesTarget = Join-Path $TargetDir ".cursor\rules"
        if (-not (Test-Path $CursorRulesTarget)) {
            New-Item -ItemType Directory -Force -Path $CursorRulesTarget | Out-Null
        }
        Get-ChildItem -Path $CursorRulesKit -File | ForEach-Object {
            $RuleDest = Join-Path $CursorRulesTarget $_.Name
            Backup-IfExists -SourcePath $RuleDest -RelativeName "cursor-rules\$($_.Name)"
            Copy-Item -Path $_.FullName -Destination $RuleDest -Force
        }
    }

    # 4. Optional templates synchronization
    if ($WithTemplates) {
        $CodeMapTarget = Join-Path $TargetDir "CODEBASE_MAP.md"
        $CodeMapTemplate = Join-Path $KitRoot "templates\CODEBASE_MAP.template.md"
        if (-not (Test-Path $CodeMapTarget) -and (Test-Path $CodeMapTemplate)) {
            Copy-Item -Path $CodeMapTemplate -Destination $CodeMapTarget -Force
            Write-Host "Installed CODEBASE_MAP.md from template." -ForegroundColor Green
        }
        $ProgressTarget = Join-Path $TargetDir "PROGRESS.md"
        $ProgressTemplate = Join-Path $KitRoot "templates\PROGRESS.template.md"
        if (-not (Test-Path $ProgressTarget) -and (Test-Path $ProgressTemplate)) {
            Copy-Item -Path $ProgressTemplate -Destination $ProgressTarget -Force
            Write-Host "Installed PROGRESS.md from template." -ForegroundColor Green
        }
    }

    if ($BackedUp) {
        Write-Host ""
        Write-Host "✅ Pre-existing files backed up successfully to:" -ForegroundColor Green
        Write-Host "   $BackupDir" -ForegroundColor Green
    }

    Write-Host "✨ Vibe Engineer Kit installed successfully into $TargetDir!" -ForegroundColor Green
}
catch {
    Write-Error "Installation failed: $_"
    exit 1
}
