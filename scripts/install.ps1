<#
.SYNOPSIS
    Vibe Engineer Kit — Safe Windows PowerShell Installer for Antigravity IDE.
.EXAMPLE
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app"
    .\scripts\install.ps1 -TargetDir "C:\Projects\my-app" -WithTemplates
#>
param(
    [Parameter(Mandatory = $false)]
    [string]$TargetDir = "",
    [switch]$WithTemplates
)

$ErrorActionPreference = "Stop"

$KitRoot = Split-Path -Parent $PSScriptRoot

if ([string]::IsNullOrWhiteSpace($TargetDir)) {
    $TargetDir = Read-Host "Enter your project/workspace folder path (or '.' for current dir)"
}

if (-not (Test-Path -Path $TargetDir -PathType Container)) {
    Write-Error "Target directory does not exist: $TargetDir"
    exit 1
}

$TargetDir = (Resolve-Path $TargetDir).Path

# Pre-flight write permission check
try {
    $TestFile = Join-Path $TargetDir ([System.IO.Path]::GetRandomFileName())
    [System.IO.File]::WriteAllText($TestFile, "test")
    Remove-Item -Path $TestFile -Force
} catch {
    Write-Error "Target directory is not writable: $TargetDir. Exception: $_"
    exit 1
}

$Timestamp = Get-Date -Format "yyyyMMdd-HHmmss"
$BackupDir = Join-Path $TargetDir ".agents\.backup-vibe-kit-$Timestamp"
$BackedUp = $false

$UpdatedFiles = [System.Collections.Generic.List[string]]::new()
$CreatedFiles = [System.Collections.Generic.List[string]]::new()

function Backup-IfExists {
    param([string]$SourcePath, [string]$RelativeName)
    if (Test-Path $SourcePath) {
        $DestPath = Join-Path $BackupDir $RelativeName
        $DestParent = Split-Path -Parent $DestPath
        New-Item -ItemType Directory -Force -Path $DestParent | Out-Null
        try {
            Move-Item -Path $SourcePath -Destination $DestPath -Force
        } catch {
            Write-Error "File lock or I/O failure while backing up $SourcePath to $DestPath. Exception: $_"
            exit 2
        }
        $script:BackedUp = $true
        $script:UpdatedFiles.Add($RelativeName)
    } else {
        $script:CreatedFiles.Add($RelativeName)
    }
}

Write-Host "Installing Vibe Engineer Kit into: $TargetDir" -ForegroundColor Cyan

# 1. AGENTS.md
Backup-IfExists -SourcePath (Join-Path $TargetDir "AGENTS.md") -RelativeName "AGENTS.md"
try {
    Copy-Item -Path (Join-Path $KitRoot "AGENTS.md") -Destination (Join-Path $TargetDir "AGENTS.md") -Force
} catch {
    Write-Error "Failed to copy AGENTS.md. Exception: $_"
    exit 3
}

# 2. 5 Modular Skills
$SkillsTarget = Join-Path $TargetDir ".agents\skills"
New-Item -ItemType Directory -Force -Path $SkillsTarget | Out-Null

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
    try {
        Copy-Item -Path (Join-Path $KitRoot ".agents\skills\$skill") -Destination $DestSkill -Recurse -Force
    } catch {
        Write-Error "Failed to copy skill $skill. Exception: $_"
        exit 4
    }
}

if ($WithTemplates -and -not (Test-Path (Join-Path $TargetDir "CODEBASE_MAP.md"))) {
    try {
        Copy-Item -Path (Join-Path $KitRoot "templates\CODEBASE_MAP.template.md") -Destination (Join-Path $TargetDir "CODEBASE_MAP.md")
        $CreatedFiles.Add("CODEBASE_MAP.md")
        Write-Host "Created starter CODEBASE_MAP.md" -ForegroundColor Yellow
    } catch {
        Write-Error "Failed to create CODEBASE_MAP.md. Exception: $_"
        exit 5
    }
}

Write-Host ""
Write-Host "=== Installation Complete ===" -ForegroundColor Green
Write-Host "Installed AGENTS.md and 5 modular skills into $TargetDir"

Write-Host ""
Write-Host "Manifest Summary:" -ForegroundColor Cyan
if ($CreatedFiles.Count -gt 0) {
    Write-Host "  Newly Created Components:"
    foreach ($f in $CreatedFiles) {
        Write-Host "    - $f"
    }
}

if ($UpdatedFiles.Count -gt 0) {
    Write-Host "  Updated / Replaced Components:"
    foreach ($f in $UpdatedFiles) {
        Write-Host "    - $f"
    }
}

if ($BackedUp) {
    Write-Host ""
    Write-Host "Previous conflicting files backed up to:" -ForegroundColor Yellow
    Write-Host "  $BackupDir"
    Write-Host "Rollback Instructions:"
    Write-Host "  To revert, restore items from the backup directory above into $TargetDir."
}

Write-Host ""
Write-Host "Next steps:"
Write-Host "  1. Open a brand-new chat (+) in Antigravity IDE."
