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
        Write-Error "Target directory does not exist: $TargetDir"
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

    if ($WithTemplates -and -not (Test-Path (Join-Path $TargetDir "CODEBASE_MAP.md"))) {
        Copy-Item -Path (Join-Path $KitRoot "templates\CODEBASE_MAP.template.md") -Destination (Join-Path $TargetDir "CODEBASE_MAP.md")
        Write-Host "Created starter CODEBASE_MAP.md" -ForegroundColor Yellow
    }

    Write-Host ""
    if ($BackedUp) {
        Write-Host "=== Backup & Restore Notice ===" -ForegroundColor Yellow
        Write-Host "Existing kit files were detected and securely backed up prior to installation." -ForegroundColor Yellow
        Write-Host "Backup Directory: \"$BackupDir\"" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "To restore backed-up files, run:" -ForegroundColor Yellow
        Write-Host "  Copy-Item -Path \"$BackupDir\*\" -Destination \"$TargetDir\" -Recurse -Force" -ForegroundColor Cyan
        Write-Host "===============================" -ForegroundColor Yellow
        Write-Host ""
    }

    Write-Host "Successfully installed Vibe Engineer Kit into $TargetDir" -ForegroundColor Green
}
catch {
    Write-Error "Installation failed: $_"
    exit 1
}
